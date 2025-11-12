public class SendContractDocumentBatch  implements Database.Batchable<sObject>,Schedulable ,Database.Stateful,Database.AllowsCallouts {
    public Database.QueryLocator start(Database.BatchableContext BC){
        
        List<AsyncApexJob> listAA=[Select Id, Status,ApexClassId,ApexClass.Name, NumberOfErrors, 
                                   JobItemsProcessed,TotalJobItems, ExtendedStatus 
                                   From AsyncApexJob 
                                   Where ApexClass.Name='SendContractDocumentBatch'
                                   And Status in ('Holding','Processing')];
        if(listAA.size()>0){
            return Database.getQueryLocator([SELECT Id,Application__r.First_Name__c, Application__r.Last_Name__c, Application__r.Email__c, Application__r.Gconnect_Account__r.Name,Application__r.Gconnect_Account__r.Email__c,Application__r.Main_Contractor__c,End_User__c FROM Associate__c WHERE SC_Status__c = 'Contracts Pending' limit 0]); 
        }
        
        return Database.getQueryLocator([SELECT Id, Application__r.First_Name__c, Application__r.Last_Name__c, Application__r.Email__c, Application__r.Gconnect_Account__r.Name,Application__r.Gconnect_Account__r.Email__c,Application__r.Main_Contractor__c,End_User__c FROM Associate__c WHERE SC_Status__c = 'Contracts Pending']);
    }
    public void execute(Database.BatchableContext BC, List<Associate__c> listAccount){
        List<String> mainContractorIds = new List<String>();
        List<String> endUserIds = new List<String>();
        for(Associate__c acc : listAccount){
            if(acc.Application__r.Main_Contractor__c != null && acc.End_User__c != null){
                mainContractorIds.add(acc.Application__r.Main_Contractor__c);
                endUserIds.add(acc.End_User__c);
            }
        }
        Map<String,String> contractorEnduserWiseDocumentLink =  new Map<String,String>();
        for(MainContractorEndUserAssociation__c mainContractorEndUser : [SELECT Id,End_User__c,Main_Contractor__c,Docusign_Template_Id__c FROM MainContractorEndUserAssociation__c 
                                                                         WHERE Main_Contractor__c = :mainContractorIds AND End_User__c = :endUserIds]){
            contractorEnduserWiseDocumentLink.put(mainContractorEndUser.Main_Contractor__c+'_'+mainContractorEndUser.End_User__c,mainContractorEndUser.Docusign_Template_Id__c);
        }
        for(Associate__c acc : listAccount){
            if(contractorEnduserWiseDocumentLink.containsKey(acc.Application__r.Main_Contractor__c+'_'+acc.End_User__c)){
                SendEnvelopeFromBatch.sendEnvelope(acc.Id,acc.Application__r.First_Name__c + ' ' +acc.Application__r.Last_Name__c, acc.Application__r.Email__c,contractorEnduserWiseDocumentLink.get(acc.Application__r.Main_Contractor__c+'_'+acc.End_User__c));
                acc.SC_Status__c = 'Contracts Sent';
            }
            
        }
        update listAccount;
    }
    public void finish(Database.BatchableContext BC){
        
    }
    public void execute(SchedulableContext sc) {
        SendContractDocumentBatch b = new SendContractDocumentBatch(); 
        database.executebatch(b,1);
    }
    
    
}