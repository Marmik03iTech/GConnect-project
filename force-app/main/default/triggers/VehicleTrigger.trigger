trigger VehicleTrigger on Vehicle__c (after update) {

    Metadata_Control__c config = Metadata_Control__c.getInstance();
    // Skip trigger if vehicle functionality is disabled
    if (config != null && config.VMS_Funcionaliy_Disabled__c) {
        return;
    }


    if(Trigger.isAfter){
       
        if(Trigger.isUpdate){
            VehicleTriggerHandler.handleAfterUpdate(Trigger.oldMap, Trigger.newMap);
        }
    }
}