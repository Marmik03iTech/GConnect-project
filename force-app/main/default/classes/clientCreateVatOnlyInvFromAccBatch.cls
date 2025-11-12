global with sharing class clientCreateVatOnlyInvFromAccBatch implements Database.Batchable<sObject>,Database.stateful {  
	
    List<Account> accList = new List<Account>();
    Organization org = [SELECT Id,Name FROM Organization where id=:UserInfo.getOrganizationId() limit 1];
    
    String orgName = org.Name;
    String orgId  = org.Id;
   
    global  clientCreateVatOnlyInvFromAccBatch(List<Account> acc) {
        accList = acc;
        initialize();
    }
    
    global void initialize(){
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
      String query = 'Select id,Name from Account Where ID IN:accList ';   
      return Database.getQueryLocator(query);  
    }
    
    global void execute(Database.BatchableContext BC, List<Account> acc) {		
        clientCreateVATOnlyInvFromAccPosting.createVI(acc);
    }
    
    global void finish(Database.BatchableContext BC) {
     
    }
}