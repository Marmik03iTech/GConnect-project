global class ScheduledYotiEmailBatch implements Database.Batchable<sObject>,Schedulable {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            'Select Id, First_Name__c,Email__c,Yoti_Session_URL__c from Account WHERE Yoti_Email_Sent__c = \'Pending\''
        );
    }
    
    global void execute(Database.BatchableContext BC, List<Account> scope) {
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        YotiIDV__Session_Configuration__c sessionConfigList = [SELECT Name, YotiIDV__Email_Body__c,
                                                               YotiIDV__Email_Subject__c, YotiIDV__Email_Template_Id__c FROM YotiIDV__Session_Configuration__c WHERE
                                                               Name='KYC AML Check' LIMIT 1];
        EmailTemplate emailTemplate = [SELECT Id, Subject, HtmlValue, Body FROM EmailTemplate WHERE Id = :sessionConfigList.YotiIDV__Email_Template_Id__c LIMIT 1];
        //fetching contact 
        Contact con = [Select Id from Contact Limit 1];
        
        //fetching orgwideemail
        OrgWideEmailAddress orgAdd = [select Id, Address, DisplayName from OrgWideEmailAddress where Address = 'no-reply@generateconnect.co.uk' Limit 1];
        
        for (Account acc : scope) {
            
            String emailBody = emailTemplate.HtmlValue != null ? emailTemplate.HtmlValue : emailTemplate.Body;
            
            if (emailBody != null) {
                emailBody = emailBody.replace('{!Account.First_Name__c}', acc.First_Name__c);
                emailBody = emailBody.replace('{!yoti_Session_Url}', acc.Yoti_Session_URL__c);
            }
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new List<String>{acc.Email__c});
            mail.setTemplateId(emailTemplate.Id);
            mail.setTargetObjectId(con.Id);
            mail.setTreatTargetObjectAsRecipient(false);
            mail.setOrgWideEmailAddressId(orgAdd.Id);
            mail.setSubject(emailTemplate.Subject);
            mail.setHtmlBody(emailBody);
            
            emails.add(mail);
            
            // Mark Email as Sent
            acc.Yoti_Email_Sent__c = 'Email Sent';
        }
        
        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
            update scope;
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        System.debug('Batch Email Processing Complete.');
    }
    
     global void execute(SchedulableContext sc) {
        Database.executeBatch(new ScheduledYotiEmailBatch(), 1);
    }
}