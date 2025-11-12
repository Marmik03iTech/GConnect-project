global with sharing class clientPaysheetCalcNRFITransactionsBatch implements Database.Batchable<sObject>,Database.stateful {   
	
    List<Pay_Sheet__c> clientAllSelectedPaysheetList = new List<Pay_Sheet__c>();
    List<Pay_Sheet__c> reducedPaysheetList = new List<Pay_Sheet__c>();
    List<Pay_Sheet__c> createFIPaysheetList = new List<Pay_Sheet__c>();
    List<Pay_Sheet__c> skippedPaysheetList = new List<Pay_Sheet__c>();
    //List<Pay_Sheet__c> missingPaysheets = new List<Pay_Sheet__c>();
    String transactionType;
    Organization org = [SELECT Id,Name FROM Organization where id=:UserInfo.getOrganizationId() limit 1];
    
    String orgName = org.Name;
    String orgId  = org.Id;
    
     global  clientPaysheetCalcNRFITransactionsBatch(List<Pay_Sheet__c> selectedpaysheetList, List<Pay_Sheet__c> sortedpaysheetList, String transactionTypeInput) {
        createFIPaysheetList = selectedpaysheetList;
        skippedPaysheetList = sortedpaysheetList;
        transactionType = transactionTypeInput;
        /*Set<Id> reducedPaysheetSet = new Set<Id>();
         
       // Add all the IDs from the reducedPaysheetList to the set
        for (Pay_Sheet__c paySheet : reducedPaysheetList) {
            reducedPaysheetSet.add(paySheet.Id);
        }

    	// Get the Pay_Sheet__c records from clientAllSelectedPaysheetList that are not in reducedPaysheetList
        for (Pay_Sheet__c paySheet : clientAllSelectedPaysheetList) {
            if (!reducedPaysheetSet.contains(paySheet.Id)) {
                missingPaysheets.add(paySheet);
            }
        }*/
    }
    
    global void initialize(){
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
      String query = 'Select id,Name from Pay_Sheet__c Where ID IN:createFIPaysheetList ';   
      return Database.getQueryLocator(query);  
    }
    
    global void execute(Database.BatchableContext BC, List<Pay_Sheet__c> paysheetList) {
       String errorMessageReturn = clientPaysheetGenerateTransactions.paysheetFI(paysheetList);  //clientPaysheetGenerateTransactions.calcNR(paysheetList);    
    }
    
    global void finish(Database.BatchableContext BC) {
    	clientPaysheetCalcNRTransactionsBatch batchObj1 = new clientPaysheetCalcNRTransactionsBatch(skippedPaysheetList);
        Id jobId1 = Database.executeBatch(batchObj1, 1);  
    }
}