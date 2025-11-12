public without sharing class ContentDocumentLinkHandler {
    
    public static void shareWithAccounts(Set<Id> applicationIds, List<ContentDocumentLink> newLinks) {
        // Step 1: Map Application to Account
        Map<Id, Id> appToAccountMap = new Map<Id, Id>();
        /*for (Associate__c assoc : [
            SELECT Application__c, Account__c 
            FROM Associate__c 
            WHERE Application__c IN :applicationIds AND Account__c != null
        ]) {
            appToAccountMap.put(assoc.Application__c, assoc.Account__c);
        }
        System.debug('appToAccountMap-->'+ appToAccountMap);
        if (appToAccountMap.isEmpty()) {
            System.debug('No valid Associate__c records');
            return;
        }*/
        
        for (Application__c apps : [
            SELECT Id, Gconnect_Account__c 
            FROM Application__c 
            WHERE Id IN :applicationIds AND Gconnect_Account__c != null
        ]) {
            appToAccountMap.put(apps.Id, apps.Gconnect_Account__c);
        }
        System.debug('appToAccountMap-->'+ appToAccountMap);
        if (appToAccountMap.isEmpty()) {
            System.debug('No valid Associate__c records');
            return;
        }
        
        // Step 2: Build docId to account and docId to tag map
        Map<Id, Id> docIdToAccountId = new Map<Id, Id>();
        Map<Id, String> docIdToTag = new Map<Id, String>();
        Set<Id> allDocIds = new Set<Id>();
        
        for (ContentDocumentLink cdl : newLinks) {
            Id appId = cdl.LinkedEntityId;
            if (appToAccountMap.containsKey(appId)) {
                Id accId = appToAccountMap.get(appId);
                docIdToAccountId.put(cdl.ContentDocumentId, accId);
                allDocIds.add(cdl.ContentDocumentId);
            }
        }
        System.debug('allDocIds-->'+ allDocIds);
        // Step 3: Extract tags from titles
        for (ContentDocument doc : [
            SELECT Id, Title,LatestPublishedVersion.Document_Type__c,LatestPublishedVersion.Is_Profile_Pic__c  FROM ContentDocument WHERE Id IN :allDocIds
        ]) {
            String docType = doc.LatestPublishedVersion.Document_Type__c;
            Boolean isProfilePic = doc.LatestPublishedVersion.Is_Profile_Pic__c ;
            if (docType == 'Driving License Front') {
                docIdToTag.put(doc.Id, 'Driving License Front');
            } else if (docType == 'Driving License Back') {
                docIdToTag.put(doc.Id, 'Driving License Back');
            } else if (docType == 'Right To Work Front') {
                docIdToTag.put(doc.Id, 'Right To Work Front');
            } else if (isProfilePic) {
                docIdToTag.put(doc.Id, 'profile');
            }
        }
        system.debug('docIdToTag@@@'+docIdToTag);
        // Step 4: Get existing links for accounts
        Set<Id> accountIds = new Set<Id>(docIdToAccountId.values());
        if (accountIds.isEmpty()) {
            System.debug('No account IDs to process. Exiting early.');
            return;
        }
        Map<String, List<ContentDocumentLink>> existingByTagAccount = new Map<String, List<ContentDocumentLink>>();
        for (ContentDocumentLink link : [
            SELECT Id, LinkedEntityId, ContentDocumentId, ContentDocument.Title
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :accountIds
        ]) {
            String title = link.ContentDocument.Title != null ? link.ContentDocument.Title.toLowerCase() : '';
            String tag = null;
            if (title.contains('Driving License Front')) tag = 'Driving License Front';
            else if (title.contains('Driving License Back')) tag = 'Driving License Back';
            else if (title.contains('Right To Work Front')) tag = 'Right To Work Front';
            else if (title.contains('profile')) tag = 'profile';
            
            if (tag != null) {
                String key = link.LinkedEntityId + '_' + tag;
                if (!existingByTagAccount.containsKey(key)) {
                    existingByTagAccount.put(key, new List<ContentDocumentLink>());
                }
                existingByTagAccount.get(key).add(link);
            }
        }
        
        // Step 5: Prepare delete and insert lists
        List<ContentDocumentLink> toDelete = new List<ContentDocumentLink>();
        List<ContentDocumentLink> toInsert = new List<ContentDocumentLink>();
        
        // One new doc per tag/account: delete all old, insert new one
        Set<String> processedKeys = new Set<String>();
        
        for (Id docId : docIdToTag.keySet()) {
            String tag = docIdToTag.get(docId);
            Id accId = docIdToAccountId.get(docId);
            String key = accId + '_' + tag;
            
            if (!processedKeys.contains(key)) {
                // Delete ALL old ones for this tag/account
                if (existingByTagAccount.containsKey(key)) {
                    toDelete.addAll(existingByTagAccount.get(key));
                }
                
                // Insert only the latest one
                toInsert.add(new ContentDocumentLink(
                    ContentDocumentId = docId,
                    LinkedEntityId = accId,
                    ShareType = 'V',
                    Visibility = 'AllUsers'
                ));
                
                processedKeys.add(key); 
            }
        }
        
        // Step 6: Remove duplicates from toInsert
        Set<String> existingLinks = new Set<String>();
        for (ContentDocumentLink link : [
            SELECT ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :accountIds AND ContentDocumentId IN :allDocIds
        ]) {
            existingLinks.add(link.ContentDocumentId + '_' + link.LinkedEntityId);
        }
        
        List<ContentDocumentLink> finalToInsert = new List<ContentDocumentLink>();
        for (ContentDocumentLink cdl : toInsert) {
            String key = cdl.ContentDocumentId + '_' + cdl.LinkedEntityId;
            if (!existingLinks.contains(key)) {
                finalToInsert.add(cdl);
            }
        }
        
        // Step 7: Execute DML
        if (!toDelete.isEmpty()) delete toDelete;
        if (!finalToInsert.isEmpty()) insert finalToInsert;
        
        // Step 8: Update applications based on Account Ids
        Set<Id> appIdsToUpdate = new Set<Id>();
        for (Application__c app : [
            SELECT Id 
            FROM Application__c 
            WHERE Gconnect_Account__c IN :accountIds
        ]) {
            appIdsToUpdate.add(app.Id);
        }
        
        List<Application__c> appsToUpdate = new List<Application__c>();
        for (Id appId : appIdsToUpdate) {
            system.debug('appId@@@'+appId);
            Boolean dlVerifyFlag = false;
            Boolean rtwVerifyFlag = false;
            
            for (Id docId : docIdToTag.keySet()) {
                Id docAccId = docIdToAccountId.get(docId);
                if (accountIds.contains(docAccId)) {
                    String tag = docIdToTag.get(docId);
                    if (tag == 'Driving License Front' || tag == 'Driving License Back') {
                        dlVerifyFlag = true;
                    } else if (tag == 'Right To Work Front') {
                        rtwVerifyFlag = true;
                    }
                }
            }
            
            Application__c app = new Application__c(Id = appId);
            if (dlVerifyFlag) app.isDriving_License_Verify__c = false;
            if (rtwVerifyFlag) app.is_Right_to_Work_Verify__c = false;
            appsToUpdate.add(app);
        }
        
        if (!appsToUpdate.isEmpty()) {
            update appsToUpdate;
        }
        
    }
}