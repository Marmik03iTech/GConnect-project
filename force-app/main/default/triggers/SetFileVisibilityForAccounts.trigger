trigger SetFileVisibilityForAccounts on ContentDocumentLink (before insert) {
    
    // Get custom settings, Check object trigger settings, if disabled then go back
    Metadata_Control__c cs = Metadata_Control__c.getInstance();
    if(cs != null && (cs.Disable_All__c || cs.ContentDocumentLink_Disable_Trigger__c) ){
        return ;
    } 
    
    for (ContentDocumentLink cdl : Trigger.new) {
        // Check if LinkedEntityId is not null
        if (cdl.LinkedEntityId != null) {
            // Get the SObject type and compare it to 'Account'
            if (cdl.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Account'
               || cdl.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Application__c'
               || cdl.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Associate__c') {
                cdl.Visibility = 'AllUsers';
            }
        }
    }
}