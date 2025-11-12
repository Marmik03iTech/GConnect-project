global with sharing class clientVATPaymentFromAccBatch implements Database.Batchable<sObject>,Database.stateful {  
	
    List<Account> siList = new List<Account>();
    public Date fromDate { get; set; }
    public Date toDate { get; set; }
    public String bankAccount { get; set; }
    public String journalDescription { get; set; }
    
    Organization org = [SELECT Id,Name FROM Organization where id=:UserInfo.getOrganizationId() limit 1];
    
    String orgName = org.Name;
    String orgId  = org.Id;
    
     global  clientVATPaymentFromAccBatch(List<Account> csihList, Date selectedFromDate, Date selectedToDate) {
        siList = csihList;
        fromDate = selectedFromDate;
        toDate =  selectedToDate;
        initialize();
    }
    
    global void initialize(){
        
    }
   
    global Database.QueryLocator start(Database.BatchableContext BC) {
      String query = 'Select id,Name,Account.aed0n7__Tax_Treatment__r.Name,Account.aed0n7__Tax_Country__c,aedCn7__Client_VAT_Number__c,aedCn7__Post_FRS_Income__c,aedCn7__VAT_Effective_Date__c,aedCn7__Flat_Rate_VAT_First_Year_Discount__c,aedCn7__VAT_Flat_Rate__c,aedCn7__VAT_Registered__c  from Account Where ID IN:siList ';   
      return Database.getQueryLocator(query);  
    }
   
    global void execute(Database.BatchableContext BC, List<Account> clientSIList) {	
       
        clientVATPaymentFromAccPosting KPClass = new clientVATPaymentFromAccPosting();
        KPClass.createKV(clientSIList,fromDate, toDate);
    }
    
    global void finish(Database.BatchableContext BC) {
     
    }
}