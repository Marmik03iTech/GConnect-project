public without sharing class FileZipDownloadButtonController {
    
    @AuraEnabled
    public static List<ContentDocumentLink> getDocDataviaRecordId(String recordId){
        return getAllDocDataByRecordId(recordId);
    }
    
    @AuraEnabled
    public static List<String> generateComplianceBundle(Id recordId) {
        List<String> allDocIds = new List<String>();
        List<String> tempGeneratedDocIds = new List<String>();
        
        String ImmigrationStatus,firstName,lastName,drivingLicenseNumber,AccessCode,biometricEvidence;
        
        Application__c application = [SELECT Id, Gconnect_Account__c, Citizenship_Immigration_status__c,
                                      First_Name__c,Last_Name__c,Driving_Licence_Number__c,Biometric_Evidence__c,Access_Code__c
                                      FROM Application__c WHERE Id = :recordId LIMIT 1];
        ImmigrationStatus = application.Citizenship_Immigration_status__c;
        firstName = application.First_Name__c;
        lastName = application.Last_Name__c;
        drivingLicenseNumber = application.Driving_Licence_Number__c;
        AccessCode = application.Access_Code__c;
        biometricEvidence = application.Biometric_Evidence__c;
        
        // Fetch all linked documents
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :recordId
        ];
        
        // Check image conditions
        Boolean hasRTWImage = false;
        Boolean hasDLFrontImage = false;
        Boolean hasDLBackImage = false;
        
        
        Set<Id> contentDocIds = new Set<Id>();
        if(!links.isEmpty()){
            for (ContentDocumentLink link : links) {
                contentDocIds.add(link.ContentDocumentId);
            }
        }
        if(!contentDocIds.isEmpty()){
            List<ContentVersion> versions = [
                SELECT Title, ContentDocumentId 
                FROM ContentVersion 
                WHERE ContentDocumentId IN :contentDocIds
            ];
            if(!versions.isEmpty()){
                for (ContentVersion v : versions) {
                    String title = v.Title != null ? v.Title : '';
                    
                    if (title.contains('DL')) {
                        if (title.contains('Front')) {
                            hasDLFrontImage = true;
                        }
                        if (title.contains('Back')) {
                            hasDLBackImage = true;
                        }
                    } else if (title.contains('Front')) {
                        hasRTWImage = true;
                    }
                    
                    if (hasDLFrontImage && hasDLBackImage && hasRTWImage) {
                        break;
                    }
                }
            }
        }
        
        
        // --- RTW PDF Generation ---
        if (ImmigrationStatus != null && (hasRTWImage || (AccessCode != null && biometricEvidence == 'No' && !hasRTWImage))) {
            
            PageReference rtwPage = Page.RightToWorkEvidence;
            rtwPage.getParameters().put('id', recordId);
            rtwPage.getParameters().put('docType', 'GConnect RTW');
            Blob rtwBlob;
            if (Test.isRunningTest()) {
                rtwBlob = Blob.valueOf('Dummy RTW PDF');
            } else {
                rtwBlob = rtwPage.getContentAsPDF();
            }
            
            String rtwFileName = firstName + '_'+ lastName + '_RTW_Evidence';
            ContentVersion rtwCv = new ContentVersion(
                Title = rtwFileName,
                PathOnClient = rtwFileName + '.pdf',
                VersionData = rtwBlob,
                Document_Type__c = 'GConnect RTW'
            );
            insert rtwCv;
            
            String rtwDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :rtwCv.Id].ContentDocumentId;
            allDocIds.add(rtwDocId);
            tempGeneratedDocIds.add(rtwDocId);
        }
        
        // --- DL PDF Generation ---
        if (hasDLFrontImage && hasDLBackImage && drivingLicenseNumber != null) {
            PageReference dlPage = Page.DrivingLicenceEvidence;
            dlPage.getParameters().put('id', recordId);
            dlPage.getParameters().put('docType', 'GConnect DL');
            
            Blob dlBlob;
            if (Test.isRunningTest()) {
                dlBlob = Blob.valueOf('Dummy DL PDF');
            } else {
                dlBlob = dlPage.getContentAsPDF();
            }
            String dlFileName = firstName + '_'+ lastName + '_DL_Evidence';
            ContentVersion dlCv = new ContentVersion(
                Title = dlFileName,
                PathOnClient = dlFileName + '.pdf',
                VersionData = dlBlob,
                Document_Type__c = 'GConnect DL'
            );
            insert dlCv;
            
            String dlDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :dlCv.Id].ContentDocumentId;
            allDocIds.add(dlDocId);
            tempGeneratedDocIds.add(dlDocId);
        }
        
        List<ContentDocumentLink> linksToInsert = new List<ContentDocumentLink>();
        for (String docId : tempGeneratedDocIds) {
            linksToInsert.add(new ContentDocumentLink(
                ContentDocumentId = docId,
                LinkedEntityId = recordId,
                ShareType = 'V',
                Visibility = 'AllUsers'
            ));
        }
        if (!linksToInsert.isEmpty()) 
            insert linksToInsert;
        
        List<ContentDocumentLink> allDocumentLinks = getAllDocDataByRecordId(recordId);
        for (ContentDocumentLink link : allDocumentLinks) {
            
            if (!allDocIds.contains(link.ContentDocumentId)) {
                allDocIds.add(link.ContentDocumentId);
            }
        }
        
        return allDocIds;
    }
    
    private static List<ContentDocumentLink> getAllDocDataByRecordId(String recordId) {
        List<ContentDocumentLink> contentDocDataList = new List<ContentDocumentLink>();
        Set<Id> linkedEntityIdSet =  new Set<Id>();
        Set<Id> accountIdSet =  new Set<Id>();
        
        if (String.isBlank(recordId)) {
            return contentDocDataList;
        }
        
        if(recordId != null){
            linkedEntityIdSet.add(recordId);
            List<Associate__c> associateDataList = [SELECT Id, Application__c, Account__c  FROM Associate__c WHERE Application__c =:recordId];
            for(Associate__c associateRec : associateDataList){
                linkedEntityIdSet.add(associateRec.Id);
                if(associateRec.Account__c != null){
                    accountIdSet.add(associateRec.Account__c);
                }
            }
            List<ContentDocumentLink> accountDocDataList = new List<ContentDocumentLink>();
            List<ContentDocumentLink> entityDocsDataList = new List<ContentDocumentLink>();
            if(!accountIdSet.isEmpty()){
                
                accountDocDataList = [SELECT Id, ContentDocumentId, ContentDocument.Title, ContentDocument.FileType, 
                                      ContentDocument.CreatedDate, ContentDocument.ContentSize,
                                      ContentDocument.LatestPublishedVersion.Document_Type__c 
                                      FROM ContentDocumentLink 
                                      WHERE LinkedEntityId IN :accountIdSet 
                                      AND ContentDocument.LatestPublishedVersion.Document_Type__c 
                                      IN ('Profile Picture','Right To Work Front','Driving License Front','Driving License Back')
                                      ORDER BY ContentDocument.CreatedDate DESC
                                     ];
                
                if(!linkedEntityIdSet.isEmpty()){
                    entityDocsDataList = [SELECT Id, ContentDocumentId, ContentDocument.Title, ContentDocument.FileType, 
                                          ContentDocument.CreatedDate, ContentDocument.ContentSize,
                                          ContentDocument.LatestPublishedVersion.Document_Type__c 
                                          FROM ContentDocumentLink 
                                          WHERE LinkedEntityId IN :linkedEntityIdSet 
                                          AND ContentDocument.LatestPublishedVersion.Document_Type__c 
                                          NOT IN ('Profile Picture','Right To Work Front','Driving License Front','Driving License Back')
                                          ORDER BY ContentDocument.CreatedDate DESC
                                         ];
                } 
                
            }else{
                if(!linkedEntityIdSet.isEmpty()){
                    entityDocsDataList = [SELECT Id, ContentDocumentId, ContentDocument.Title, ContentDocument.FileType, 
                                          ContentDocument.CreatedDate, ContentDocument.ContentSize,
                                          ContentDocument.LatestPublishedVersion.Document_Type__c 
                                          FROM ContentDocumentLink 
                                          WHERE LinkedEntityId IN :linkedEntityIdSet 
                                          ORDER BY ContentDocument.CreatedDate DESC
                                         ];
                } 
            }
            if(!accountDocDataList.isEmpty()){
                contentDocDataList.addAll(accountDocDataList);
            }  
            contentDocDataList.addAll(entityDocsDataList);
        }
        
        return contentDocDataList;
    }
    
    @AuraEnabled
    public static String deleteSpecificDocuments(String recordId) {
        try {
            Application__c application = [
                SELECT Gconnect_Account__c 
                FROM Application__c 
                WHERE Id = :recordId
            ];
            
            // Create a set to hold both Application and related Account Ids
            Set<Id> recordIds = new Set<Id>();
            recordIds.add(recordId); 
            if (application.Gconnect_Account__c != null) {
                recordIds.add(application.Gconnect_Account__c);
            }
            
            // Fetch ContentDocumentLinks for both records
            List<ContentDocumentLink> linksToDelete = [
                SELECT Id, ContentDocumentId, ContentDocument.Title, 
                ContentDocument.LatestPublishedVersion.Document_Type__c 
                FROM ContentDocumentLink
                WHERE LinkedEntityId IN :recordIds
                AND ContentDocument.LatestPublishedVersion.Document_Type__c IN ('GConnect RTW', 'GConnect DL')
            ];
            
            // Collect Document Ids for full deletion
            Set<Id> docIdsToDelete = new Set<Id>();
            for (ContentDocumentLink link : linksToDelete) {
                docIdsToDelete.add(link.ContentDocumentId);
            }
            
            // Delete links and documents
            delete linksToDelete;
            
            if (!docIdsToDelete.isEmpty()) {
                List<ContentDocument> docsToDelete = [
                    SELECT Id FROM ContentDocument WHERE Id IN :docIdsToDelete
                ];
                delete docsToDelete;
            }
            
            return 'Deleted successfully';
        } catch (Exception ex) {
            throw new AuraHandledException('Error deleting specific docs: ' + ex.getMessage());
        }
    }
    
}