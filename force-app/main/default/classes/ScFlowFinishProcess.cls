public without sharing class ScFlowFinishProcess {
    
    
    private static final Map<String, String> customFieldMapping = new Map<String, String>{
        'Phone__c'     => 'Phone',
            'Client_Name__c' => 'Name',
            'VAT_Registration_Number__c' => 'aed0n7__VAT_Registration_Number__c'
    };
    
    @AuraEnabled
    public static void createAccount(Id applicationId, String accountId) {
        try{
            Application__c appRecord =  new Application__c();
            List<ContentDocumentLink> existingAppDocLinks = new List<ContentDocumentLink>();
            
            String clinetRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Client').getRecordTypeId();
            if(applicationId != null){
                appRecord = [
                    SELECT   Main_Contractor__c, First_Name__c, Last_Name__c,Phone__c, Email__c, Nationality__c, Client_Name__c,
                    Date_of_Birth__c, National_Insurance_Number__c, Do_You_Have_Unique_Tax_Reference_Number__c,URT_Number_Entry__c, Generate_Product_Type__c,SC_Product__c,VAT_Registration_SC_Product__c,
                    Date_Expires__c, Date_Signed__c, Fee_Type__c, Do_You_Have_VAT_Number__c,VAT_Registration_Number__c, 
                    Next_Client_Fee_Waived__c, VAT_Period__c,SC_Status__c, Role__c,
                    Previous_Country__c, Previous_Address_Line_1__c, Effective_Date_of_VAT_Registration__c, VAT_Scheme__c,Confirm_Video__c,
                    Previous_Town__c, Previous_Postcode__c, Flat_Rate_First_Year_Discount__c,Confirm_Service_Terms__c, 
                    Previous_Address_Line_2__c, Town__c, Country__c, Postcode__c, Address_Line_1__c, Address_Line_2__c,Confirm_Form64__c,know_Govt_Gateway_details__c,
                    Govt_Gateway_Password__c, Date_Moved_to_Current_Address__c, Govt_Gateway_Username__c, GDPR_Statement__c,Govt_Gateway_Details__c,Emergency_Contact_Name__c,Emergency_Contact_Relationship__c,Emergency_Contract_Telephone_Number__c,
                    Sign_Offers_News__c, Main_Contractor_ID__c, Company_Name__c, Emergency_Contact__c,Sort_Code__c,Bank_Account_No__c,Bank_Account_Name__c,Who_do_you_bank_with__c,
                    Flat_Rate_First_Year_Ends__c, Preffered_Language__c, Busineess_Rate__c, Is_Existing_Driver__c,
                    Last_Confirmed_Stage__c,Match_Account__c, Gconnect_Account__c,
                    Citizenship_Immigration_status__c, Right_to_work_document__c, Settled_Status__c, Date_of_Entry__c, Access_Code__c, Biometric_Evidence__c,RTW_Expiry_Date__c,
                    Driving_Licence_Number__c, Points_on_Licence__c, Driving_Licence_Expiry_Date__c, Type_of_licence__c, Additional_licence_categories__c
                    FROM Application__c
                    WHERE Id = :applicationId
                    LIMIT 1
                ];  
                existingAppDocLinks = [SELECT ContentDocumentId FROM ContentDocumentLink 
                                       WHERE LinkedEntityId = :applicationId
                                       AND ContentDocument.LatestPublishedVersion.Document_Type__c IN ('Profile Picture', 'Driving License Back', 'Driving License Front','Right To Work Front')];
            }
            
            if (appRecord.Gconnect_Account__c != null){
                return;
            }
            
            Account newAccObject = new Account();
            
            if(appRecord != null){
                if(appRecord.Match_Account__c != null){
                    newAccObject.Id = appRecord.Match_Account__c;
                }
                if(accountId != null){
                    newAccObject.Id = accountId;
                } 
                Map<String, Schema.SObjectField> accountFields = Account.SObjectType.getDescribe().fields.getMap();
                Map<String, Object> appMapData = appRecord.getPopulatedFieldsAsMap();
                
                
                for (String fieldName : appMapData.keySet()) {
                    if (fieldName == 'Id') continue;
                    if (accountFields.containsKey(fieldName) && !customFieldMapping.containsKey(fieldName)) {
                        newAccObject.put(fieldName, appMapData.get(fieldName));
                    }
                }
                
                for (String appField : customFieldMapping.keySet()) {
                    String accountField = customFieldMapping.get(appField);
                    if (accountFields.containsKey(accountField)) {
                        newAccObject.put(accountField, appRecord.get(appField));
                    }
                }
                
                //Force to 
                List<String> fieldsToUpdateAlways = new List<String>{
                    'Citizenship_Immigration_status__c', 'Right_to_work_document__c', 'Settled_Status__c',
                        'Date_of_Entry__c', 'Access_Code__c', 'Biometric_Evidence__c', 'RTW_Expiry_Date__c'
                };
                for (String fieldName : fieldsToUpdateAlways) {
                    if (accountFields.containsKey(fieldName)) {
                        newAccObject.put(fieldName, appRecord.get(fieldName)); // this includes nulls
                    }
                }
                
                newAccObject.RecordTypeId = clinetRecordTypeID;
                
            }
            if (newAccObject!= null){
                upsert newAccObject;
            }
            
            if(newAccObject.id != null){
                Id insertedAccountId = newAccObject.id;
                updateAssociation(applicationId, insertedAccountId);
                
                if(appRecord.Match_Account__c != null){
                    delete [SELECT ContentDocumentId FROM ContentDocumentLink 
                            WHERE LinkedEntityId = :appRecord.Match_Account__c
                            AND ContentDocument.LatestPublishedVersion.Document_Type__c IN ('Profile Picture', 'Driving License Back', 'Driving License Front','Right To Work Front')];
                }
                if(!existingAppDocLinks.isEmpty()){
                    
                    List<ContentDocumentLink> newAccDocLinks = new List<ContentDocumentLink>();
                    
                    for (ContentDocumentLink link : existingAppDocLinks) {
                        ContentDocumentLink cDocRec = new ContentDocumentLink();
                        cDocRec.ContentDocumentId = link.ContentDocumentId;
                        cDocRec.LinkedEntityId = insertedAccountId;
                        cDocRec.ShareType = 'V';
                        cDocRec.Visibility = 'AllUsers';
                        newAccDocLinks.add(cDocRec);
                    }   
                    if (!newAccDocLinks.isEmpty()) {
                        insert newAccDocLinks;
                    }
                }    
            }
            
            Application__c app = new Application__c(Id = applicationId, Duplicate_Found__c = false);
            app.Gconnect_Account__c = newAccObject.id;
            
            update app; 
            
        }catch (Exception e) {
            throw new AuraHandledException('Failed to insert Account: ' + e.getMessage());
        }
        
    }
    
    @AuraEnabled
    public static void updateAssociation(Id applicationId,  Id accountId) {
        try{
            Associate__c updAssociate = [
                SELECT Id, Application__c, SC_Status__c 
                FROM Associate__c 
                WHERE Application__c = :applicationId 
                LIMIT 1
            ];
            if (accountId != null) {
                updAssociate.Account__c = accountId;
            }
            if(updAssociate.SC_Status__c == null || updAssociate.SC_Status__c == ''){
                updAssociate.SC_Status__c = 'Contracts Pending';
            }
            update updAssociate;
            
            if (accountId != null) {
                Application__c app = new Application__c(Id = applicationId, Duplicate_Found__c = false);
                app.Gconnect_Account__c = accountId;
                update app; 
            }
            
        }catch (Exception e) {
            throw new AuraHandledException('Failed to update Association: ' + e.getMessage());
        }
    }
    
}