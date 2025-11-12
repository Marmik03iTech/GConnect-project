public without sharing  class AccountMainContractorController {
    @AuraEnabled
    public static List<Map<String, Object>> getMCandSCDetails(String contactId , List<String> scStatusList)
    {
        List<Map<String, Object>> accountsList = new List<Map<String, Object>>();
        if(String.isNotBlank(contactId) && String.isNotEmpty(contactId))
        {    
            List<Contact> contactList = [Select Id,AccountId from Contact where Id =: contactId limit 1];
            
            if(contactList.size() > 0)
            {
                
                Id accountId = contactList[0].AccountId;
                List<Application__c> scAccountList = new List<Application__c>();
                if (scStatusList == null || scStatusList.isEmpty()) {
                    scAccountList = [SELECT Id,Client_Name__c, First_Name__c, Last_Name__c, Main_Contractor__c, Main_Contractor__r.DSP_Logo__c, SC_Status__c, Role__c, 
                                     Engage_Status__c, Main_Contractor_ID__c, National_Insurance_Number__c,Score__c,Is_Existing_Driver__c,
                                     VAT_Status__c, VAT_Number__c, UTR_Registration_Status__c, URT_Number_Entry__c, 
                                     Address_Line_1__c,Address_Line_2__c,Town__c,Country__c, Postcode__c,
                                     Previous_Address_Line_1__c, Previous_Address_Line_2__c, Previous_Town__c, Previous_Country__c, Previous_Postcode__c,
                                     CreatedDate, VAT_Number_Entry__c,VAT_Registration_Number__c,Do_You_Have_VAT_Number__c,Do_You_Have_Unique_Tax_Reference_Number__c,
                                     isToxicology_Validate__c, isContract_Validate__c, isEvidence_Checked__c, isDriving_License_Verify__c, is_Right_to_Work_Verify__c,
                                     Citizenship_Immigration_status__c, Settled_Status__c, Access_Code__c, Biometric_Evidence__c, Date_of_Entry__c, Right_to_work_document__c, RTW_Expiry_Date__c,
                                     Driving_Licence_Number__c, Driving_Licence_Expiry_Date__c, Points_on_Licence__c, Type_of_licence__c, Additional_licence_categories__c,
                                     Background_Check_Status__c, Toxicology_Status__c, Date_Invited__c,
                                     Date_of_Birth__c, Nationality1__c, Preffered_Language__c,Phone__c,Gconnect_Account__r.Main_Contractor__r.Name,
                                     Main_Contractor__r.isToxicology_Validate__c,Main_Contractor__r.isBackground_Check__c,Gconnect_Account__r.Generate_ID__c,
                                     Disengaged_Date__c,Engaged_Date__c, Admin_Notes__c,RTW_Expiration__c, DL_Expiration__c, Gconnect_Account__c
                                     FROM Application__c 
                                     WHERE Main_Contractor__c =: accountId]; 
                }else {
                    scAccountList = [SELECT Id,Client_Name__c, First_Name__c, Last_Name__c, Main_Contractor__c, Main_Contractor__r.DSP_Logo__c, SC_Status__c, Role__c,Phone__c, 
                                     Engage_Status__c, Main_Contractor_ID__c, National_Insurance_Number__c,Score__c,Is_Existing_Driver__c,
                                     VAT_Status__c, VAT_Number__c, UTR_Registration_Status__c, URT_Number_Entry__c, 
                                     Address_Line_1__c,Address_Line_2__c,Town__c,Country__c, Postcode__c,
                                     Previous_Address_Line_1__c, Previous_Address_Line_2__c, Previous_Town__c, Previous_Country__c, Previous_Postcode__c,
                                     CreatedDate, VAT_Number_Entry__c,VAT_Registration_Number__c,Do_You_Have_VAT_Number__c,Do_You_Have_Unique_Tax_Reference_Number__c,
                                     isToxicology_Validate__c, isContract_Validate__c, isEvidence_Checked__c, isDriving_License_Verify__c, is_Right_to_Work_Verify__c,
                                     Citizenship_Immigration_status__c, Settled_Status__c, Access_Code__c, Biometric_Evidence__c, Date_of_Entry__c, Right_to_work_document__c, RTW_Expiry_Date__c,
                                     Driving_Licence_Number__c, Driving_Licence_Expiry_Date__c, Points_on_Licence__c, Type_of_licence__c, Additional_licence_categories__c,
                                     Background_Check_Status__c, Toxicology_Status__c, Date_Invited__c,
                                     Date_of_Birth__c, Nationality1__c, Preffered_Language__c,Gconnect_Account__r.Main_Contractor__r.Name,
                                     Main_Contractor__r.isToxicology_Validate__c,Main_Contractor__r.isBackground_Check__c,Gconnect_Account__r.Generate_ID__c,
                                     Disengaged_Date__c,Engaged_Date__c, Admin_Notes__c,RTW_Expiration__c, DL_Expiration__c, Gconnect_Account__c
                                     FROM Application__c 
                                     WHERE Main_Contractor__c =: accountId 
                                     AND SC_Status__c IN: scStatusList];
                }
                
                System.debug('scAccountList.size()@@'+scAccountList.size());
                if(scAccountList.size() > 0)
                {
                    Map<Id, String> accountProfilePictures = getApplicationProfilePictureUrls(scAccountList);
                    
                    System.debug('accountProfilePictures@@'+accountProfilePictures);
                    
                    // Fetch all related Associate__c records by Application__c Id
                    Map<Id, Set<String>> appIdToDepotNamesMap = new Map<Id, Set<String>>();
                    Map<Id, Set<String>> appIdToEndUserNamesMap = new Map<Id, Set<String>>();
                    Map<Id, Map<String, String>> appIdToAccountInfoMap = new Map<Id, Map<String, String>>();
                    
                    List<Associate__c> assocList = [
                        SELECT Application__c, Depot__r.Name,End_User__r.Name,Application__r.Phone__c,Application__r.Gconnect_Account__r.Generate_ID__c,Application__r.Gconnect_Account__r.Name,Application__r.Gconnect_Account__r.Email__c,Application__r.Gconnect_Account__r.Phone
                        FROM Associate__c 
                        WHERE Application__c IN :scAccountList AND Application__r.Main_Contractor__c =: accountId
                    ];
                    
                    for (Associate__c assoc : assocList) {
                        // Depots
                        if (assoc.Depot__r != null) {
                            if (!appIdToDepotNamesMap.containsKey(assoc.Application__c)) {
                                appIdToDepotNamesMap.put(assoc.Application__c, new Set<String>());
                            }
                            appIdToDepotNamesMap.get(assoc.Application__c).add(assoc.Depot__r.Name);
                        }
                        
                        // End Users
                        if (assoc.End_User__r != null) {
                            if (!appIdToEndUserNamesMap.containsKey(assoc.Application__c)) {
                                appIdToEndUserNamesMap.put(assoc.Application__c, new Set<String>());
                            }
                            appIdToEndUserNamesMap.get(assoc.Application__c).add(assoc.End_User__r.Name);
                        }
                        
                        //Account Details
                        if (assoc.Application__r.Gconnect_Account__c != null) {
                            if (!appIdToAccountInfoMap.containsKey(assoc.Application__c)) {
                                Map<String, String> accInfo = new Map<String, String>();
                                accInfo.put('AccountName', assoc.Application__r.Gconnect_Account__r.Name);
                                accInfo.put('AccountEmail', assoc.Application__r.Gconnect_Account__r.Email__c);
                                accInfo.put('AccountPhone', assoc.Application__r.Gconnect_Account__r.Phone);
                                accInfo.put('Generate_ID__c', assoc.Application__r.Gconnect_Account__r.Generate_ID__c);
                                accInfo.put('AccountID', assoc.Application__r.Gconnect_Account__c);
                                appIdToAccountInfoMap.put(assoc.Application__c, accInfo);
                            }
                        }
                    }
                    
                    for (Application__c acc : scAccountList) {
                        Map<String, Object> accMap = new Map<String, Object>();
                        if (scStatusList == null || scStatusList.isEmpty()) {
                            accMap = convertApplicationToMap(acc, accountProfilePictures, null, null, null, null);
                        }else {
                            accMap = convertApplicationToMap(acc, accountProfilePictures, null, appIdToDepotNamesMap, appIdToEndUserNamesMap, appIdToAccountInfoMap);
                        }
                        
                        accountsList.add(accMap);
                    }
                    
                    return accountsList;
                } 
            }
        }      
        return null;
    }
    @testVisible
    private static Map<String, Object> convertAccountToMap(Account acc, Map<Id, String> profilePictures, Map<String, String> validateDocMap,Map<Id, Set<String>> appIdToDepotNamesMap,Map<Id, Set<String>> appIdToEndUserNamesMap,Map<Id, Map<String, String>> appIdToApplicationInfoMap ) {
        Map<String, Object> accMap = new Map<String, Object>();
        Map<String, Object> recordMap = acc.getPopulatedFieldsAsMap();
        accMap.putAll(recordMap);
        accMap.put('Createddate', acc.Date_Invited__c);
        accMap.put('Account__c', acc.Id);
        accMap.put('Main_Contractor__r', new Map<String, Object>{'DSP_Logo__c' => acc.Main_Contractor__r != null ? acc.Main_Contractor__r.DSP_Logo__c : null});
        // accMap.put('Depot_logo__c', acc.End_User__r != null ? acc.End_User__r.Depot_logo__c : null);
        accMap.put('isBackground_Check__c', acc.Main_Contractor__r.isBackground_Check__c);
        accMap.put('isToxicology_Validate__c', acc.Main_Contractor__r.isToxicology_Validate__c);
        accMap.put('Generate_ID__c', acc.Generate_ID__c);
        accMap.put('VAT_Number', acc.aed0n7__VAT_Registration_Number__c);
        System.debug('acc@@'+acc);
        System.debug('appIdToDepotNamesMap@@'+appIdToDepotNamesMap);
        // Add comma-separated Depot names
        if (appIdToDepotNamesMap != null && appIdToDepotNamesMap.containsKey(acc.Id)) {
            Set<String> depotNames = appIdToDepotNamesMap.get(acc.Id);
            accMap.put('Depot_Name__c', String.join(new List<String>(depotNames), ', '));
        }
        
        // Add End User Names
        if (appIdToEndUserNamesMap != null && appIdToEndUserNamesMap.containsKey(acc.Id)) {
            accMap.put('End_User_Name__c', String.join(new List<String>(appIdToEndUserNamesMap.get(acc.Id)), ', '));
        }
        // Add Application data
        if (appIdToApplicationInfoMap != null && appIdToApplicationInfoMap.containsKey(acc.Id)) {
            Map<String, String> appInfo = appIdToApplicationInfoMap.get(acc.Id);
            accMap.put('App_SC_Status__c', appInfo.get('AppScStatus'));
            accMap.put('Engaged_Date__c', appInfo.get('EngagedDate'));
            accMap.put('Disengaged_Date__c', appInfo.get('DisEngagedDate'));
            accMap.put('Main_Contractor__c', appInfo.get('MainContractorId'));
            accMap.put('Role__c', appInfo.get('Role'));
        }
        
        System.debug('profilePictures@@'+profilePictures);
        if (!profilePictures.isEmpty() && profilePictures.containsKey(acc.Id)) {
            accMap.put('ProfilePic_Base64', profilePictures.get(acc.Id)); // Attach the base64 string here
        }
        if(validateDocMap != null){
            accMap.putAll(validateDocMap);
        }
        
        return accMap;
    }
    private static Map<String, Object> convertApplicationToMap(Application__c acc, Map<Id, String> profilePictures, Map<String, String> validateDocMap,Map<Id, Set<String>> appIdToDepotNamesMap,Map<Id, Set<String>> appIdToEndUserNamesMap,Map<Id, Map<String, String>> appIdToAccountInfoMap ) {
        Map<String, Object> accMap = new Map<String, Object>();
        Map<String, Object> recordMap = acc.getPopulatedFieldsAsMap();
        accMap.putAll(recordMap);
        accMap.put('Createddate', acc.Date_Invited__c);
        accMap.put('Main_Contractor__r', new Map<String, Object>{'DSP_Logo__c' => acc.Main_Contractor__r != null ? acc.Main_Contractor__r.DSP_Logo__c : null});
        // accMap.put('Depot_logo__c', acc.End_User__r != null ? acc.End_User__r.Depot_logo__c : null);
        accMap.put('isBackground_Check__c', acc.Main_Contractor__r.isBackground_Check__c);
        accMap.put('isToxicology_Validate__c', acc.Main_Contractor__r.isToxicology_Validate__c);
        accMap.put('App_SC_Status__c', acc.SC_Status__c);
        accMap.put('Phone', acc.Phone__c);
        accMap.put('VAT_Number', acc.VAT_Registration_Number__c);
        // Add comma-separated Depot names
        if (appIdToDepotNamesMap != null && appIdToDepotNamesMap.containsKey(acc.Id)) {
            Set<String> depotNames = appIdToDepotNamesMap.get(acc.Id);
            accMap.put('Depot_Name__c', String.join(new List<String>(depotNames), ', '));
        }
        
        // Add End User Names
        if (appIdToEndUserNamesMap != null && appIdToEndUserNamesMap.containsKey(acc.Id)) {
            accMap.put('End_User_Name__c', String.join(new List<String>(appIdToEndUserNamesMap.get(acc.Id)), ', '));
        }
        
        // Add Account Details
        if (appIdToAccountInfoMap != null && appIdToAccountInfoMap.containsKey(acc.Id)) {
            Map<String, String> accInfo = appIdToAccountInfoMap.get(acc.Id);
            accMap.put('Driver_Name__c', accInfo.get('AccountName'));
            accMap.put('Email__c', accInfo.get('AccountEmail'));
            accMap.put('Phone', accInfo.get('AccountPhone'));
            accMap.put('Generate_ID__c', accInfo.get('Generate_ID__c'));
            accMap.put('Account_ID__c', accInfo.get('AccountID'));
            
        }else {
            accMap.put('Driver_Name__c', acc.Client_Name__c);
        }
        
        System.debug('profilePictures@@'+profilePictures);
        if (acc.Gconnect_Account__c != null && !profilePictures.isEmpty() && profilePictures.containsKey(acc.Gconnect_Account__c )) {
            accMap.put('ProfilePic_Base64', profilePictures.get(acc.Gconnect_Account__c)); // Attach the base64 string here
        }
        else if (!profilePictures.isEmpty() && profilePictures.containsKey(acc.Id)) {
            accMap.put('ProfilePic_Base64', profilePictures.get(acc.Id)); // Attach the base64 string here
        }
        if(validateDocMap != null){
            accMap.putAll(validateDocMap);
        }
        
        return accMap;
    }
    
    
    public static Map<Id, String> getAccountProfilePictureUrls(List<Account> scAccountList) {
        
        Set<Id> accountIdSet = new Set<Id>();
        for (Account acc : scAccountList) {
            accountIdSet.add(acc.Id);
        }
        List<ContentDocumentLink> documentLinks = [
            SELECT LinkedEntityId, 
            ContentDocumentId, 
            SystemModstamp,
            ContentDocument.LatestPublishedVersionId, 
            ContentDocument.LatestPublishedVersion.Is_Profile_Pic__c ,
            ContentDocument.LatestPublishedVersion.VersionDataUrl 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :accountIdSet
            AND ContentDocument.LatestPublishedVersion.Is_Profile_Pic__c = true 
            ORDER BY SystemModstamp  DESC //
        ];
        Map<Id, String> accountProfilePicUrlMap = new Map<Id, String>();
        
        if (!documentLinks.isEmpty()) {
            
            Set<Id> contentDocumentIds = new Set<Id>();
            for (ContentDocumentLink docLink : documentLinks) {
                accountProfilePicUrlMap.put(docLink.LinkedEntityId, docLink.ContentDocument.LatestPublishedVersion.VersionDataUrl);
            }
        }
        return accountProfilePicUrlMap;
    }
    
    public static Map<Id, String> getApplicationProfilePictureUrls(List<Application__c> scAccountList) {
        
        Set<Id> accountIdSet = new Set<Id>();
        for (Application__c acc : scAccountList) {
            accountIdSet.add(acc.Id);
            if(acc.Gconnect_Account__c != null ){
                accountIdSet.add(acc.Gconnect_Account__c ); 
            }
        }
        List<ContentDocumentLink> documentLinks = [
            SELECT LinkedEntityId, 
            ContentDocumentId, 
            SystemModstamp,
            ContentDocument.LatestPublishedVersionId, 
            ContentDocument.LatestPublishedVersion.Is_Profile_Pic__c ,
            ContentDocument.LatestPublishedVersion.VersionDataUrl 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :accountIdSet
            AND ContentDocument.LatestPublishedVersion.Is_Profile_Pic__c = true 
            ORDER BY SystemModstamp  DESC //
        ];
        Map<Id, String> accountProfilePicUrlMap = new Map<Id, String>();
        
        if (!documentLinks.isEmpty()) {
            
            Set<Id> contentDocumentIds = new Set<Id>();
            for (ContentDocumentLink docLink : documentLinks) {
                accountProfilePicUrlMap.put(docLink.LinkedEntityId, docLink.ContentDocument.LatestPublishedVersion.VersionDataUrl);
            }
        }
        return accountProfilePicUrlMap;
    }
    
    
    
    
    @AuraEnabled
    public static String getMCLogoDetail(String contactId)
    {
        if(String.isNotBlank(contactId) && String.isNotEmpty(contactId))
        {    
            List<Contact> contactList = [Select Id,accountId from Contact where Id =: contactId limit 1];
            if(contactList.size() > 0)
            {
                List<Company_Information__c> scCompanyInfoList = [Select Id,DSP_Logo__c from Company_Information__c where Main_Contractor__c =:contactList[0].accountId];
                if(scCompanyInfoList.size() > 0)
                {
                    return JSON.Serialize(scCompanyInfoList);
                } 
            }
        }      
        return null;
    }
    
    @AuraEnabled
    public static String getMCDepotDetails(String contactId)
    {
        List<depots> depotsList = new List<depots>();
        if(String.isNotBlank(contactId) && String.isNotEmpty(contactId))
        {    
            List<Contact> contactList = [Select Id,AccountId from Contact where Id =: contactId limit 1];
            if(!contactList.isEmpty()){
                
                List<aed0n7__Analysis_1__c> depotList= [SELECT Id,Name, aed0n7__Account__c, aed0n7__Company__c, aed0n7__Description__c,aed0n7__Display_Label_UI__c, 
                                                        Main_Contractor__c FROM aed0n7__Analysis_1__c where Main_Contractor__c =:contactList[0].AccountId];
                
                
                if(depotList.size() > 0)
                {
                    for(aed0n7__Analysis_1__c analysis : depotList){
                        depots newDepot = new depots();
                        newDepot.label = analysis.Name;
                        newDepot.value = analysis.Id;
                        depotsList.add(newDepot);
                    }
                    
                }
            }
        }
        return JSON.serialize(depotsList);
    }
    
    @AuraEnabled
    public static String getMCDeplortWiseCount(String contactId)
    {
        // List<DepotInfoWrapper> listDepotInfo = new List<DepotInfoWrapper>();
        
        // if (String.isNotBlank(contactId)) {
        //     List<Contact> contactList = [SELECT Id, AccountId FROM Contact WHERE Id = :contactId LIMIT 1];
        
        //     if (!contactList.isEmpty()) {
        //         String loggedInUserId = contactList[0].AccountId;
        
        //         List<AggregateResult> allAccountsByDepot = [SELECT COUNT(Id), SC_Depot__r.Name DeportName FROM Application__c WHERE Main_Contractor__c = :loggedInUserId GROUP BY SC_Depot__r.Name];
        //         List<AggregateResult> engagedAccountsByDepot = [SELECT COUNT(Id), SC_Depot__r.Name DeportName FROM Application__c WHERE Main_Contractor__c = :loggedInUserId AND SC_Status__c = 'Engaged' GROUP BY SC_Depot__r.Name];
        
        //         Map<String, Integer> allAccountsCountByDepotMap = new Map<String, Integer>();
        //         Map<String, Integer> engagedAccountsCountByDepotMap = new Map<String, Integer>();
        
        //         for (AggregateResult result : engagedAccountsByDepot) {
        //             engagedAccountsCountByDepotMap.put(String.valueOf(result.get('DeportName')), Integer.valueOf(result.get('expr0')));
        //         }
        
        //         for (AggregateResult result : allAccountsByDepot) {
        //             allAccountsCountByDepotMap.put(String.valueOf(result.get('DeportName')), Integer.valueOf(result.get('expr0')));
        //         }
        //         List<aed0n7__Analysis_1__c> depotRecords = [SELECT Id, Name FROM aed0n7__Analysis_1__c WHERE Main_Contractor__c = :loggedInUserId];
        //         for (aed0n7__Analysis_1__c analysis : depotRecords) {
        //             DepotInfoWrapper depotInfo = new DepotInfoWrapper();
        //             depotInfo.Name =analysis.Name;
        //             if(allAccountsCountByDepotMap.containsKey(analysis.Name)){
        //                  depotInfo.totalContractor =allAccountsCountByDepotMap.get(analysis.Name);
        //             }
        //             if(allAccountsCountByDepotMap.containsKey(analysis.Name)){
        //                  depotInfo.engagedContractor =engagedAccountsCountByDepotMap.get(analysis.Name);
        //             }
        //             listDepotInfo.add(depotInfo);
        //         }
        //     }
        // }
        
        // return JSON.serialize(listDepotInfo);
        return '';
    }
    
    @AuraEnabled
    public static String getEndUserMCDepotDetails(String contactId)
    {
        List<aed0n7__Analysis_1__c> depotList = new List<aed0n7__Analysis_1__c>();
        if(String.isNotBlank(contactId) && String.isNotEmpty(contactId))
        {    
            List<Contact> contactList = [Select Id,AccountId from Contact where Id =: contactId limit 1];
            if(!contactList.isEmpty()){
                
                depotList= [SELECT Id,Name, aed0n7__Account__c, aed0n7__Company__c, aed0n7__Description__c,aed0n7__Display_Label_UI__c, 
                            Main_Contractor__c,End_User_Account__c,End_User_Account__r.Name FROM aed0n7__Analysis_1__c where Main_Contractor__c =:contactList[0].AccountId];
                
                
            }
        }
        return JSON.serialize(depotList);
    }
    
    
    @AuraEnabled
    public static DuplicateApplicationWrapper checkExistingApplication(String emailId, String contactId){
        Id MCaccountId = [Select Id,AccountId from contact where Id =:contactId limit 1].AccountId;
        String currentEmailId = emailId;
        
        List<Application__c> existingAppList = [SELECT Id, Email__c, Client_Name__c, Name , Main_Contractor__c, Main_Contractor__r.Name, SC_Status__c  
                                                FROM Application__c 
                                                WHERE Email__c = :currentEmailId
                                                AND Main_Contractor__c  = :MCaccountId
                                                ORDER BY CreatedDate DESC
                                                LIMIT 1];
        
        if(!existingAppList.isEmpty()){
            
            Application__c app = existingAppList[0];
            System.debug('app --> '+ JSON.serialize(app));
            if (app.SC_Status__c == 'Engaged' || app.SC_Status__c == 'Disengaged') {
                return new DuplicateApplicationWrapper(app.Id, app.Client_Name__c, true);
            } else if (app.SC_Status__c != 'Engaged' && app.SC_Status__c != 'Disengaged') {
                return new DuplicateApplicationWrapper(app.Id, app.Client_Name__c, false);
            } else {
                return null;
            }
        }else{
            return null;
        }
        
    }
    
    public class DuplicateApplicationWrapper {
        @AuraEnabled public String driverName { get; set; }
        @AuraEnabled public Id driverId{ get; set; }
        @AuraEnabled public Boolean isDriverEngaged { get; set; }
        
        DuplicateApplicationWrapper(Id driverId, String driverName, Boolean isDriverEngaged){
            this.driverId = driverId;
            this.driverName = driverName;
            this.isDriverEngaged = isDriverEngaged;
        }
    }
    
    
    @AuraEnabled
    public static boolean createSubContractor(String SCDetails)
    {
        boolean result;
        // try
        // {
        // System.debug('SCDetails@@'+SCDetails);
        String clinetRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Client').getRecordTypeId();
        Map<String,object> SCDetailsMap = (Map<String,object>) System.JSON.DeserializeUntyped(SCDetails);   
        String MCaccountId = [Select Id,AccountId from contact where Id =: String.Valueof(SCDetailsMap.get('contactId')) limit 1].AccountId;
        
        Application__c createSC = new Application__c();
        //createSC.RecordTypeId = clinetRecordTypeID;
        createSC.Main_Contractor__c = MCaccountId;
        createSC.First_Name__c = String.Valueof(SCDetailsMap.get('firstName'));
        createSC.Last_Name__c = String.Valueof(SCDetailsMap.get('lastName'));
        // createSC.Client_Name__c = String.Valueof(SCDetailsMap.get('firstName')) +' '+ String.Valueof(SCDetailsMap.get('lastName'));
        createSC.Email__c = String.Valueof(SCDetailsMap.get('email'));
        createSC.Phone__c = String.Valueof(SCDetailsMap.get('phone'));
        // createSC.SC_depot__c = String.Valueof(SCDetailsMap.get('selectedDepot'));
        createSC.Preffered_Language__c = String.Valueof(SCDetailsMap.get('preferredLanguage'));
        // createSC.End_User__c = String.Valueof(SCDetailsMap.get('SelectEndUser'));
        createSC.Role__c = String.valueOf(SCDetailsMap.get('role'));
        createSC.Amazon_Cortex_Number__c = String.valueOf(SCDetailsMap.get('cortexNumber'));
        if (SCDetailsMap.containsKey('existingDriver')) {
            createSC.Is_Existing_Driver__c = Boolean.Valueof(SCDetailsMap.get('existingDriver')); 
        } else {
            createSC.Is_Existing_Driver__c = false;
        }
        
        Insert createSC;
        
        // Create Associate__c record linked to the above Application__c
        Associate__c assoc = new Associate__c();
        assoc.Application__c = createSC.Id;
        //assoc.Main_Contractor__c = MCaccountId;
        assoc.Depot__c = String.valueOf(SCDetailsMap.get('selectedDepot'));
        assoc.End_User__c = String.valueOf(SCDetailsMap.get('SelectEndUser'));
        
        insert assoc;
        System.debug('assoc@@'+assoc);
        
        result = true;
        
        // }
        // catch(Exception e){
        //     result = false;
        //     System.debug('Error:@@ ' + e.getMessage());
        // }
        return result;   
    }
    
    
    @AuraEnabled
    public static String createNewDepotAssociation(String SCDetails) {
        String result;
        try {
            System.debug('SCDetails@@' + SCDetails);
            Map<String, Object> SCDetailsMap = (Map<String, Object>) JSON.deserializeUntyped(SCDetails);
            
            String applicationId = String.valueOf(SCDetailsMap.get('applicationID'));
            //String mainContractorId = String.valueOf(SCDetailsMap.get('mainContractorID'));
            String depotId = String.valueOf(SCDetailsMap.get('selectedDepot'));
            String endUserId = String.valueOf(SCDetailsMap.get('SelectedEndUser'));
            String accountId = String.valueOf(SCDetailsMap.get('accountID'));
            
            String mainContractorId;
            List<User> userList = [Select Id,Contact.AccountId from User where Id =: UserInfo.getUserId() limit 1];
            if(userList.size()>0){
                mainContractorId = userList[0].Contact.AccountId ;
            }
            
            List<Associate__c> existingAssociates = [
                SELECT Id, End_User__c , Depot__c
                FROM Associate__c 
                WHERE Application__c = :applicationId 
                AND Application__r.Main_Contractor__c = :mainContractorId 
                AND End_User__c = :endUserId
            ];
            
            Boolean isSameEndUserFound = false;
            
            for (Associate__c assoc : existingAssociates) {
                isSameEndUserFound = true;
                if (assoc.Depot__c == depotId) {
                    return 'This depot is already associated with the selected end user.';
                }
            }
            
            // Decide status based on whether same end user already exists
            String newStatus = isSameEndUserFound ? 'Documents Completed' : 'Contracts Pending';
            
            Associate__c newAssoc = new Associate__c(
                Application__c = applicationId,
                // Main_Contractor__c = mainContractorId,
                Account__c = accountId,
                Depot__c = depotId,
                End_User__c = endUserId,
                SC_Status__c = newStatus
            );
            
            insert newAssoc;
            
            result = 'Success';
        } catch (Exception e) {
            System.debug('Error@@ ' + e.getMessage());
            result = 'Error: ' + e.getMessage();
        }
        return result;
    }
    public class depots{
        public String label{get; set;}
        public String value{get; set;}   
    }
    
    
    public class DepotInfoWrapper {
        @AuraEnabled public String Name { get; set; }
        @AuraEnabled public Integer totalContractor{ get; set; }
        @AuraEnabled public Integer engagedContractor { get; set; }
        
        DepotInfoWrapper(){
            totalContractor=0;
            engagedContractor=0;
        }
    }
    
    @AuraEnabled
    public static String getUserContact(String userId){
        User userRec = [Select Id, ContactId from User WHERE Id =: userId LIMIT 1];
        if(String.isNotBlank(userRec.ContactId)){
            return userRec.ContactId;
        }
        else{
            return null;
        }
    }
    
    @AuraEnabled(Cacheable=true)
    public static Map<String, List<sObject>> getAccountAndCompanyData(String userId){
        Id accountId;
        Map<String, List<sObject>> resultMap = new Map<String, List<sObject>>();
        List<Contact> contactData = new List<Contact>();
        List<Application__c> accountData = new List<Application__c>();
        List<Company_Information__c> companyData = new List<Company_Information__c>();
        
        String contactId = getUserContact(userId);
        if(contactId!= null){
            contactData = [SELECT Id, AccountId, Name,LastName ,Email FROM Contact where Id =: contactId];
        }
        if(!contactData.isEmpty()){
            accountId = (Id) contactData[0].AccountId;
            accountData = [SELECT Id, Name FROM Application__c WHERE Id =:accountId];
        }
        
        if(accountId != null){
            companyData = [SELECT Id, Name, Main_Contractor__c, Button_Background_Color__c, Button_Font_Color__c, DSP_Content__c,
                           DSP_Hero_Section_Logo__c, DSP_Logo__c, Font_Family__c, Footer_Content__c, Hero_Section_Title_Font_Size__c,
                           Hero_Section_background_Image__c, Primary_Color__c, Second_Section_Background_Image__c, 
                           Secondary_Color__c, Carousel_Content__c 
                           FROM Company_Information__c
                           WHERE Main_Contractor__c =:accountId];
        }
        
        if(!accountData.isEmpty() || !companyData.isEmpty() ){
            resultMap.put('accountData',accountData);
            resultMap.put('companyData',companyData);
            resultMap.put('contactData',contactData);
            return resultMap;
        }
        
        return null;
    } 
    
    @AuraEnabled
    public static void updateAccountClient(Object selectedContractorToUpdate) {
        try {
            String jsonAccountList = JSON.serialize(selectedContractorToUpdate);
            Map<String, Object> accClientRecords = (Map<String, Object>) JSON.deserializeUntyped(jsonAccountList);
            
            if (accClientRecords != null && accClientRecords.containsKey('Id')) {
                String contractorId = (String) accClientRecords.get('Id');
                List<Application__c> contractorList = [SELECT Id, is_Right_to_Work_Verify__c, isDriving_License_Verify__c, isBackground_Check__c,
                                                       isToxicology_Validate__c, isContract_Validate__c,Driving_License_Verified_by__c,RTW_Verified_by__c, isEvidence_Checked__c,
                                                       SC_Status__c,Gconnect_Account__c,
                                                       Background_Check_Status__c, Toxicology_Status__c,Disengaged_Date__c,Engaged_Date__c,RTW_Expiry_Date__c
                                                       FROM Application__c WHERE Id = :contractorId LIMIT 1];
                
                if(!contractorList.isEmpty()){
                    Application__c contractor = contractorList[0];
                    if (contractor != null) {
                        contractor.is_Right_to_Work_Verify__c = (accClientRecords.containsKey('is_Right_to_Work_Verify__c') && accClientRecords.get('is_Right_to_Work_Verify__c') != null)? (Boolean) accClientRecords.get('is_Right_to_Work_Verify__c'): contractor.is_Right_to_Work_Verify__c;
                        contractor.isDriving_License_Verify__c = (accClientRecords.containsKey('isDriving_License_Verify__c') && accClientRecords.get('isDriving_License_Verify__c') != null)? (Boolean) accClientRecords.get('isDriving_License_Verify__c'): contractor.isDriving_License_Verify__c;
                        contractor.isBackground_Check__c = (accClientRecords.containsKey('isBackground_Check__c') && accClientRecords.get('isBackground_Check__c') != null)? (Boolean) accClientRecords.get('isBackground_Check__c'): contractor.isBackground_Check__c;
                        contractor.isToxicology_Validate__c = (accClientRecords.containsKey('isToxicology_Validate__c') && accClientRecords.get('isToxicology_Validate__c') != null)? (Boolean) accClientRecords.get('isToxicology_Validate__c'): contractor.isToxicology_Validate__c; 
                        contractor.isContract_Validate__c = (accClientRecords.containsKey('isContract_Validate__c') && accClientRecords.get('isContract_Validate__c') != null)? (Boolean) accClientRecords.get('isContract_Validate__c'): contractor.isContract_Validate__c;
                        contractor.isEvidence_Checked__c = (accClientRecords.containsKey('isEvidence_Checked__c') && accClientRecords.get('isEvidence_Checked__c') != null)? (Boolean) accClientRecords.get('isEvidence_Checked__c'): contractor.isEvidence_Checked__c;
                        /*if (accClientRecords.containsKey('is_Right_to_Work_Verify__c') && accClientRecords.get('is_Right_to_Work_Verify__c') != null) {
                            contractor.is_Right_to_Work_Verify__c = (Boolean) accClientRecords.get('is_Right_to_Work_Verify__c');
                        }

                        if (accClientRecords.containsKey('isDriving_License_Verify__c') && accClientRecords.get('isDriving_License_Verify__c') != null) {
                            contractor.isDriving_License_Verify__c = (Boolean) accClientRecords.get('isDriving_License_Verify__c');
                        }

                        if (accClientRecords.containsKey('isBackground_Check__c') && accClientRecords.get('isBackground_Check__c') != null) {
                            contractor.isBackground_Check__c = (Boolean) accClientRecords.get('isBackground_Check__c');
                        }

                        if (accClientRecords.containsKey('isToxicology_Validate__c') && accClientRecords.get('isToxicology_Validate__c') != null) {
                            contractor.isToxicology_Validate__c = (Boolean) accClientRecords.get('isToxicology_Validate__c');
                        }

                        if (accClientRecords.containsKey('isContract_Validate__c') && accClientRecords.get('isContract_Validate__c') != null) {
                            contractor.isContract_Validate__c = (Boolean) accClientRecords.get('isContract_Validate__c');
                        }

                        if (accClientRecords.containsKey('isEvidence_Checked__c') && accClientRecords.get('isEvidence_Checked__c') != null) {
                            contractor.isEvidence_Checked__c = (Boolean) accClientRecords.get('isEvidence_Checked__c');
                        }*/
                        
                        if (accClientRecords.containsKey('backGroundCheckVar') && accClientRecords.get('backGroundCheckVar') != null) {
                            contractor.Background_Check_Status__c = (String) accClientRecords.get('backGroundCheckVar');
                        }
                        if (accClientRecords.containsKey('toxicologyCheckVar') && accClientRecords.get('toxicologyCheckVar') != null) {
                            contractor.Toxicology_Status__c = (String) accClientRecords.get('toxicologyCheckVar');
                        } 
                        if (accClientRecords.containsKey('Driving_License_Verified_by__c') && accClientRecords.get('Driving_License_Verified_by__c') != null) {
                            contractor.Driving_License_Verified_by__c = (String) accClientRecords.get('Driving_License_Verified_by__c');
                        }
                        if (accClientRecords.containsKey('RTW_Verified_by__c') && accClientRecords.get('RTW_Verified_by__c') != null) {
                            contractor.RTW_Verified_by__c = (String) accClientRecords.get('RTW_Verified_by__c');
                        }        
                        if (accClientRecords.containsKey('SC_Status__c') && accClientRecords.get('SC_Status__c') != null) {
                            contractor.SC_Status__c = (String) accClientRecords.get('SC_Status__c');                         
                        }
                        if (accClientRecords.containsKey('Admin_Notes__c') && accClientRecords.get('Admin_Notes__c') != null) {
                            contractor.Admin_Notes__c = (String) accClientRecords.get('Admin_Notes__c');
                        }
                        // if (accClientRecords.containsKey('expiryDate') && accClientRecords.get('expiryDate') != null) {
                        //     contractor.RTW_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('expiryDate'));
                        // }
                        // if (accClientRecords.containsKey('licenseExpiryDate') && accClientRecords.get('licenseExpiryDate') != null) {
                        //     contractor.Driving_Licence_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('licenseExpiryDate'));
                        // }
                        
                        if(accClientRecords.containsKey('expiryDate') && accClientRecords.get('expiryDate') != null){
                            contractor.RTW_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('expiryDate'));
                        }else if( accClientRecords.containsKey('RTW_Expiry_Date__c') && (String) accClientRecords.get('RTW_Expiry_Date__c') != null){
                            contractor.RTW_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('RTW_Expiry_Date__c'));
                        }
                        //contractor.RTW_Expiry_Date__c = accClientRecords.containsKey('expiryDate') && accClientRecords.get('expiryDate') != null ? Date.valueOf((String) accClientRecords.get('expiryDate')) : Date.valueOf((String) accClientRecords.get('RTW_Expiry_Date__c'));
                        
                        if(accClientRecords.containsKey('licenseExpiryDate') && accClientRecords.get('licenseExpiryDate') != null){
                            contractor.Driving_Licence_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('licenseExpiryDate'));
                        }else if(accClientRecords.containsKey('Driving_Licence_Expiry_Date__c') && (String) accClientRecords.get('Driving_Licence_Expiry_Date__c') != null){
                            contractor.Driving_Licence_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('Driving_Licence_Expiry_Date__c'));
                        }
                        
                        //contractor.Driving_Licence_Expiry_Date__c = accClientRecords.containsKey('licenseExpiryDate') && accClientRecords.get('licenseExpiryDate') != null ? Date.valueOf((String) accClientRecords.get('licenseExpiryDate')) : Date.valueOf((String) accClientRecords.get('Driving_Licence_Expiry_Date__c'));
                        
                        if(accClientRecords.containsKey('licenseNumber') && accClientRecords.get('licenseNumber') != null){
                            contractor.Driving_Licence_Number__c = (String) accClientRecords.get('licenseNumber');
                        }else if(accClientRecords.containsKey('Driving_Licence_Number__c') && (String) accClientRecords.get('Driving_Licence_Number__c') != null){
                            contractor.Driving_Licence_Number__c = (String) accClientRecords.get('Driving_Licence_Number__c');
                        }
                        
                        //contractor.Driving_Licence_Number__c = accClientRecords.containsKey('licenseNumber') && accClientRecords.get('licenseNumber') != null ? (String) accClientRecords.get('licenseNumber') : (String) accClientRecords.get('Driving_Licence_Number__c');
                        
                        if(accClientRecords.containsKey('pointOfLicense') && accClientRecords.get('pointOfLicense') != null){
                            contractor.Points_on_Licence__c = (String) accClientRecords.get('pointOfLicense');
                        }else if(accClientRecords.containsKey('Points_on_Licence__c') && (String) accClientRecords.get('Points_on_Licence__c') != null){
                            contractor.Points_on_Licence__c = (String) accClientRecords.get('Points_on_Licence__c');
                        }
                        
                        //contractor.Points_on_Licence__c = accClientRecords.containsKey('pointOfLicense') && accClientRecords.get('pointOfLicense') != null ? (String) accClientRecords.get('pointOfLicense') : (String) accClientRecords.get('Points_on_Licence__c');
                        
                        if(accClientRecords.containsKey('typeOfLicense') && accClientRecords.get('typeOfLicense') != null){
                            contractor.Type_of_licence__c = (String) accClientRecords.get('typeOfLicense');
                        }else if(accClientRecords.containsKey('Type_of_licence__c') && (String) accClientRecords.get('Type_of_licence__c') != null){
                            contractor.Type_of_licence__c = (String) accClientRecords.get('Type_of_licence__c');
                        }
                        
                        //contractor.Type_of_licence__c = accClientRecords.containsKey('typeOfLicense') && accClientRecords.get('typeOfLicense') != null ? (String) accClientRecords.get('typeOfLicense') : (String) accClientRecords.get('Type_of_licence__c');
                        
                        if(accClientRecords.containsKey('licenseCategory') && accClientRecords.get('licenseCategory') != null){
                            contractor.Additional_licence_categories__c = String.valueOf(accClientRecords.get('licenseCategory'));
                        }else if(accClientRecords.containsKey('Additional_licence_categories__c') && (String) accClientRecords.get('Additional_licence_categories__c') != null){
                            contractor.Additional_licence_categories__c = String.valueOf(accClientRecords.get('Additional_licence_categories__c'));
                        }
                        
                        //contractor.Additional_licence_categories__c = accClientRecords.containsKey('licenseCategory') && accClientRecords.get('licenseCategory') != null ? String.valueOf(accClientRecords.get('licenseCategory')) : String.valueOf(accClientRecords.get('Additional_licence_categories__c'));
                        
                        update contractor;
                    }
                    
                    if (contractor.Gconnect_Account__c != null) {
                        Account appUpdate = new Account(Id = contractor.Gconnect_Account__c);
                        
                        /*if (accClientRecords.containsKey('is_Right_to_Work_Verify__c') && accClientRecords.get('is_Right_to_Work_Verify__c') != null) {
                            appUpdate.is_Right_to_Work_Verify__c = (Boolean) accClientRecords.get('is_Right_to_Work_Verify__c');
                        }

                        if (accClientRecords.containsKey('isDriving_License_Verify__c') && accClientRecords.get('isDriving_License_Verify__c') != null) {
                            appUpdate.isDriving_License_Verify__c = (Boolean) accClientRecords.get('isDriving_License_Verify__c');
                        }

                        if (accClientRecords.containsKey('isBackground_Check__c') && accClientRecords.get('isBackground_Check__c') != null) {
                            appUpdate.isBackground_Check__c = (Boolean) accClientRecords.get('isBackground_Check__c');
                        }

                        if (accClientRecords.containsKey('isToxicology_Validate__c') && accClientRecords.get('isToxicology_Validate__c') != null) {
                            appUpdate.isToxicology_Validate__c = (Boolean) accClientRecords.get('isToxicology_Validate__c');
                        }

                        if (accClientRecords.containsKey('isContract_Validate__c') && accClientRecords.get('isContract_Validate__c') != null) {
                            appUpdate.isContract_Validate__c = (Boolean) accClientRecords.get('isContract_Validate__c');
                        }

                        if (accClientRecords.containsKey('isEvidence_Checked__c') && accClientRecords.get('isEvidence_Checked__c') != null) {
                            appUpdate.isEvidence_Checked__c = (Boolean) accClientRecords.get('isEvidence_Checked__c');
                        }*/

                        appUpdate.is_Right_to_Work_Verify__c = (accClientRecords.containsKey('is_Right_to_Work_Verify__c') && accClientRecords.get('is_Right_to_Work_Verify__c') != null)? (Boolean) accClientRecords.get('is_Right_to_Work_Verify__c'): appUpdate.is_Right_to_Work_Verify__c;
                        appUpdate.isDriving_License_Verify__c = (accClientRecords.containsKey('isDriving_License_Verify__c') && accClientRecords.get('isDriving_License_Verify__c') != null)? (Boolean) accClientRecords.get('isDriving_License_Verify__c'): appUpdate.isDriving_License_Verify__c;
                        appUpdate.isBackground_Check__c = (accClientRecords.containsKey('isBackground_Check__c') && accClientRecords.get('isBackground_Check__c') != null)? (Boolean) accClientRecords.get('isBackground_Check__c'): appUpdate.isBackground_Check__c;
                        appUpdate.isToxicology_Validate__c = (accClientRecords.containsKey('isToxicology_Validate__c') && accClientRecords.get('isToxicology_Validate__c') != null)? (Boolean) accClientRecords.get('isToxicology_Validate__c'): appUpdate.isToxicology_Validate__c; 
                        appUpdate.isContract_Validate__c = (accClientRecords.containsKey('isContract_Validate__c') && accClientRecords.get('isContract_Validate__c') != null)? (Boolean) accClientRecords.get('isContract_Validate__c'): appUpdate.isContract_Validate__c;
                        appUpdate.isEvidence_Checked__c = (accClientRecords.containsKey('isEvidence_Checked__c') && accClientRecords.get('isEvidence_Checked__c') != null)? (Boolean) accClientRecords.get('isEvidence_Checked__c'): appUpdate.isEvidence_Checked__c;
                        
                        
                        if (accClientRecords.containsKey('backGroundCheckVar') && accClientRecords.get('backGroundCheckVar') != null) {
                            appUpdate.Background_Check_Status__c = (String) accClientRecords.get('backGroundCheckVar');
                        }
                        if (accClientRecords.containsKey('toxicologyCheckVar') && accClientRecords.get('toxicologyCheckVar') != null) {
                            appUpdate.Toxicology_Status__c = (String) accClientRecords.get('toxicologyCheckVar');
                        } 
                        if (accClientRecords.containsKey('Driving_License_Verified_by__c') && accClientRecords.get('Driving_License_Verified_by__c') != null) {
                            appUpdate.Driving_License_Verified_by__c = (String) accClientRecords.get('Driving_License_Verified_by__c');
                        }
                        if (accClientRecords.containsKey('RTW_Verified_by__c') && accClientRecords.get('RTW_Verified_by__c') != null) {
                            appUpdate.RTW_Verified_by__c = (String) accClientRecords.get('RTW_Verified_by__c');
                        }        
                        // if (accClientRecords.containsKey('SC_Status__c') && accClientRecords.get('SC_Status__c') != null) {
                        //     appUpdate.SC_Status__c = (String) accClientRecords.get('SC_Status__c');                         
                        // }
                        if (accClientRecords.containsKey('Admin_Notes__c') && accClientRecords.get('Admin_Notes__c') != null) {
                            appUpdate.Admin_Notes__c = (String) accClientRecords.get('Admin_Notes__c');
                        }
                        // if (accClientRecords.containsKey('expiryDate') && accClientRecords.get('expiryDate') != null) {
                        //     appUpdate.RTW_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('expiryDate'));
                        // }
                        // if (accClientRecords.containsKey('licenseExpiryDate') && accClientRecords.get('licenseExpiryDate') != null) {
                        //     appUpdate.Driving_Licence_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('licenseExpiryDate'));
                        // }
                        
                        if(accClientRecords.containsKey('expiryDate') && accClientRecords.get('expiryDate') != null){
                            appUpdate.RTW_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('expiryDate'));
                        }else if( accClientRecords.containsKey('RTW_Expiry_Date__c') && (String) accClientRecords.get('RTW_Expiry_Date__c') != null){
                            appUpdate.RTW_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('RTW_Expiry_Date__c'));
                        }
                        //appUpdate.RTW_Expiry_Date__c = accClientRecords.containsKey('expiryDate') && accClientRecords.get('expiryDate') != null ? Date.valueOf((String) accClientRecords.get('expiryDate')) : Date.valueOf((String) accClientRecords.get('RTW_Expiry_Date__c'));
                        
                        if(accClientRecords.containsKey('licenseExpiryDate') && accClientRecords.get('licenseExpiryDate') != null){
                            appUpdate.Driving_Licence_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('licenseExpiryDate'));
                        }else if(accClientRecords.containsKey('Driving_Licence_Expiry_Date__c') && (String) accClientRecords.get('Driving_Licence_Expiry_Date__c') != null){
                            appUpdate.Driving_Licence_Expiry_Date__c = Date.valueOf((String) accClientRecords.get('Driving_Licence_Expiry_Date__c'));
                        }
                        
                        //appUpdate.Driving_Licence_Expiry_Date__c = accClientRecords.containsKey('licenseExpiryDate') && accClientRecords.get('licenseExpiryDate') != null ? Date.valueOf((String) accClientRecords.get('licenseExpiryDate')) : Date.valueOf((String) accClientRecords.get('Driving_Licence_Expiry_Date__c'));
                        
                        if(accClientRecords.containsKey('licenseNumber') && accClientRecords.get('licenseNumber') != null){
                            appUpdate.Driving_Licence_Number__c = (String) accClientRecords.get('licenseNumber');
                        }else if(accClientRecords.containsKey('Driving_Licence_Number__c') && (String) accClientRecords.get('Driving_Licence_Number__c') != null){
                            appUpdate.Driving_Licence_Number__c = (String) accClientRecords.get('Driving_Licence_Number__c');
                        }
                        
                        //appUpdate.Driving_Licence_Number__c = accClientRecords.containsKey('licenseNumber') && accClientRecords.get('licenseNumber') != null ? (String) accClientRecords.get('licenseNumber') : (String) accClientRecords.get('Driving_Licence_Number__c');
                        
                        if(accClientRecords.containsKey('pointOfLicense') && accClientRecords.get('pointOfLicense') != null){
                            appUpdate.Points_on_Licence__c = (String) accClientRecords.get('pointOfLicense');
                        }else if(accClientRecords.containsKey('Points_on_Licence__c') && (String) accClientRecords.get('Points_on_Licence__c') != null){
                            appUpdate.Points_on_Licence__c = (String) accClientRecords.get('Points_on_Licence__c');
                        }
                        
                        //appUpdate.Points_on_Licence__c = accClientRecords.containsKey('pointOfLicense') && accClientRecords.get('pointOfLicense') != null ? (String) accClientRecords.get('pointOfLicense') : (String) accClientRecords.get('Points_on_Licence__c');
                        
                        if(accClientRecords.containsKey('typeOfLicense') && accClientRecords.get('typeOfLicense') != null){
                            appUpdate.Type_of_licence__c = (String) accClientRecords.get('typeOfLicense');
                        }else if(accClientRecords.containsKey('Type_of_licence__c') && (String) accClientRecords.get('Type_of_licence__c') != null){
                            appUpdate.Type_of_licence__c = (String) accClientRecords.get('Type_of_licence__c');
                        }
                        
                        //appUpdate.Type_of_licence__c = accClientRecords.containsKey('typeOfLicense') && accClientRecords.get('typeOfLicense') != null ? (String) accClientRecords.get('typeOfLicense') : (String) accClientRecords.get('Type_of_licence__c');
                        
                        if(accClientRecords.containsKey('licenseCategory') && accClientRecords.get('licenseCategory') != null){
                            appUpdate.Additional_licence_categories__c = String.valueOf(accClientRecords.get('licenseCategory'));
                        }else if(accClientRecords.containsKey('Additional_licence_categories__c') && (String) accClientRecords.get('Additional_licence_categories__c') != null){
                            appUpdate.Additional_licence_categories__c = String.valueOf(accClientRecords.get('Additional_licence_categories__c'));
                        }
                        
                        //appUpdate.Additional_licence_categories__c = accClientRecords.containsKey('licenseCategory') && accClientRecords.get('licenseCategory') != null ? String.valueOf(accClientRecords.get('licenseCategory')) : String.valueOf(accClientRecords.get('Additional_licence_categories__c'));
                        
                        update appUpdate;
                        
                    }
                }
            }
        } catch (Exception e) {
            throw e;
        }
    }
    
    @AuraEnabled
    public static List<String> getRolePicklistValues(String contactId) {
        List<String> roleList = new List<String>();
        if(String.isNotBlank(contactId) && String.isNotEmpty(contactId))
        {    
            List<Contact> contactList = [Select Id,accountId from Contact where Id =: contactId limit 1];
            if(contactList.size() > 0)
            {
                List<Role__c> roleDataList = [SELECT Id, Main_Contractor__c, Is_Active__c, Role_Name__c FROM Role__c WHERE Is_Active__c = true AND Main_Contractor__c =:contactList[0].accountId];
                if(roleDataList.size() > 0)
                {
                    for(Role__c record:roleDataList){
                        roleList.add(record.Role_Name__c);
                    }
                } 
            }
        } 
        if(roleList.size() > 0){
            return roleList;
        }
        return null;
    }
    
    @AuraEnabled
    public static Map<String, String> getRTWandDLfiles(Id accountId, String fileType) {
        Map<String, String> responseFileMap = new Map<String, String>();
        List<ContentDocument> filesToProcess = new List<ContentDocument>();
        
        List<Application__c> applicationList = [SELECT  Gconnect_Account__c FROM Application__c WHERE Id = :accountId];
        
        if (!applicationList.isEmpty()) {
            if(applicationList[0].Gconnect_Account__c != null ){
                accountId = applicationList[0].Gconnect_Account__c;
            }
        }
        
        List<ContentDocumentLink> contentDocLinks = [SELECT Id, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :accountId];
        Set<Id> contentDocumentIds = new Set<Id>();
        if(!contentDocLinks.isEmpty()){
            for (ContentDocumentLink link : contentDocLinks) {
                contentDocumentIds.add(link.ContentDocumentId);
            }   
        }
        
        List<ContentDocument> allDocuments = [SELECT Title FROM ContentDocument WHERE Id IN :contentDocumentIds ORDER BY CreatedDate];
        
        if(allDocuments != null){
            for (ContentDocument doc : allDocuments) {
                if (fileType == 'DL' && doc.Title.contains('DL')) {
                    filesToProcess.add(doc); // Process only DL files
                } else if (fileType == 'RTW' && 
                           (doc.Title.contains('Front') || doc.Title.contains('Back')) && 
                           !doc.Title.contains('DL')) {
                               filesToProcess.add( doc); // Process RTW files excluding those with 'DL'
                           }
            }
        }
        if (filesToProcess.size()>0) {
            responseFileMap = determineFrontAndBack(filesToProcess);
        }
        
        if(!responseFileMap.isEmpty()){
            // System.debug('responseFileMap-->'+responseFileMap);
            return responseFileMap;
            
        }
        return null;
    }
    
    private static Map<String, String> determineFrontAndBack(List<ContentDocument> fileMap) {
        Id frontFileId = null;
        Id backFileId = null;
        Map<String, String> resultMap = new Map<String, String>();
        
        for (ContentDocument doc : fileMap) {
            if (doc.Title.contains('Front')) {
                frontFileId = doc.Id;
            } else if (doc.Title.contains('Back')) {
                backFileId = doc.Id;
            }
        }
        if (frontFileId != null) {
            resultMap.put('Front', getBase64Content(frontFileId));
        }
        if (backFileId != null) {
            resultMap.put('Back', getBase64Content(backFileId));
        }
        
        return resultMap;
    }
    
    private static String getBase64Content(Id docId) {
        ContentVersion contentVersion = [SELECT VersionData FROM ContentVersion WHERE ContentDocumentId = :docId ORDER BY CreatedDate DESC LIMIT 1];
        Blob fileBlob = contentVersion.VersionData;
        return 'data:image/png;base64,' + EncodingUtil.base64Encode(fileBlob);
    }
    
    
    @AuraEnabled
    public static String updateDocumentType(String contentVersionId, String docType){
        String fileType = '';
        try{
            if(docType == null || docType == ''){
                docType = 'Other';
            }
            if(contentVersionId != null && docType != null){
                List<ContentVersion> cvRecordList = [SELECT Id, Document_Type__c, FileType FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1]; 
                if(!cvRecordList.isEmpty()){
                    ContentVersion cvRecord = cvRecordList[0];
                    fileType = cvRecord.FileType;
                    if(cvRecord != null){
                        cvRecord.Document_Type__c = docType;
                        update cvRecord;
                    }
                }
            }
        }
        catch (Exception ex) {
            throw new AuraHandledException('An unexpected error occurred: ' + ex.getMessage());
        }
        return fileType;
    }
    
    @AuraEnabled(Cacheable=false)
    public static List<Map<String, Object>> getContractorDetails(String recordId)
    {
        String mainContractorAccountId;
        List<User> userList = [Select Id,Contact.AccountId from User where Id =: UserInfo.getUserId() limit 1];
        if(userList.size()>0){
            mainContractorAccountId = userList[0].Contact.AccountId ;
        }
        
        List<Map<String, Object>> accountsList = new List<Map<String, Object>>();
        if(String.isNotBlank(recordId) && String.isNotEmpty(recordId))
        {    
            List<Application__c> applicationList = [SELECT Gconnect_Account__c
                                                    FROM Application__c 
                                                    WHERE Id =:recordId AND Main_Contractor__c = :mainContractorAccountId Limit 1];
            
            if(applicationList.size() == 0) return accountsList;
            Application__c appRecord = applicationList[0];
            
            if(appRecord.Gconnect_Account__c != null)
            {
                List<Account> scAccountList = [SELECT Id, Name, First_Name__c, Last_Name__c, Main_Contractor__c, Main_Contractor__r.DSP_Logo__c, SC_Status__c, Role__c,Phone, Email__c, 
                                               Engage_Status__c, Main_Contractor_ID__c, National_Insurance_Number__c,Score__c,Is_Existing_Driver__c,Generate_ID__c,
                                               VAT_Status__c, VAT_Number__c, UTR_Registration_Status__c, URT_Number_Entry__c, 
                                               Address_Line_1__c,Address_Line_2__c,Town__c,Country__c, Postcode__c,
                                               Previous_Address_Line_1__c, Previous_Address_Line_2__c, Previous_Town__c, Previous_Country__c, Previous_Postcode__c,
                                               CreatedDate, VAT_Number_Entry__c,Do_You_Have_Unique_Tax_Reference_Number__c,Do_You_Have_VAT_Number__c,
                                               isBackground_Check__c, isToxicology_Validate__c, isContract_Validate__c, isEvidence_Checked__c, isDriving_License_Verify__c, is_Right_to_Work_Verify__c,
                                               Citizenship_Immigration_status__c, Settled_Status__c, Access_Code__c, Biometric_Evidence__c, Date_of_Entry__c, Right_to_work_document__c, RTW_Expiry_Date__c,
                                               Driving_Licence_Number__c, Driving_Licence_Expiry_Date__c, Points_on_Licence__c, Type_of_licence__c, Additional_licence_categories__c,
                                               Background_Check_Status__c, Toxicology_Status__c, Date_Invited__c,
                                               Date_of_Birth__c, Nationality1__c, Preffered_Language__c,
                                               Main_Contractor__r.isToxicology_Validate__c,Main_Contractor__r.isBackground_Check__c,
                                               Disengaged_Date__c,Engaged_Date__c, Admin_Notes__c, aed0n7__VAT_Registration_Number__c,
                                               Bank_Account_Name__c, Sort_Code__c, Bank_Account_No__c, VAT_Registration__c, Effective_Date_of_VAT_Registration__c,
                                               Emergency_Contact__c, Emergency_Contact_Name__c, Emergency_Contact_Relationship__c, Emergency_Contract_Telephone_Number__c
                                               FROM Account 
                                               WHERE Id =:appRecord.Gconnect_Account__c];
                Map<String, String> validateDocMap =  getValidationDocuments(recordId);
                Map<Id, String> accountProfilePictures = getAccountProfilePictureUrls(scAccountList);
                
                // Fetch all related Associate__c records by Application__c Id
                Map<Id, Set<String>> appIdToDepotNamesMap = new Map<Id, Set<String>>();
                Map<Id, Set<String>> appIdToEndUserNamesMap = new Map<Id, Set<String>>();
                Map<Id, Map<String, String>> appIdToApplicationInfoMap = new Map<Id, Map<String, String>>();
                
                List<Associate__c> assocList = [
                    SELECT Application__c,Application__r.SC_Status__c,Application__r.Disengaged_Date__c,Application__r.Engaged_Date__c,Depot__c,End_User__c,Application__r.Gconnect_Account__c, Depot__r.Name,End_User__r.Name,Application__r.Gconnect_Account__r.Generate_ID__c,Application__r.Gconnect_Account__r.Name,Application__r.Gconnect_Account__r.Email__c,Application__r.Gconnect_Account__r.Phone,Application__r.Role__c, Application__r.Main_Contractor__c
                    FROM Associate__c 
                    WHERE Application__r.Gconnect_Account__c =:scAccountList[0].Id AND Application__r.Main_Contractor__c = :mainContractorAccountId AND Application__c =:recordId
                ];
                System.debug('assocList@@'+assocList);
                for (Associate__c assoc : assocList) {
                    
                    // Depots
                    if (assoc.Depot__c != null) {
                        if (!appIdToDepotNamesMap.containsKey(assoc.Application__r.Gconnect_Account__c)) {
                            appIdToDepotNamesMap.put(assoc.Application__r.Gconnect_Account__c, new Set<String>());
                        }
                        appIdToDepotNamesMap.get(assoc.Application__r.Gconnect_Account__c).add(assoc.Depot__r.Name);
                    }
                    
                    // End Users
                    if (assoc.End_User__c != null) {
                        if (!appIdToEndUserNamesMap.containsKey(assoc.Application__r.Gconnect_Account__c)) {
                            appIdToEndUserNamesMap.put(assoc.Application__r.Gconnect_Account__c, new Set<String>());
                        }
                        appIdToEndUserNamesMap.get(assoc.Application__r.Gconnect_Account__c).add(assoc.End_User__r.Name);
                    }
                    
                    //Application Details
                    if (assoc.Application__c != null) {
                        if (!appIdToApplicationInfoMap.containsKey(assoc.Application__c)) {
                            Map<String, String> appInfo = new Map<String, String>();
                            appInfo.put('AppScStatus', assoc.Application__r.SC_Status__c);
                            appInfo.put('EngagedDate', String.valueOf(assoc.Application__r.Engaged_Date__c));
                            appInfo.put('DisEngagedDate', String.valueOf(assoc.Application__r.Disengaged_Date__c));
                            appInfo.put('Role', String.valueOf(assoc.Application__r.Role__c));
                            appInfo.put('MainContractorId', assoc.Application__r.Main_Contractor__c);
                            appIdToApplicationInfoMap.put(assoc.Application__r.Gconnect_Account__c, appInfo);
                        }
                    }                       
                }
                
                System.debug('appIdToDepotNamesMap@@'+appIdToDepotNamesMap);
                System.debug('appIdToEndUserNamesMap@@'+appIdToEndUserNamesMap);
                for (Account acc : scAccountList) {
                    Map<String, Object> accMap = convertAccountToMap(acc, accountProfilePictures, validateDocMap,appIdToDepotNamesMap, appIdToEndUserNamesMap, appIdToApplicationInfoMap);
                    accountsList.add(accMap);
                }
                
                return accountsList;
            } else {
                List<Application__c> scApplicationList = [SELECT Id, Name,Client_Name__c, First_Name__c, Last_Name__c, Main_Contractor__c, Main_Contractor__r.DSP_Logo__c, SC_Status__c, Role__c,Phone__c, Email__c, 
                                                          Engage_Status__c, Main_Contractor_ID__c, National_Insurance_Number__c,Score__c,Is_Existing_Driver__c,
                                                          VAT_Status__c, VAT_Number__c, UTR_Registration_Status__c, URT_Number_Entry__c, 
                                                          Address_Line_1__c,Address_Line_2__c,Town__c,Country__c, Postcode__c,
                                                          Previous_Address_Line_1__c, Previous_Address_Line_2__c, Previous_Town__c, Previous_Country__c, Previous_Postcode__c,
                                                          CreatedDate, VAT_Number_Entry__c,Do_You_Have_Unique_Tax_Reference_Number__c,Do_You_Have_VAT_Number__c,
                                                          isBackground_Check__c, isToxicology_Validate__c, isContract_Validate__c, isEvidence_Checked__c, isDriving_License_Verify__c, is_Right_to_Work_Verify__c,
                                                          Citizenship_Immigration_status__c, Settled_Status__c, Access_Code__c, Biometric_Evidence__c, Date_of_Entry__c, Right_to_work_document__c, RTW_Expiry_Date__c,
                                                          Driving_Licence_Number__c, Driving_Licence_Expiry_Date__c, Points_on_Licence__c, Type_of_licence__c, Additional_licence_categories__c,
                                                          Background_Check_Status__c, Toxicology_Status__c, Date_Invited__c,
                                                          Date_of_Birth__c, Nationality1__c, Preffered_Language__c,
                                                          Main_Contractor__r.isToxicology_Validate__c,Main_Contractor__r.isBackground_Check__c,
                                                          Disengaged_Date__c,Engaged_Date__c, Admin_Notes__c, Gconnect_Account__c, VAT_Registration_Number__c,
                                                          Bank_Account_Name__c, Sort_Code__c, Bank_Account_No__c, VAT_Registration__c, Effective_Date_of_VAT_Registration__c,
                                                          Emergency_Contact__c, Emergency_Contact_Name__c, Emergency_Contact_Relationship__c, Emergency_Contract_Telephone_Number__c
                                                          FROM Application__c 
                                                          WHERE Id =:recordId];
                
                if(scApplicationList.size() > 0)
                {
                    Map<String, String> validateDocMap =  getValidationDocuments(recordId);
                    Map<Id, String> accountProfilePictures = getApplicationProfilePictureUrls(scApplicationList);
                    
                    // Fetch all related Associate__c records by Application__c Id
                    Map<Id, Set<String>> appIdToDepotNamesMap = new Map<Id, Set<String>>();
                    Map<Id, Set<String>> appIdToEndUserNamesMap = new Map<Id, Set<String>>();
                    Map<Id, Map<String, String>> appIdToAccountInfoMap = new Map<Id, Map<String, String>>();
                    
                    List<Associate__c> assocList = [
                        SELECT Application__c,Application__r.SC_Status__c,Depot__c,Application__r.Phone__c,End_User__c,Application__r.Gconnect_Account__c, Depot__r.Name,End_User__r.Name,Application__r.Gconnect_Account__r.Generate_ID__c,Application__r.Gconnect_Account__r.Name,Application__r.Gconnect_Account__r.Email__c,Application__r.Gconnect_Account__r.Phone,Application__r.Main_Contractor__c
                        FROM Associate__c 
                        WHERE Application__c IN :scApplicationList AND Application__r.Main_Contractor__c = :mainContractorAccountId 
                    ];
                    
                    for (Associate__c assoc : assocList) {
                        
                        // Depots
                        if (assoc.Depot__c != null) {
                            if (!appIdToDepotNamesMap.containsKey(assoc.Application__c)) {
                                appIdToDepotNamesMap.put(assoc.Application__c, new Set<String>());
                            }
                            appIdToDepotNamesMap.get(assoc.Application__c).add(assoc.Depot__r.Name);
                        }
                        
                        // End Users
                        if (assoc.End_User__c != null) {
                            if (!appIdToEndUserNamesMap.containsKey(assoc.Application__c)) {
                                appIdToEndUserNamesMap.put(assoc.Application__c, new Set<String>());
                            }
                            appIdToEndUserNamesMap.get(assoc.Application__c).add(assoc.End_User__r.Name);
                        }
                        
                        //Account Details
                        if (assoc.Application__r.Gconnect_Account__c != null) {
                            if (!appIdToAccountInfoMap.containsKey(assoc.Application__r.Gconnect_Account__c)) {
                                Map<String, String> accInfo = new Map<String, String>();
                                accInfo.put('AccountName', assoc.Application__r.Gconnect_Account__r.Name);
                                accInfo.put('AccountEmail', assoc.Application__r.Gconnect_Account__r.Email__c);
                                accInfo.put('AccountPhone', assoc.Application__r.Gconnect_Account__r.Phone);
                                accInfo.put('Generate_ID__c', assoc.Application__r.Gconnect_Account__r.Generate_ID__c);
                                accInfo.put('AccountID', assoc.Application__r.Gconnect_Account__c);
                                accInfo.put('MainContractorId', assoc.Application__r.Main_Contractor__c);
                                appIdToAccountInfoMap.put(assoc.Application__r.Gconnect_Account__c, accInfo);
                            }
                        }
                        
                    }
                    
                    for (Application__c acc : scApplicationList) {
                        Map<String, Object> accMap = convertApplicationToMap(acc, accountProfilePictures, validateDocMap, appIdToDepotNamesMap, appIdToEndUserNamesMap, appIdToAccountInfoMap);
                        accountsList.add(accMap);
                    }
                    
                    return accountsList;
                } 
            }
            
        }      
        return null;
    }
    
    public static Map<String, String> getValidationDocuments(String recordId)
    {
        Map<String, String> validDocMap = new Map<String, String>();
        if(String.isNotBlank(recordId) && String.isNotEmpty(recordId))
        {    
            List<ContentDocumentLink> scCdlList = [SELECT Id, ContentDocumentId, ContentDocument.LatestPublishedVersionId,
                                                   ContentDocument.LatestPublishedVersion.Document_Type__c 
                                                   FROM ContentDocumentLink 
                                                   WHERE LinkedEntityId=:recordId
                                                   AND ContentDocument.LatestPublishedVersion.Document_Type__c IN ('Background Check', 'Toxicology')
                                                  ];
            
            if(scCdlList.size() > 0)
            {
                for (ContentDocumentLink cdlRec : scCdlList) {
                    string docType = cdlRec.ContentDocument.LatestPublishedVersion.Document_Type__c;
                    validDocMap.put(docType.replaceAll(' ', '') + '_Doc', cdlRec.ContentDocumentId);
                }
                return validDocMap;
                
            }
        }      
        return null;
    }
    
    @AuraEnabled
    public static List<Application__c> searchAccounts(String searchTerm, String recordId) {
        if (String.isNotBlank(searchTerm)) {
            return [SELECT Id, Client_Name__c,SC_Status__c FROM Application__c WHERE Client_Name__c LIKE :('%' + searchTerm + '%') AND Main_Contractor__c =:recordId LIMIT 50];
        }
        return new List<Application__c>();
    }
    
    @AuraEnabled
    public static String createRTWandDLData(String jsonData, String recordId, String section) {
        try {
            System.debug('recordId'+recordId);
            Map<String, Object> jsonDataMap = (Map<String, Object>) JSON.deserializeUntyped(jsonData);
            List<Application__c> accountList = [SELECT Id, Citizenship_Immigration_status__c, Settled_Status__c, Access_Code__c, Biometric_Evidence__c, Date_of_Entry__c, Right_to_work_document__c, RTW_Expiry_Date__c,
                                                Driving_Licence_Number__c, Driving_Licence_Expiry_Date__c, Points_on_Licence__c, Type_of_licence__c, Additional_licence_categories__c,Gconnect_Account__c
                                                FROM Application__c 
                                                WHERE Id = :recordId];
            
            List<Account> listAccToUpdate = New List<Account>();
            if (!jsonDataMap.isEmpty() && !accountList.isEmpty()) {
                for (Application__c accountUpdate : accountList) {
                    if (section == 'RTW') {
                        accountUpdate.Citizenship_Immigration_status__c = jsonDataMap.containsKey('citi_Immi_status') && jsonDataMap.get('citi_Immi_status') != null ? (String) jsonDataMap.get('citi_Immi_status') : null;
                        accountUpdate.Right_to_work_document__c = jsonDataMap.containsKey('rtwDoc') && jsonDataMap.get('rtwDoc') != null ? (String) jsonDataMap.get('rtwDoc') : null;
                        accountUpdate.Settled_Status__c = jsonDataMap.containsKey('settledStatus') && jsonDataMap.get('settledStatus') != null ? (String) jsonDataMap.get('settledStatus') : null;
                        accountUpdate.Date_of_Entry__c = jsonDataMap.containsKey('dateOfEntry') && jsonDataMap.get('dateOfEntry') != null ? Date.valueOf((String) jsonDataMap.get('dateOfEntry')) : null;
                        accountUpdate.RTW_Expiry_Date__c = jsonDataMap.containsKey('expiryDate') && jsonDataMap.get('expiryDate') != null ? Date.valueOf((String) jsonDataMap.get('expiryDate')) : null;
                        accountUpdate.Access_Code__c = jsonDataMap.containsKey('accessCode') && jsonDataMap.get('accessCode') != null ? (String) jsonDataMap.get('accessCode') : null;
                        accountUpdate.Biometric_Evidence__c = jsonDataMap.containsKey('biometricEvidence') && jsonDataMap.get('biometricEvidence') != null ? (String) jsonDataMap.get('biometricEvidence') : null;
                    }
                    if (section == 'DL') {
                        accountUpdate.Driving_Licence_Number__c = jsonDataMap.containsKey('licenseNumber') && jsonDataMap.get('licenseNumber') != null ? (String) jsonDataMap.get('licenseNumber') : null;
                        accountUpdate.Points_on_Licence__c = jsonDataMap.containsKey('pointOfLicense') && jsonDataMap.get('pointOfLicense') != null ? (String) jsonDataMap.get('pointOfLicense') : null;
                        accountUpdate.Driving_Licence_Expiry_Date__c = jsonDataMap.containsKey('licenseExpiryDate') && jsonDataMap.get('licenseExpiryDate') != null ? Date.valueOf((String) jsonDataMap.get('licenseExpiryDate')) : null;
                        accountUpdate.Type_of_licence__c = jsonDataMap.containsKey('typeOfLicense') && jsonDataMap.get('typeOfLicense') != null ? (String) jsonDataMap.get('typeOfLicense') : null;
                        accountUpdate.Additional_licence_categories__c = jsonDataMap.containsKey('licenseCategory') && jsonDataMap.get('licenseCategory') != null ? String.valueOf(jsonDataMap.get('licenseCategory')) : null;
                    }
                    
                    if (accountUpdate.Gconnect_Account__c != null) {
                        Account appUpdate = new Account(Id = accountUpdate.Gconnect_Account__c);
                        if (section == 'RTW') {
                            appUpdate.Citizenship_Immigration_status__c = jsonDataMap.containsKey('citi_Immi_status') && jsonDataMap.get('citi_Immi_status') != null ? (String) jsonDataMap.get('citi_Immi_status') : null;
                            appUpdate.Right_to_work_document__c = jsonDataMap.containsKey('rtwDoc') && jsonDataMap.get('rtwDoc') != null ? (String) jsonDataMap.get('rtwDoc') : null;
                            appUpdate.Settled_Status__c = jsonDataMap.containsKey('settledStatus') && jsonDataMap.get('settledStatus') != null ? (String) jsonDataMap.get('settledStatus') : null;
                            appUpdate.Date_of_Entry__c = jsonDataMap.containsKey('dateOfEntry') && jsonDataMap.get('dateOfEntry') != null ? Date.valueOf((String) jsonDataMap.get('dateOfEntry')) : null;
                            appUpdate.RTW_Expiry_Date__c = jsonDataMap.containsKey('expiryDate') && jsonDataMap.get('expiryDate') != null ? Date.valueOf((String) jsonDataMap.get('expiryDate')) : null;
                            appUpdate.Access_Code__c = jsonDataMap.containsKey('accessCode') && jsonDataMap.get('accessCode') != null ? (String) jsonDataMap.get('accessCode') : null;
                            appUpdate.Biometric_Evidence__c = jsonDataMap.containsKey('biometricEvidence') && jsonDataMap.get('biometricEvidence') != null ? (String) jsonDataMap.get('biometricEvidence') : null;
                        }
                        if (section == 'DL') {
                            appUpdate.Driving_Licence_Number__c = jsonDataMap.containsKey('licenseNumber') && jsonDataMap.get('licenseNumber') != null ? (String) jsonDataMap.get('licenseNumber') : null;
                            appUpdate.Points_on_Licence__c = jsonDataMap.containsKey('pointOfLicense') && jsonDataMap.get('pointOfLicense') != null ? (String) jsonDataMap.get('pointOfLicense') : null;
                            appUpdate.Driving_Licence_Expiry_Date__c = jsonDataMap.containsKey('licenseExpiryDate') && jsonDataMap.get('licenseExpiryDate') != null ? Date.valueOf((String) jsonDataMap.get('licenseExpiryDate')) : null;
                            appUpdate.Type_of_licence__c = jsonDataMap.containsKey('typeOfLicense') && jsonDataMap.get('typeOfLicense') != null ? (String) jsonDataMap.get('typeOfLicense') : null;
                            appUpdate.Additional_licence_categories__c = jsonDataMap.containsKey('licenseCategory') && jsonDataMap.get('licenseCategory') != null ? String.valueOf(jsonDataMap.get('licenseCategory')) : null;
                        }
                        listAccToUpdate.add(appUpdate);
                        
                    }
                }
                update accountList;
                update listAccToUpdate;
            }
            
            
            
            return 'success';
        } catch (Exception e) {
            System.debug('Error in createRTWandDLData method: ' + e.getMessage());
            return 'An error occurred while updating the account information: ' + e.getMessage();
        }
    }
    
    @AuraEnabled
    public static String createRTWandDLDocument(Id accountId, String documentType) {
        PageReference pdfPage;
        
        if (documentType == 'GConnect DL') {
            pdfPage = Page.DrivingLicenceEvidence;
        } else if (documentType == 'GConnect RTW') {
            pdfPage = Page.RightToWorkEvidence;
        } else {
            throw new AuraHandledException('Invalid Document Type');
        }
        
        // Add parameters to the page
        pdfPage.getParameters().put('id', accountId);
        pdfPage.getParameters().put('docType', documentType);
        
        // Return the Visualforce page URL to open in browser
        return pdfPage.getUrl();
    }
    
}