trigger SetFileVisibilityForAccounts on ContentDocumentLink (before insert) {
for (ContentDocumentLink cdl : Trigger.new) {
          if (cdl.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Account') {
               cdl.visibility = 'AllUsers';
          }
     }
}