global with sharing class clientCreateVatOnlyInvFromAccBatch implements Database.Batchable<sObject>,Database.stateful {  
	
    List<Account> accList = new List<Account>();
    public Date fromDate { get; set; }
    public Date toDate { get; set; }
    public Date invoiceDate { get; set; }
    public String customerReference { get; set; }
    
    Organization org = [SELECT Id,Name FROM Organization where id=:UserInfo.getOrganizationId() limit 1];
    
    String orgName = org.Name;
    String orgId  = org.Id;
   
    global  clientCreateVatOnlyInvFromAccBatch(List<Account> acc, Date selectedFromDate, Date selectedToDate, Date selectedInvoiceDate, String selectedCustomerReference) {
        accList = acc;
        fromDate = selectedFromDate; 
        toDate = selectedToDate; 
        invoiceDate = selectedInvoiceDate;
        customerReference = selectedCustomerReference;
        
        initialize();
    }
    
    global void initialize(){
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
      String query = 'Select id,Name from Account Where ID IN:accList ';   
      return Database.getQueryLocator(query);  
    }
    
    global void execute(Database.BatchableContext BC, List<Account> acc) {		
        
        clientCreateVATOnlyInvFromAccPosting KPClass = new clientCreateVATOnlyInvFromAccPosting();
        KPClass.createVI(acc, fromDate, toDate, invoiceDate, customerReference);
    }
    
    global void finish(Database.BatchableContext BC) {
     
    }
}