global class EmailSentFieldResetBatch implements Database.Batchable<SObject>, Schedulable {
    global Database.QueryLocator start(Database.BatchableContext BC) {
        // Query all records where the field is true
         List<AsyncApexJob> listAA=[Select Id, Status,ApexClassId,ApexClass.Name, NumberOfErrors, 
                                   JobItemsProcessed,TotalJobItems, ExtendedStatus 
                                   From AsyncApexJob 
                                   Where ApexClass.Name='EmailSentFieldResetBatch'
                                   And Status in ('Holding','Processing')];
        if(listAA.size()>0){
            return Database.getQueryLocator([SELECT Id,aedCn7__CL_Email_Sent__c FROM aedCn7__Client_Sales_Invoice_Header__c WHERE aedCn7__CL_Email_Sent__c = TRUE limit 0]); 
        }
        
        return Database.getQueryLocator([SELECT Id,aedCn7__CL_Email_Sent__c FROM aedCn7__Client_Sales_Invoice_Header__c WHERE aedCn7__CL_Email_Sent__c = TRUE]);
        
    }
    
    global void execute(Database.BatchableContext BC, List<aedCn7__Client_Sales_Invoice_Header__c> scope) {
        // Set the aedCn7__CL_Email_Sent__c to false
        List<aedCn7__Client_Sales_Invoice_Header__c> updatedEmailSentField = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        
        for (aedCn7__Client_Sales_Invoice_Header__c record : scope) {
            record.aedCn7__CL_Email_Sent__c = FALSE;
            updatedEmailSentField.add(record);
        }
        if(updatedEmailSentField.size() > 0){
            update updatedEmailSentField;
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        // Do any post-processing if needed
    }
    
    global void execute(SchedulableContext sc) {
        EmailSentFieldResetBatch batch = new EmailSentFieldResetBatch();
        Database.executeBatch(batch);
    }
}