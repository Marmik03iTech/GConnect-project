trigger IncidentTrigger on Incident__c (after insert, after update) {
    
    Map<String, Object> flags = ConnectAppController.getAutoSettingFlags();
    Boolean isIncidentDisabled = (Boolean) flags.get('isIncidentDisabled');
    if (!isIncidentDisabled) {
    	if (Trigger.isAfter && Trigger.isInsert) {
            IncidentTriggerHandler.handleAfterInsert(Trigger.new);
        }    
    }
}