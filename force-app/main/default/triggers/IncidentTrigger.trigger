trigger IncidentTrigger on Incident__c (after insert, after update) {
    
    if (Trigger.isAfter && Trigger.isInsert) {
        IncidentTriggerHandler.handleAfterInsert(Trigger.new);
    }

}