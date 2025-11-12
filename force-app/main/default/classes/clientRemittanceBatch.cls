global with sharing class clientRemittanceBatch implements Database.Batchable<sObject>,Database.stateful {  
	
    List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
    public Date paymentDate { get; set; }
    public String bankAccount { get; set; }
    public String journalDescription { get; set; }
    
    Organization org = [SELECT Id,Name FROM Organization where id=:UserInfo.getOrganizationId() limit 1];
    
    String orgName = org.Name;
    String orgId  = org.Id;
    
     global  clientRemittanceBatch(List<Pay_Sheet__c> csihList, Date selectedDate, String selectedPicklistValue, String selectedJournalDescription) {
        paysheetList = csihList;
        paymentDate = selectedDate; 
        bankAccount = selectedPicklistValue;
        journalDescription = selectedJournalDescription;
        initialize();
    }
    
    global void initialize(){
        
    }
   
    global Database.QueryLocator start(Database.BatchableContext BC) {
      String query = 'Select id,Name,End_User__c,Total_Income_VAT__c,Total_Gross_Amount__c,Net_Remittance_Amount_2__c,Generate_Product__r.Is_Accountancy__c,From_Date__c,To_Date__c, Total_Income__c, Total_Deductions__c, Generate_Product_Gross_Amount__c, Net_Remittance_Amount__c,Depot_Code__c,Time_Period__c,Main_Contractor__c,Client_Account__c from Pay_Sheet__c Where ID IN:paysheetList ';   
      return Database.getQueryLocator(query);  
    }
   
    global void execute(Database.BatchableContext BC, List<Pay_Sheet__c> payList) {	
       
        clientRemittancePosting KPClass = new clientRemittancePosting();
        KPClass.createKM(payList,paymentDate, bankAccount, journalDescription);
    }
    
    global void finish(Database.BatchableContext BC) {
     
    }
}