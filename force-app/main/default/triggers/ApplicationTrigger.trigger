trigger ApplicationTrigger on Application__c (before insert,after insert,before update, after update) {
    
    // Get custom settings, Check object trigger settings, if disabled then go back
    Metadata_Control__c cs = Metadata_Control__c.getInstance();
    if(cs != null && (cs.Disable_All__c || cs.Application_Disable_Trigger__c) ){
        return ;
    } 

    if(trigger.isInsert)
    {
        if(trigger.isAfter)
        {
            ApplicationTriggerHandler.afterInsert(trigger.new);
            ApplicationTriggerHandler.shareAccountWithAssociateContractor(trigger.new,null);   
        } 
    } 
    if(trigger.isUpdate)
    {
        
        if(trigger.isAfter)
        {
           ApplicationTriggerHandler.afterUpdate(trigger.new,Trigger.oldMap);   
           ApplicationTriggerHandler.shareAccountWithAssociateContractor(trigger.new,Trigger.oldMap);   
        }
    }
}