trigger ContentDocumentLinkTrigger on ContentDocumentLink (after insert) {
    
    // Get custom settings, Check object trigger settings, if disabled then go back
    Metadata_Control__c cs = Metadata_Control__c.getInstance();
    if(cs != null && (cs.Disable_All__c || cs.ContentDocumentLink_Disable_Trigger__c) ){
        return ;
    } 

    if(trigger.isInsert)
    {
        if(trigger.isAfter)
        {
            Set<Id> appIds = new Set<Id>();
            
            for (ContentDocumentLink cdl : Trigger.new) {
                Id recordId = (Id) cdl.LinkedEntityId;
                String objName = recordId.getSObjectType().getDescribe().getName();
                if (cdl.LinkedEntityId != null && objName == 'Application__c') { 
                    appIds.add(recordId);
                }
            }
            System.debug('appIds@@'+appIds);
            if (!appIds.isEmpty()) {
                System.debug('Enter in Handler');
                ContentDocumentLinkHandler.shareWithAccounts(appIds, Trigger.new);
            }
        }
    }
}