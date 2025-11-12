trigger RotaAssignmentTrigger on Rota_Assignment__c (after insert, after update) {


     Metadata_Control__c config = Metadata_Control__c.getInstance();
    // Skip trigger if ROTA functionality is disabled
    if (config != null && config.ROTA_Functionality_Disabled__c) {
        return;
    }

    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            RotaAssignmentTriggerHandler.handleAfterInsert(Trigger.new);
        }
        if (Trigger.isUpdate) {
            RotaAssignmentTriggerHandler.handleAfterUpdate(Trigger.oldMap, Trigger.newMap);
        }
    }
}