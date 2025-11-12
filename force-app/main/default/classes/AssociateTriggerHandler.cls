public class AssociateTriggerHandler {
    
    public static void afterUpdate(List<Associate__c> newList, Map<Id, Associate__c> oldMap) {
        Set<Id> welcomeEmailAssociateIds = new Set<Id>();
        Set<Id> relatedAccountIds = new Set<Id>();
        for (Associate__c assObj : newList) {
            Associate__c oldAssObj = oldMap.get(assObj.Id);
            if (assObj.SC_Status__c != oldAssObj.SC_Status__c && assObj.SC_Status__c == 'Documents Completed') {
                welcomeEmailAssociateIds.add(assObj.Id);
            }
            if(assObj.Application__c != null){
                relatedAccountIds.add(assObj.Application__c);
            }
        }
        
        if(!relatedAccountIds.isEmpty()){
            updateApplicationStatus(relatedAccountIds, newList);
        }
        
        if (!welcomeEmailAssociateIds.isEmpty()) {
            sendWelcomeEmailDC(welcomeEmailAssociateIds);
        }
    }
    
    public static void updateApplicationStatus(Set<Id> appIds, List<Associate__c> newList){
        
        Map<Id, Application__c> appMap = new Map<Id, Application__c>(
            [SELECT Id, SC_Status__c FROM Application__c WHERE Id IN :appIds]
        );
        
        Map<Id, String> appWiseUpdatedStatus = new Map<Id, String>();
        
        for (Associate__c assObj : newList) {
            Id appId = assObj.Application__c;
            if (appId == null || !appMap.containsKey(appId)) {
                continue;
            }
            
            String currentStatus = !appWiseUpdatedStatus.containsKey(appId) ? appMap.get(appId).SC_Status__c : appWiseUpdatedStatus.get(appId);
            String newStatus = null;
            
            if (assObj.SC_Status__c == 'Contracts Sent' && currentStatus == 'Contracts Pending') {
                newStatus = 'Contracts Sent';
            } else if (assObj.SC_Status__c == 'Documents Completed' && currentStatus == 'Contracts Sent') {
                newStatus = 'Documents Completed';
            }
            
            if (newStatus != null) {
                appWiseUpdatedStatus.put(appId, newStatus);
            }
        }
        
        List<Application__c> appsToUpdate = new List<Application__c>();
        for (Id appId : appWiseUpdatedStatus.keySet()) {
            appsToUpdate.add(new Application__c(Id = appId, SC_Status__c = appWiseUpdatedStatus.get(appId)));
        }
        if (!appsToUpdate.isEmpty()) {
            update appsToUpdate;
        }
    }
    
    
    public static void sendWelcomeEmailDC(Set<Id> associateIds) {
        System.debug('Associate IDs received: ' + associateIds);
        
        if (associateIds == null || associateIds.isEmpty()) {
            System.debug('No associate IDs provided.');
            return;
        }
        
        EmailTemplate et = [ SELECT Id, HtmlValue, Subject FROM EmailTemplate WHERE Name = 'Sub Contractor Welcome Email' LIMIT 1];
        
        List<OrgWideEmailAddress> owea = [SELECT Id, Address FROM OrgWideEmailAddress WHERE DisplayName = :Label.noReplyOrgWideEmail];
        
        List<Contact> contactList = [SELECT Id FROM Contact LIMIT 1];
        if (contactList.isEmpty()) {
            System.debug('No contact found for target object. Exiting.');
            return;
        }
        
        Contact dummyContact = contactList[0];
        
        List<Associate__c> assocList = [
            SELECT Application__r.Gconnect_Account__r.Email__c
            FROM Associate__c 
            WHERE Id IN :associateIds
        ];
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();
        
        for (Associate__c app : assocList) 
        {
            if(String.isNotBlank(app.Application__r.Gconnect_Account__r.Email__c))
            {
                
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                if ( owea.size() > 0 ) {
                    mail.setOrgWideEmailAddressId(owea.get(0).Id); 
                }
                mail.setToAddresses(new String[]{app.Application__r.Gconnect_Account__r.Email__c});
                mail.setTemplateId(et.Id); 
                mail.SettargetObjectId(contactList[0].Id);
                mail.setWhatId(app.Id); 
                mail.setTreatTargetObjectAsRecipient(false);
                mailList.add(mail);
                
            }else{
                System.debug('Error: Email Not found');
            }
        }
        
        // Send the emails
        if (!mailList.isEmpty()) {
            List<Messaging.SendEmailResult> sendResults = Messaging.sendEmail(mailList);
            for (Messaging.SendEmailResult result : sendResults) {
                if (result.isSuccess()) {
                    System.debug('Email sent successfully.');
                } else {
                    System.debug('Failed to send email: ' + result.getErrors()[0].getMessage());
                }
            }
        } else {
            System.debug('No emails to send.');
        }
    }
    
}