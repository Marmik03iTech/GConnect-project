global with sharing class clientKMHoldFRSIBatch implements Database.Batchable<sObject>,Database.stateful {  
	
    List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
    public Date paymentDate { get; set; }
    public String bankAccount { get; set; }
    public String journalDescription { get; set; }
    
    Organization org = [SELECT Id,Name FROM Organization where id=:UserInfo.getOrganizationId() limit 1];
    
    String orgName = org.Name;
    String orgId  = org.Id;
    
     global  clientKMHoldFRSIBatch(List<Pay_Sheet__c> csihList, Date selectedDate, String selectedPicklistValue, String selectedJournalDescription) {
        paysheetList = csihList;
        paymentDate = selectedDate; 
        bankAccount = selectedPicklistValue;
        journalDescription = selectedJournalDescription;
        initialize();
    }
    
    global void initialize(){
        
    }
   
    global Database.QueryLocator start(Database.BatchableContext BC) {
      String query = 'Select id,Name,Pay_Back_FRS_Income__c,Pay_back_FRS_Income_Created__c,Net_Remittance_Amount__c,Depot_Code__c,Time_Period__c,Main_Contractor__c,Client_Account__c,Client_Account__r.Pay_back_FRS_Income__c from Pay_Sheet__c Where ID IN:paysheetList AND Client_Account__r.Pay_back_FRS_Income__c = True';   
      return Database.getQueryLocator(query);  
    }
   
    global void execute(Database.BatchableContext BC, List<Pay_Sheet__c> payList) {	
       
        clientKMHoldFRSIPosting KPClass = new clientKMHoldFRSIPosting();
        KPClass.createKM(payList,paymentDate, bankAccount, journalDescription);
    }
    
    global void finish(Database.BatchableContext BC) {
     
    }
}