global with sharing class clientBulkCalcFRSIBatch implements Database.Batchable<sObject>,Database.stateful {  
	
    List<Account> clientSalesInvoiceHeaderList = new List<Account>();
    Organization org = [SELECT Id,Name FROM Organization where id=:UserInfo.getOrganizationId() limit 1];
    
    String orgName = org.Name;
    String orgId  = org.Id;
    public Date selectedFromDate { get; set; }
    public Date selectedToDate { get; set; }
    
     global  clientBulkCalcFRSIBatch(List<Account> csihList, Date fromDate, Date toDate) {
        clientSalesInvoiceHeaderList = csihList;
        selectedFromDate = fromDate;
        selectedToDate = toDate;
        initialize();
    }
    
    global void initialize(){
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
      String query = 'Select id,Name from Account Where ID IN:clientSalesInvoiceHeaderList ';   
      return Database.getQueryLocator(query);  
    }
    
    global void execute(Database.BatchableContext BC, List<Account> csihList) {		
        clientBulkCalcFRSIPosting.calcFRSI(csihList,selectedFromDate,selectedToDate);
    }
    
    global void finish(Database.BatchableContext BC) {
     
    }
}