public without sharing class DriverFinanceController {
    
    @AuraEnabled
    public static List<Account> accountFiancialInformationData(String recordId){
            List<Account> result = new List<Account>();
            result = [SELECT Id,Bank_Account_Name__c,VAT_Number_Entry__c,VAT_Registration__c,Sort_Code__c,Bank_Account_No__c, VAT_Status__c,UTR_Registration_Status__c,VAT_Number__c,URT_Number_Entry__c,Effective_Date_of_VAT_Registration__c
                        FROM Account 
                        Where Id =:recordId
                        ];
            
            return result;    
    }
}