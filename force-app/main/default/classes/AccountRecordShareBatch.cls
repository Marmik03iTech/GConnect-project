public without sharing class AccountRecordShareBatch implements Database.Batchable<sObject>,Schedulable {
    
    public Map<Id,List<Id>> mainContractorWiseUsers=new Map<Id,List<Id>>();
   
    public Database.QueryLocator start(Database.BatchableContext BC){
        
        return Database.getQueryLocator([SELECT Id, Gconnect_Account__c,Main_Contractor__c FROM Application__c WHERE Main_Contractor__c = :mainContractorWiseUsers.keySet() AND Gconnect_Account__c != null  ]);
       
    }
    
    public void execute(Database.BatchableContext BC, List<Application__c> applicationList){
        List<AccountShare> sharesToInsert = new List<AccountShare>();
        for(Application__c app: applicationList)
        {   
            for (Id userId : mainContractorWiseUsers.get(app.Main_Contractor__c)) {
                AccountShare share = new AccountShare();
                share.AccountId = app.Gconnect_Account__c;
                share.UserOrGroupId = userId;
                share.AccountAccessLevel = 'Edit';
                share.OpportunityAccessLevel = 'None';
                share.CaseAccessLevel = 'None';
                share.RowCause = Schema.AccountShare.RowCause.Manual;
                sharesToInsert.add(share);
            }
        } 
        
        if (!sharesToInsert.isEmpty()) {
            List<Database.SaveResult>  saveResult =  Database.Insert(sharesToInsert, false);
        }
    }
    
    public void finish(Database.BatchableContext BC){
        
    }
    public void execute(SchedulableContext sc) {
        AccountRecordShareBatch b = new AccountRecordShareBatch(); 
        database.executebatch(b,200);
    }
}