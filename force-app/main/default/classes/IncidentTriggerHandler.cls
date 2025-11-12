public class IncidentTriggerHandler {

     public static void handleAfterInsert(List<Incident__c> newIncidents) {
        List<String> applicationIds = new List<String>();
        Set<Id> incidentIdSet =  new Set<Id>();
        Map<Id,String> applicationEndUserMap = new Map<Id,String>();
        Map<Id,String> applicationIncidentMap = new Map<Id,String>();
        for (Incident__c incident : newIncidents) {
            if (incident.Driver__c != null) {
                incidentIdSet.add(incident.Id);
                applicationIds.add(incident.Driver__c);   
                
                applicationIncidentMap.put(incident.Driver__c, incident.Type__c);
            }

        }
        if(!incidentIdSet.isEmpty()){
            for(Incident__c incident : [SELECT Id, Driver__c, End_User__c, End_User__r.Name FROM Incident__c WHERE Id IN: incidentIdSet]){
                applicationEndUserMap.put(incident.Driver__c, incident.End_User__r.Name);
            }
     
        }
        

        if (!applicationIds.isEmpty()) {
            List<Account> applicationsToSendNotifications = [SELECT Id, Name, Email__c, EncryptedKey__c, Phone, Main_Contractor__c, Main_Contractor__r.Name
                                                                        FROM Account WHERE Id IN :applicationIds];
			List<Account> sendEmailNotificationList = new List<Account>();
            Set<Id> toBeUpdatedApplicationId = new Set<Id>();
            
            if(!applicationsToSendNotifications.isEmpty()){
                for(Account appRec: applicationsToSendNotifications){
                    // if(appRec.Incident_URL__c == null){
                    //     toBeUpdatedApplicationId.add(appRec.Id);
                    // }
                    //else{
                        //toBeUpdatedApplicationId.add(appRec.Id);
                        sendEmailNotificationList.add(appRec);
                    //}
                }
            }

            

            // List<Application__c> updatedApplicationList = new List<Application__c>();
            // if(!toBeUpdatedApplicationId.isEmpty()){
            //     //updateApplications(toBeUpdatedApplicationId);
            //     updatedApplicationList = [SELECT Id, Name, Email__c, EncryptedKey__c, Phone, 
            //                                         Main_Contractor__c, Client_Name__c , Main_Contractor__r.Name
            //                                 FROM Application__c WHERE Id IN :toBeUpdatedApplicationId];
            // }
            // if(!updatedApplicationList.isEmpty()){
            //     sendEmailNotificationList.addAll(updatedApplicationList);
            // }
            
            // List<String> applicationListSendSMS = new List<String>();
            // if(!sendEmailNotificationList.isEmpty()){
            //     sendEmailNotification(sendEmailNotificationList, applicationEndUserMap, applicationIncidentMap);
            //     for(Account appRecord : sendEmailNotificationList){
            //         applicationListSendSMS.add(appRecord.Id);
            //     }
            // }// Commented On 16-10-2025 as Shree told us to do 


            // if(!applicationListSendSMS.isEmpty()){
            //     System.enqueueJob(new SendSMSQueueableJob(applicationListSendSMS, 'newIncident'));
            // }
        }
    }

    // @future(callout=true)
    // public static void updateApplications(Set<Id> applicationIds) {
    //     List<Application__c> applications = [SELECT Id, EncryptedKey__c, Incident_URL__c FROM Application__c WHERE Id IN :applicationIds];
    //     List<Application__c> appsToUpdate = new List<Application__c>();

    //     for (Application__c app : applications) {

    //             String encryptedKey = app.EncryptedKey__c;
    //             String fullUrlIncident = System.Label.Incident_URL + '?id=' + encryptedKey;

    //            // String shortenedURL = CuttlyService.shortUrl(fullUrlIncident);

    //             if (String.isNotBlank(fullUrlIncident)) {
    //                 app.Incident_URL__c = fullUrlIncident;
    //                 appsToUpdate.add(app);
    //             } else {
    //                 System.debug('Failed to shorten URL for Application: ' + app.Id);
    //             }
            
    //     }
    //     if (!appsToUpdate.isEmpty()) {
    //         update appsToUpdate;
    //     }
    // }
    /*// Commented On 16-10-2025 as Shree told us to do 
    public static void sendEmailNotification(List<Account> applicationList, Map<Id,String> applicationEndUserMap, Map<Id,String> applicationIncidentMap) {
        EmailTemplate emailTemplate = [SELECT Id, HtmlValue, Subject FROM EmailTemplate WHERE Name = 'Email to Subcontractor when Incident created' LIMIT 1];
        OrgWideEmailAddress[] owea = [SELECT Id,Address FROM OrgWideEmailAddress WHERE displayName =: label.noReplyOrgWideEmail];
        List<Contact> lstContact=[select id from contact limit 1];
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();

        String currentDate = DateTime.now().format('dd/MM/yyyy');
        for(Account application : applicationList){
            //if(String.isNotBlank(application.Email__c) && String.isNotBlank(application.Incident_URL__c) && !lstContact.isEmpty())
            if(String.isNotBlank(application.Email__c) && !lstContact.isEmpty())
            {
                Messaging.SingleEmailMessage eMail = new Messaging.SingleEmailMessage();
                String url = '';//application.Incident_URL__c;
                
                String emailBody = emailTemplate.HtmlValue.replace('{{Type}}', applicationIncidentMap.get(application.Id))
                                                        .replace('{{EndUserName}}', applicationEndUserMap.get(application.Id))
                                                        .replace('{{MainContractorName}}', application.Main_Contractor__r.Name)
                                                       // .replace('{{IncidentURL}}', '')//application.Incident_URL__c != null ? application.Incident_URL__c : '')
                                                        .replace('{{clientName}}', application.Name)
                                                        .replace('{{Today}}', currentDate);
               



                if (owea.size() > 0) {
                    eMail.setOrgWideEmailAddressId(owea.get(0).Id);
                }
                eMail.setToAddresses(new String[]{application.Email__c});
                eMail.setTemplateId(emailTemplate.Id);
                eMail.setTargetObjectId(lstContact[0].Id); 
                eMail.setWhatId(application.Id);
                eMail.setHtmlBody(emailBody); 
                eMail.setTreatTargetObjectAsRecipient(false);
                mailList.add(eMail);
                
            }
        }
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
        
    }*/

}