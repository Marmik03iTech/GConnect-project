global with sharing class clientPaysheetTransactionsBatch implements Database.Batchable<sObject>,Database.stateful {   
	
    List<Pay_Sheet__c> clientPaysheetList = new List<Pay_Sheet__c>();
    String transactionType;
    Organization org = [SELECT Id,Name FROM Organization where id=:UserInfo.getOrganizationId() limit 1];
    
    String orgName = org.Name;
    String orgId  = org.Id;
    
     global  clientPaysheetTransactionsBatch(List<Pay_Sheet__c> paysheetList, String transactionTypeInput) {
        clientPaysheetList = paysheetList;
        transactionType = transactionTypeInput;
    //    system.debug(SalesInvoiceHeaderList);
        initialize();
    }
    
    global void initialize(){
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
      String query = 'Select id,Name from Pay_Sheet__c Where ID IN:clientPaysheetList ';   
      return Database.getQueryLocator(query);  
    }
    
    global void execute(Database.BatchableContext BC, List<Pay_Sheet__c> paysheetList) {
        if(transactionType == 'KI'){
        	String errorMessageReturn = clientPaysheetGenerateTransactions.paysheetKI(paysheetList);    
        }
		else if(transactionType == 'FI'){
        	clientPaysheetGenerateTransactions.paysheetFI(paysheetList);    
        }
		/*else if(transactionType == 'CI'){
        	clientPaysheetGenerateTransactions.paysheetCI(paysheetList);    
        } */
    }
    
    global void finish(Database.BatchableContext BC) {
     
    }
}