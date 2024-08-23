global without sharing class ConnectAppController {
    
	@AuraEnabled (cacheable=true)
	public static Map<String, List<String>> getMultiplePicklistValues(String objectName, List<String> fieldNames) {
        Map<String, List<String>> picklistValuesMap = new Map<String, List<String>>();
        
        for (String fieldName : fieldNames) {
            List<String> picklistValues = new List<String>();
            Schema.DescribeFieldResult fieldResult = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName).getDescribe();
            List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();

            for (Schema.PicklistEntry entry : picklistEntries) {
                picklistValues.add(entry.getLabel());
            }
            picklistValuesMap.put(fieldName, picklistValues);
        }
        return picklistValuesMap;
    }
    
    
    @AuraEnabled
    global static String verifyAccount(String encryptedKey)
    {
        Map<String,object> returnMap = new Map<String,Object>();
        returnMap.put('scAccount','');
        returnMap.put('companyInformation','');    
        if(String.isNotBlank(encryptedKey) && String.isNotEmpty(encryptedKey))
        {
            List<Account> accountList = [Select Id,EncryptedKey__c,GDPR_Statement__c,Sign_Offers_News__c,Main_Contractor__c,Main_Contractor__r.Name from Account where EncryptedKey__c=:encryptedKey Limit 1];          
            
            if(accountList.Size() > 0){
                List<Company_Information__c> companyList= [SELECT Id, DSP_Logo__c, DSP_Content__c,Primary_Color__c,Secondary_Color__c, Hero_Section_Title_Font_Size__c, 
                                                           Button_Background_Color__c,Button_Font_Color__c, Footer_Content__c, Main_Contractor__c,
                                                           Hero_Section_background_Image__c,Second_Section_Background_Image__c,DSP_Hero_Section_Logo__c,Main_Contractor__r.Include_in_vat__c,
                                                           Main_Contractor__r.Name, Carousel_Content__c 
                                                           FROM Company_Information__c where Main_Contractor__c =: accountList[0].Main_Contractor__c Limit 1];
                returnMap.put('scAccount',accountList);
                if(companyList.Size() > 0)
                {
                    returnMap.put('companyInformation',companyList);        
                }   
            }
        }
        return JSON.Serialize(returnMap);
    }
    
    
    @AuraEnabled
    global static String getSubContractorDetails(String email,String encryptedKey)
    {
        
        Map<String,object> returnMap = new Map<String,Object>();
        returnMap.put('scAccount','');
        returnMap.put('products','');
        returnMap.put('connectVideo','');
        
        if(String.isNotBlank(email) && String.isNotEmpty(email) && String.isNotBlank(encryptedKey) && String.isNotEmpty(encryptedKey))
        {
            List<Account> accountList = getAccount(email,encryptedKey);
            set<Boolean> showProduct=new set<Boolean>();
            showProduct.add(false);
           
            if(accountList.Size() > 0)
            {    
                showProduct.add(accountList[0].Main_Contractor__r.Include_in_vat__c);
                for(Account upAccount: accountList)
                {
                    if(upAccount.SC_Status__c == 'Onboarding')
                    {
                        upAccount.SC_Status__c = 'Onboarding Initiated';
                        Update accountList;
                    }
                } 
                returnMap.put('scAccount',accountList);
                List<Connect_Product__c> productList = [SELECT Id,Name, Main_Contractor__c,Reorder_Product__c, Amount__c, Include_in_vat__c,Is_Most_Popular__c, Description__c,VAT_Registration_Product__c, Title__c FROM Connect_Product__c
                                                        WHERE Main_Contractor__c =: accountList[0].Main_Contractor__c AND Include_in_vat__c =: showProduct order by Reorder_Product__c ];

                if(productList == null || productList.isEmpty()) {
                    productList = [SELECT Id,Name, Main_Contractor__c,Reorder_Product__c, Amount__c, Include_in_vat__c,Is_Most_Popular__c, Description__c,VAT_Registration_Product__c, Title__c FROM Connect_Product__c
                                                        WHERE Main_Contractor__c = '' AND Include_in_vat__c =: showProduct order by Reorder_Product__c ];
                }
                
                List<Connect_Video__c> connectVideoList = [SELECT Id, OwnerId, IsDeleted, Name, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                                            LastViewedDate, LastReferencedDate, Include_in_vat__c, Company_Information__c, Preffered_Language__c, Video_Id__c 
                                                            FROM Connect_Video__c WHERE  Company_Information__r.Main_Contractor__c =:accountList[0].Main_Contractor__c  
                                                            AND Preffered_Language__c =:accountList[0].Preffered_Language__c AND Include_in_vat__c =: accountList[0].Main_Contractor__r.Include_in_vat__c Limit 1];


                if(connectVideoList == null || connectVideoList.isEmpty()) {
                    connectVideoList = [SELECT Id, OwnerId, IsDeleted, Name, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, 
                                        LastViewedDate, LastReferencedDate, Include_in_vat__c, Company_Information__c, Preffered_Language__c, Video_Id__c 
                                        FROM Connect_Video__c WHERE Company_Information__r.Main_Contractor__c = '' AND Preffered_Language__c =:accountList[0].Preffered_Language__c AND Include_in_vat__c =: accountList[0].Main_Contractor__r.Include_in_vat__c Limit 1];
                }
            
                if(productList.size() > 0){
                    returnMap.put('products',productList);
                }
            
                if(connectVideoList.size() > 0){
                    returnMap.put('connectVideo',connectVideoList);
                }
                
            }
        }
        return JSON.Serialize(returnMap);
    }
    
    @AuraEnabled
    global static String updateDetails(String outputMap){
        ConfirmDetailsWrapper detailsWrapper = (ConfirmDetailsWrapper)System.JSON.deserialize(outputMap, ConfirmDetailsWrapper.class);   
        List<Account> accountList = getAccount(detailsWrapper.signUpEmail,detailsWrapper.encryptedKey);
        if(accountList.size()>0)
        {
            for(Account accountUpdate : accountList)
            {
                accountUpdate.Last_Confirmed_Stage__c = detailsWrapper.lastConfirmStage;
                accountUpdate.GDPR_Statement__c = detailsWrapper.GDPRStatement;
                accountUpdate.Sign_Offers_News__c = detailsWrapper.signOffersNews;
                if(String.IsnotBlank(detailsWrapper.selectedProduct))
                {
                    accountUpdate.SC_Product__c = detailsWrapper.selectedProduct;
                }
                if(String.IsnotBlank(detailsWrapper.selectedAddOnProduct))
                {
                    accountUpdate.VAT_Registration_SC_Product__c = detailsWrapper.selectedAddOnProduct;
                }
                if(detailsWrapper.lastConfirmStage == 'Video'){
                    accountUpdate.Confirm_Video__c = true;    
                }
                if(detailsWrapper.lastConfirmStage == 'Service Terms'){
                    accountUpdate.Confirm_Service_Terms__c = true;    
                }
                if(detailsWrapper.lastConfirmStage == 'Right To Work'){
                    accountUpdate.Confirm_Form64__c = true;    
                }
                //Basic Details
                if(detailsWrapper.confirmBasicDetails != null)
				{
                    accountUpdate.First_Name__c = detailsWrapper.confirmBasicDetails.firstName != null ? detailsWrapper.confirmBasicDetails.firstName : accountUpdate.First_Name__c;
                    accountUpdate.Last_Name__c = detailsWrapper.confirmBasicDetails.lastName != null ? detailsWrapper.confirmBasicDetails.lastName : accountUpdate.Last_Name__c;                  
                    accountUpdate.Email__c = detailsWrapper.confirmBasicDetails.email != null ? detailsWrapper.confirmBasicDetails.email : accountUpdate.Email__c;                    
                    accountUpdate.phone = detailsWrapper.confirmBasicDetails.phone != null ? detailsWrapper.confirmBasicDetails.phone : accountUpdate.phone;                  
                    accountUpdate.Preffered_Language__c = detailsWrapper.confirmBasicDetails.preferredLanguage != null ? detailsWrapper.confirmBasicDetails.preferredLanguage : accountUpdate.Preffered_Language__c;
                }

                //Address Details
                if(detailsWrapper.confirmAddressDetails != null)
                {
                    accountUpdate.Address_Line_1__c = detailsWrapper.confirmAddressDetails.addressLine1 != null ? detailsWrapper.confirmAddressDetails.addressLine1 : accountUpdate.Address_Line_1__c;
                    accountUpdate.Address_Line_2__c = detailsWrapper.confirmAddressDetails.addressLine2 != null ? detailsWrapper.confirmAddressDetails.addressLine2 : accountUpdate.Address_Line_2__c;
                    accountUpdate.Town__c = detailsWrapper.confirmAddressDetails.town != null ? detailsWrapper.confirmAddressDetails.town : accountUpdate.Town__c;
                    accountUpdate.Country__c = detailsWrapper.confirmAddressDetails.country != null ? detailsWrapper.confirmAddressDetails.country : accountUpdate.Country__c;
                    accountUpdate.Postcode__c = detailsWrapper.confirmAddressDetails.postCode != null ? detailsWrapper.confirmAddressDetails.postCode : accountUpdate.Postcode__c;
                    accountUpdate.Previous_Address_Line_1__c = detailsWrapper.confirmAddressDetails.previousAddressLine1 != null ? detailsWrapper.confirmAddressDetails.previousAddressLine1 : accountUpdate.Previous_Address_Line_1__c;
                    accountUpdate.Previous_Address_Line_2__c = detailsWrapper.confirmAddressDetails.previousAddressLine2 != null ? detailsWrapper.confirmAddressDetails.previousAddressLine2 : accountUpdate.Previous_Address_Line_2__c;
                    accountUpdate.Previous_Town__c = detailsWrapper.confirmAddressDetails.previousTown != null ? detailsWrapper.confirmAddressDetails.previousTown : accountUpdate.Previous_Town__c;
                    accountUpdate.Previous_Country__c = detailsWrapper.confirmAddressDetails.previousCountry != null ? detailsWrapper.confirmAddressDetails.previousCountry : accountUpdate.Previous_Country__c;
                    accountUpdate.Previous_Postcode__c = detailsWrapper.confirmAddressDetails.previousPostCode != null ? detailsWrapper.confirmAddressDetails.previousPostCode : accountUpdate.Previous_Postcode__c;
                    accountUpdate.National_Insurance_Number__c = detailsWrapper.confirmAddressDetails.nationalInsNumber != null ? detailsWrapper.confirmAddressDetails.nationalInsNumber : accountUpdate.National_Insurance_Number__c;
                    accountUpdate.Date_of_Birth__c = detailsWrapper.confirmAddressDetails.dateOfBirth != null ? detailsWrapper.confirmAddressDetails.dateOfBirth : accountUpdate.Date_of_Birth__c;
                    accountUpdate.Date_Moved_to_Current_Address__c = detailsWrapper.confirmAddressDetails.dateSCMoved != null ? detailsWrapper.confirmAddressDetails.dateSCMoved : accountUpdate.Date_Moved_to_Current_Address__c;
                    accountUpdate.Nationality__c = detailsWrapper.confirmAddressDetails.nationality != null ? detailsWrapper.confirmAddressDetails.nationality : accountUpdate.Nationality__c;
                }
                
                // Emergancy Contact Details
                if(detailsWrapper.confirmEmergancyContactDetails != null)
                {
                    accountUpdate.Emergency_Contact_Name__c = detailsWrapper.confirmEmergancyContactDetails.EmergencyContactName != null ? detailsWrapper.confirmEmergancyContactDetails.EmergencyContactName : accountUpdate.Emergency_Contact_Name__c;
                    accountUpdate.Emergency_Contact_Relationship__c = detailsWrapper.confirmEmergancyContactDetails.EmergencyContactRelation != null ? detailsWrapper.confirmEmergancyContactDetails.EmergencyContactRelation : accountUpdate.Emergency_Contact_Relationship__c;
                    accountUpdate.Emergency_Contract_Telephone_Number__c = detailsWrapper.confirmEmergancyContactDetails.EmergencyContactNumber != null ? detailsWrapper.confirmEmergancyContactDetails.EmergencyContactNumber : accountUpdate.Emergency_Contract_Telephone_Number__c;
                    
                }

                // Govt Gateway Details
                if(detailsWrapper.confirmGovtGatewayDetails != null)
                {
                    accountUpdate.Do_You_Have_Unique_Tax_Reference_Number__c = detailsWrapper.confirmGovtGatewayDetails.uniqueTaxRefNumber != null ? detailsWrapper.confirmGovtGatewayDetails.uniqueTaxRefNumber : accountUpdate.Do_You_Have_Unique_Tax_Reference_Number__c;
                    accountUpdate.URT_Number_Entry__c = detailsWrapper.confirmGovtGatewayDetails.URTNumberEntry != null ? detailsWrapper.confirmGovtGatewayDetails.URTNumberEntry : accountUpdate.URT_Number_Entry__c;
                    accountUpdate.Do_You_Have_VAT_Number__c = detailsWrapper.confirmGovtGatewayDetails.VATNumber != null ? detailsWrapper.confirmGovtGatewayDetails.VATNumber : accountUpdate.Do_You_Have_VAT_Number__c;
                    accountUpdate.aed0n7__VAT_Registration_Number__c = detailsWrapper.confirmGovtGatewayDetails.VATNumberEntry != null ? detailsWrapper.confirmGovtGatewayDetails.VATNumberEntry : accountUpdate.aed0n7__VAT_Registration_Number__c;
                    accountUpdate.know_Govt_Gateway_details__c = detailsWrapper.confirmGovtGatewayDetails.KnowGovtGatewayDetails != null ? detailsWrapper.confirmGovtGatewayDetails.KnowGovtGatewayDetails : accountUpdate.know_Govt_Gateway_details__c;
                    accountUpdate.Govt_Gateway_Details__c = detailsWrapper.confirmGovtGatewayDetails.GovtGatewayEntry != null ? detailsWrapper.confirmGovtGatewayDetails.GovtGatewayEntry : accountUpdate.Govt_Gateway_Details__c;
                    accountUpdate.Govt_Gateway_Username__c = detailsWrapper.confirmGovtGatewayDetails.govtGatewayUsername != null ? detailsWrapper.confirmGovtGatewayDetails.govtGatewayUsername : accountUpdate.Govt_Gateway_Username__c;
                    accountUpdate.Govt_Gateway_Password__c = detailsWrapper.confirmGovtGatewayDetails.govtGatewayPassword != null ? detailsWrapper.confirmGovtGatewayDetails.govtGatewayPassword : accountUpdate.Govt_Gateway_Password__c;
                }
                
                // Bank Details
                if(detailsWrapper.confirmBankDetails != null)
                {
                    accountUpdate.Bank_Account_Name__c = detailsWrapper.confirmBankDetails.bankAccountName != null ? detailsWrapper.confirmBankDetails.bankAccountName : accountUpdate.Bank_Account_Name__c;
                    accountUpdate.Bank_Account_No__c = detailsWrapper.confirmBankDetails.bankAccountNo != null ?  detailsWrapper.confirmBankDetails.bankAccountNo : accountUpdate.Bank_Account_No__c;
                    accountUpdate.Sort_Code__c = detailsWrapper.confirmBankDetails.sortCode != null ? detailsWrapper.confirmBankDetails.sortCode : accountUpdate.Sort_Code__c;
                    accountUpdate.Who_do_you_bank_with__c = detailsWrapper.confirmBankDetails.bankWithName != null ? detailsWrapper.confirmBankDetails.bankWithName : accountUpdate.Who_do_you_bank_with__c;
                	
                    if (accountUpdate.Is_Existing_Driver__c) {
                        accountUpdate.SC_Status__c = 'Documents Completed';
                    } else {
                        accountUpdate.SC_Status__c = 'Contracts Pending'; 
                    }
                    
                }
                
                
                // Right To Work Details
                if(detailsWrapper.confirmRightToWorkDetails != null)
                {
                    accountUpdate.Citizenship_Immigration_status__c = detailsWrapper.confirmRightToWorkDetails.citi_Immi_status != null ? detailsWrapper.confirmRightToWorkDetails.citi_Immi_status : accountUpdate.Citizenship_Immigration_status__c;
                    accountUpdate.Right_to_work_document__c = detailsWrapper.confirmRightToWorkDetails.rtwDoc != null ?  detailsWrapper.confirmRightToWorkDetails.rtwDoc : accountUpdate.Right_to_work_document__c;
                    accountUpdate.Settled_Status__c = detailsWrapper.confirmRightToWorkDetails.settledStatus != null ? detailsWrapper.confirmRightToWorkDetails.settledStatus : accountUpdate.Settled_Status__c;
                    accountUpdate.Date_of_Entry__c = detailsWrapper.confirmRightToWorkDetails.dateOfEntry != null ?  Date.valueOf(detailsWrapper.confirmRightToWorkDetails.dateOfEntry) : accountUpdate.Date_of_Entry__c;
                    accountUpdate.RTW_Expiry_Date__c = detailsWrapper.confirmRightToWorkDetails.expiryDate != null ?  Date.valueOf(detailsWrapper.confirmRightToWorkDetails.expiryDate) : accountUpdate.RTW_Expiry_Date__c;
                	accountUpdate.Access_Code__c = detailsWrapper.confirmRightToWorkDetails.accessCode != null ? detailsWrapper.confirmRightToWorkDetails.accessCode : accountUpdate.Access_Code__c;
                    accountUpdate.Biometric_Evidence__c = detailsWrapper.confirmRightToWorkDetails.biometricEvidence != null ? detailsWrapper.confirmRightToWorkDetails.biometricEvidence : accountUpdate.Biometric_Evidence__c;
                }
                
                // Driving License Details
                if(detailsWrapper.confirmDrivingLicenseDetails != null)
                {
                    accountUpdate.Driving_Licence_Number__c = detailsWrapper.confirmDrivingLicenseDetails.licenseNumber != null ? detailsWrapper.confirmDrivingLicenseDetails.licenseNumber : accountUpdate.Driving_Licence_Number__c;
                    accountUpdate.Points_on_Licence__c = detailsWrapper.confirmDrivingLicenseDetails.pointOfLicense != null ?  detailsWrapper.confirmDrivingLicenseDetails.pointOfLicense : accountUpdate.Points_on_Licence__c;
                    accountUpdate.Driving_Licence_Expiry_Date__c = detailsWrapper.confirmDrivingLicenseDetails.licenseExpiryDate != null ?  Date.valueOf(detailsWrapper.confirmDrivingLicenseDetails.licenseExpiryDate) : accountUpdate.Driving_Licence_Expiry_Date__c;
					accountUpdate.Type_of_licence__c = detailsWrapper.confirmDrivingLicenseDetails.typeOfLicense != null ? detailsWrapper.confirmDrivingLicenseDetails.typeOfLicense : accountUpdate.Type_of_licence__c;
                    accountUpdate.Additional_licence_categories__c = detailsWrapper.confirmDrivingLicenseDetails.licenseCategory != null ? String.valueOf(detailsWrapper.confirmDrivingLicenseDetails.licenseCategory) : accountUpdate.Additional_licence_categories__c;
                }
            }
            
            Update accountList;
        }
        
        
        

        return null;
    }
    
    public static List<Account> getAccount(String email, String encryptedKey)
    {  
        email = email.toLowerCase();
        return [SELECT Id, Name, Generate_ID__c, Main_Contractor__c,Main_Contractor__r.Include_in_vat__c,Main_Contractor__r.Name, First_Name__c, Last_Name__c,phone, Email__c, Nationality__c, 
                Date_of_Birth__c, National_Insurance_Number__c, Do_You_Have_Unique_Tax_Reference_Number__c,URT_Number_Entry__c, Generate_Product_Type__c,SC_Product__c,VAT_Registration_SC_Product__c,
                Date_Expires__c, Date_Signed__c, Fee_Type__c, Do_You_Have_VAT_Number__c,aed0n7__VAT_Registration_Number__c, Next_Client_Fee_Waived__c, VAT_Period__c,SC_Status__c, 
                Previous_Country__c, Previous_Address_Line_1__c, Effective_Date_of_VAT_Registration__c, VAT_Scheme__c,Confirm_Video__c,
                Previous_Town__c, Previous_Postcode__c, Flat_Rate_First_Year_Discount__c,Confirm_Service_Terms__c, 
                Previous_Address_Line_2__c, Town__c, Country__c, Postcode__c, Address_Line_1__c, Address_Line_2__c,Confirm_Form64__c,know_Govt_Gateway_details__c,
                Govt_Gateway_Password__c, Date_Moved_to_Current_Address__c, Govt_Gateway_Username__c, GDPR_Statement__c,Govt_Gateway_Details__c,Emergency_Contact_Name__c,Emergency_Contact_Relationship__c,Emergency_Contract_Telephone_Number__c,
                Sign_Offers_News__c, Main_Contractor_ID__c, Company_Name__c, Emergency_Contact__c,Sort_Code__c,Bank_Account_No__c,Bank_Account_Name__c,Who_do_you_bank_with__c,
                Flat_Rate_First_Year_Ends__c, Preffered_Language__c, Busineess_Rate__c, SubContractor_URL__c,End_User__r.Name,SC_Depot__r.Name ,EncryptedKey__c,Is_Existing_Driver__c,
                Last_Confirmed_Stage__c,
                Citizenship_Immigration_status__c, Right_to_work_document__c, Settled_Status__c, Date_of_Entry__c, Access_Code__c, Biometric_Evidence__c,RTW_Expiry_Date__c,
                Driving_Licence_Number__c, Points_on_Licence__c, Driving_Licence_Expiry_Date__c, Type_of_licence__c, Additional_licence_categories__c
                FROM Account where Email__c =:email And EncryptedKey__c=:encryptedKey Limit 1];
    }
    
    @AuraEnabled
    public static String prefferLanguage(){
        List<String> prefferLanguageList = new List<String>();
        Schema.DescribeFieldResult prefferLanguageResult = account.Preffered_Language__c.getDescribe();
        List<Schema.PicklistEntry> prefferLanguagePicklist = prefferLanguageResult.getPicklistValues();
        
        for(Schema.PicklistEntry picklistValues : prefferLanguagePicklist){
            
            prefferLanguageList.add(picklistValues.getValue());
        } 
        
        if(prefferLanguageList.size() > 0){
            return JSON.serialize(prefferLanguageList);
        }else{
            return null;
        }
    }
    
    @AuraEnabled
    public static String nationality(){
        List<String> nationalityList = new List<String>();
        Schema.DescribeFieldResult nationalityResult = account.Nationality__c.getDescribe();
        List<Schema.PicklistEntry> nationalityPicklist = nationalityResult.getPicklistValues();
        
        for(Schema.PicklistEntry picklistValues : nationalityPicklist){
            
            nationalityList.add(picklistValues.getValue());
        } 
        
        if(nationalityList.size() > 0){
            return JSON.serialize(nationalityList);
        }else{
            return null;
        }
    }
    
    global class ConfirmDetailsWrapper
    {
        
        public String signUpEmail {get;set;}
        public String encryptedKey {get; set;}
        public Boolean GDPRStatement{get;set;}
        public Boolean signOffersNews{get;set;}
        public String lastConfirmStage {get;set;}
        public String selectedProduct {get;set;}
        public String selectedAddOnProduct {get;set;}
        public confirmBasicDetails confirmBasicDetails {get;set;}
        public confirmAddressDetails confirmAddressDetails {get;set;}
        public confirmEmergancyContactDetails confirmEmergancyContactDetails {get;set;}
        public confirmGovtGatewayDetails confirmGovtGatewayDetails {get;set;}
        public confirmBankDetails confirmBankDetails {get;set;}  
        public confirmRightToWorkDetails confirmRightToWorkDetails {get;set;} 
        public confirmDrivingLicenseDetails confirmDrivingLicenseDetails {get;set;} 
    }
    
    global class confirmDrivingLicenseDetails{
        public String licenseNumber {get;set;}
        public String pointOfLicense{get;set;}
        public String licenseExpiryDate {get;set;}
        public String typeOfLicense {get;set;}
        public String licenseCategory {get;set;}
    }
    
     global class confirmRightToWorkDetails{
        public String citi_Immi_status {get;set;}
        public String rtwDoc{get;set;}
        public String settledStatus {get;set;}
        public String dateOfEntry {get;set;}
        public String accessCode {get;set;}
        public String biometricEvidence {get;set;}
        public String expiryDate {get;set;}
    }
    
    global class confirmBasicDetails{
        public String firstName {get;set;}
        public String lastName{get;set;}
        public String phone {get;set;}
        public String email {get;set;}
        public String preferredLanguage {get;set;}
    }
    global class confirmAddressDetails{
        public String addressLine1 {get;set;}
        public String addressLine2 {get;set;}
        public String town {get;set;}
        public String country {get;set;}
        public String postCode {get;set;}
        public String previousAddressLine1 {get;set;}
        public String previousAddressLine2 {get;set;}
        public String previousTown {get;set;}
        public String previousCountry {get;set;}
        public String previousPostCode {get;set;}
        public String nationalInsNumber {get;set;}
        public date dateOfBirth {get;set;}
        public date dateSCMoved {get;set;}
        public String nationality {get;set;}     
    }
    
    global class confirmEmergancyContactDetails{
        public String EmergencyContactName {get;set;}
        public String EmergencyContactRelation {get;set;}
        public String EmergencyContactNumber {get;set;}  
    }
    global class confirmGovtGatewayDetails{
        public String uniqueTaxRefNumber {get;set;}
        public String URTNumberEntry {get;set;}
        public String VATNumber {get;set;}
        public String VATNumberEntry {get;set;}
        public String KnowGovtGatewayDetails {get;set;}
        public String GovtGatewayEntry {get;set;} 
        public String govtGatewayUsername {get;set;}
        public String govtGatewayPassword {get;set;}    
    }
    
    global class confirmBankDetails{
        public String bankAccountName {get;set;}
        public String bankAccountNo {get;set;}
        public String sortCode{get;set;}
        public String bankWithName{get;set;}
    }
    
    
}