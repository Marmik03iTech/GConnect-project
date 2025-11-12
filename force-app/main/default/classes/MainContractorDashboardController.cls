public without sharing class MainContractorDashboardController {
    
    @AuraEnabled
    public static Map<String, Object> getContractorScoreGroups(String contactId) {
        Integer lowScoreCount = 0;
        Integer midScoreCount = 0;
        Integer highScoreCount = 0;
        Decimal totalScore = 0;
        Integer totalContractors = 0;
        
        if (String.isNotBlank(contactId)) {    
            List<Contact> contactList = [SELECT Id, AccountId FROM Contact WHERE Id =: contactId LIMIT 1];
            
            if (!contactList.isEmpty() && contactList[0].AccountId != null) {
                Id accountId = contactList[0].AccountId;
                List<Application__c> contractors = [SELECT Id, Name, Score__c FROM Application__c WHERE Score__c != NULL AND Main_Contractor__c =: accountId And SC_Status__c = 'Engaged'];
                
                if (!contractors.isEmpty()) {
                    for (Application__c contractor : contractors) {
                        if (contractor.Score__c != null && contractor.Score__c > 0) {
                            totalContractors++;
                            totalScore += contractor.Score__c; 
                        }
                        
                        if (contractor.Score__c != null) {
                            if (contractor.Score__c >= 10 && contractor.Score__c <= 39) {
                                lowScoreCount++;
                            } else if (contractor.Score__c >= 40 && contractor.Score__c <= 79) {
                                midScoreCount++;
                            } else if (contractor.Score__c >= 80) {
                                highScoreCount++;
                            }
                        }
                    }
                    
                    Integer averageScore = totalContractors > 0 ? Math.round(totalScore / totalContractors) : 0; 
                    
                    List<ContractorScoreWrapper> scoreGroups = new List<ContractorScoreWrapper>();
                    scoreGroups.add(new ContractorScoreWrapper('10-39', lowScoreCount));
                    scoreGroups.add(new ContractorScoreWrapper('40-79', midScoreCount));
                    scoreGroups.add(new ContractorScoreWrapper('80+', highScoreCount));
                    
                    Map<String, Object> result = new Map<String, Object>();
                    result.put('scoreGroups', scoreGroups);
                    result.put('averageScore', averageScore);
                    
                    return result;
                }
            }
        }
        
        Map<String, Object> emptyResult = new Map<String, Object>();
        emptyResult.put('scoreGroups', new List<ContractorScoreWrapper>());
        emptyResult.put('averageScore', 0);
        return emptyResult;
    }
    
    // Wrapper class to structure the response
    public class ContractorScoreWrapper {
        @AuraEnabled public String scoreRange { get; set; }
        @AuraEnabled public Integer contractorCount { get; set; }
        
        public ContractorScoreWrapper(String scoreRange, Integer contractorCount) {
            this.scoreRange = scoreRange;
            this.contractorCount = contractorCount;
        }
    }
    
    
    @AuraEnabled
    public static List<Map<String, Object>> getMCandSCDetails(String contactId)
    {
        List<Map<String, Object>> accountsList = new List<Map<String, Object>>();
        if(String.isNotBlank(contactId) && String.isNotEmpty(contactId))
        {    
            List<Contact> contactList = [Select Id,AccountId from Contact where Id =: contactId limit 1];
            if(contactList.size() > 0)
            {
                
                Id accountId = contactList[0].AccountId;
                List<Application__c> scAccountList = [SELECT Id, Name, First_Name__c, Last_Name__c, Main_Contractor__c, Main_Contractor__r.DSP_Logo__c, SC_Status__c, Role__c,Phone__c, Email__c, 
                                                 Engage_Status__c, Main_Contractor_ID__c, National_Insurance_Number__c,
                                               VAT_Status__c, VAT_Number__c, UTR_Registration_Status__c, URT_Number_Entry__c, 
                                               Address_Line_1__c,Address_Line_2__c,Town__c,Country__c, Postcode__c,
                                               Previous_Address_Line_1__c, Previous_Address_Line_2__c, Previous_Town__c, Previous_Country__c, Previous_Postcode__c,
                                               CreatedDate, VAT_Number_Entry__c,
                                               isToxicology_Validate__c, isContract_Validate__c, isEvidence_Checked__c, isDriving_License_Verify__c, is_Right_to_Work_Verify__c,
                                               Citizenship_Immigration_status__c, Settled_Status__c, Access_Code__c, Biometric_Evidence__c, Date_of_Entry__c, Right_to_work_document__c, RTW_Expiry_Date__c,
                                               Driving_Licence_Number__c, Driving_Licence_Expiry_Date__c, Points_on_Licence__c, Type_of_licence__c, Additional_licence_categories__c,
                                               Background_Check_Status__c, Toxicology_Status__c, Date_Invited__c,
                                               Date_of_Birth__c, Nationality1__c, Preffered_Language__c,
                                               Main_Contractor__r.isToxicology_Validate__c, Main_Contractor__r.Name, Main_Contractor__r.isBackground_Check__c,
                                               Disengaged_Date__c,Engaged_Date__c, Admin_Notes__c,DL_Expiration__c,RTW_Expiration__c
                                               FROM Application__c
                                               WHERE Main_Contractor__c =: accountId ]; 
                
                if(scAccountList.size() > 0)
                {
                    Map<Id, String> accountProfilePictures = getAccountProfilePictureUrls(scAccountList);
                    
                    for (Application__c acc : scAccountList) {
                        
                        Map<String, Object> accMap = convertAccountToMap(acc, accountProfilePictures, null);
                        accountsList.add(accMap);
                    }
                    
                    return accountsList;
                } 
            }
        }      
        return null;
    }
    
    private static Map<String, Object> convertAccountToMap(Application__c acc, Map<Id, String> profilePictures, Map<String, String> validateDocMap) {
        Map<String, Object> accMap = new Map<String, Object>();
        Map<String, Object> recordMap = acc.getPopulatedFieldsAsMap();
        accMap.putAll(recordMap);
        accMap.put('Createddate', acc.Date_Invited__c);
        accMap.put('Main_Contractor__r', new Map<String, Object>{'DSP_Logo__c' => acc.Main_Contractor__r != null ? acc.Main_Contractor__r.DSP_Logo__c : null});
        // accMap.put('Depot_logo__c', acc.End_User__r != null ? acc.End_User__r.Depot_logo__c : null);
        accMap.put('isBackground_Check__c', acc.Main_Contractor__r.isBackground_Check__c);
        accMap.put('isToxicology_Validate__c', acc.Main_Contractor__r.isToxicology_Validate__c);
        accMap.put('MainContractor_Name', acc.Main_Contractor__r.Name);
        
        if (!profilePictures.isEmpty() && profilePictures.containsKey(acc.Id)) {
            accMap.put('ProfilePic_Base64', profilePictures.get(acc.Id)); // Attach the base64 string here
        }
        if(validateDocMap != null){
            accMap.putAll(validateDocMap);
        }
        
        return accMap;
    }
    
    
    public static Map<Id, String> getAccountProfilePictureUrls(List<Application__c> scAccountList) {
        
        Set<Id> accountIdSet = new Set<Id>();
        for (Application__c acc : scAccountList) {
            accountIdSet.add(acc.Id);
        }
        
        List<ContentDocumentLink> documentLinks = [
            SELECT LinkedEntityId, 
            ContentDocumentId, 
            SystemModstamp,
            ContentDocument.LatestPublishedVersionId, 
            ContentDocument.LatestPublishedVersion.Is_Profile_Pic__c,
            ContentDocument.LatestPublishedVersion.VersionDataUrl 
 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :accountIdSet
            AND ContentDocument.LatestPublishedVersion.Is_Profile_Pic__c = true 
            ORDER BY SystemModstamp  DESC
        ];
        Map<Id, String> accountProfilePicUrlMap = new Map<Id, String>();
        
        if (!documentLinks.isEmpty()) {
            
            Set<Id> contentDocumentIds = new Set<Id>();
            for (ContentDocumentLink docLink : documentLinks) {
                //contentDocumentIds.add(docLink.ContentDocumentId);
            accountProfilePicUrlMap.put(docLink.LinkedEntityId, docLink.ContentDocument.LatestPublishedVersion.VersionDataUrl);

            }
           
        }
        return accountProfilePicUrlMap;
    }
}