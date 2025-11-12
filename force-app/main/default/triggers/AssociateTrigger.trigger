trigger AssociateTrigger on Associate__c (after update, after insert, after delete) {
    
    // Get custom settings, Check object trigger settings, if disabled then go back
    Metadata_Control__c cs = Metadata_Control__c.getInstance();
    if(cs != null && (cs.Disable_All__c || cs.Associate_Disable_Trigger__c) ){
        return ;
    } 

    if(trigger.isAfter){
        if(trigger.isUpdate)
        {
            AssociateTriggerHandler.afterUpdate(trigger.new,Trigger.oldMap); 
        }
        
    }
}