trigger UserTrigger on User (after insert, after update) {
	
    // Get custom settings, Check object trigger settings, if disabled then go back
    Metadata_Control__c cs = Metadata_Control__c.getInstance();
    if(cs != null && (cs.Disable_All__c || cs.User_Disable_Trigger__c) ){
        return ;
    } 

    if(Trigger.isAfter){
        if(Trigger.isInsert || Trigger.isUpdate){
            UserTriggerHandler.shareAccountsWithContractor(Trigger.New, Trigger.OldMap);
        }
    }
}