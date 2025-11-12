global with sharing class clientPaysheetCalcNRTransactionsBatch implements Database.Batchable<sObject>,Database.stateful {   
	
    List<Pay_Sheet__c> missingPaysheetList = new List<Pay_Sheet__c>();
    String transactionType;
    Organization org = [SELECT Id,Name FROM Organization where id=:UserInfo.getOrganizationId() limit 1];
    
    String orgName = org.Name;
    String orgId  = org.Id;
    
     global  clientPaysheetCalcNRTransactionsBatch(List<Pay_Sheet__c> sortedpaysheetList) {
        missingPaysheetList = sortedpaysheetList;       
    }
    
    global void initialize(){
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
      String query = 'Select id,Name from Pay_Sheet__c Where ID IN:missingPaysheetList ';   
      return Database.getQueryLocator(query);  
    }
    
    global void execute(Database.BatchableContext BC, List<Pay_Sheet__c> paysheetList) {
       String errorMessageReturn = clientPaysheetGenerateTransactions.calcNR(paysheetList);  //clientPaysheetGenerateTransactions.calcNR(paysheetList);    
    }
    
    global void finish(Database.BatchableContext BC) {
    	
    }
}