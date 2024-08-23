public class AccountTriggerHandler {
    
    public static void afterInsert(List<Account> accountList)
    {
		String clinetRecordTypeID;
        List<RecordType> clientRecType = [SELECT Id, Name, DeveloperName, IsActive,NamespacePrefix  FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = TRUE AND NamespacePrefix = 'aedCn7' LIMIT 1];
        //String clinetRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Client').getRecordTypeId();
        
        if(!clientRecType.isEmpty()){
            clinetRecordTypeID = clientRecType[0].Id;
        }

        List<string> accountsToUpdate = new List<string>();
        for (Account acc : accountList) {
            if(acc.RecordTypeId == clinetRecordTypeID)
            {
                accountsToUpdate.add(acc.id);
            }
        }
        if(accountsToUpdate.size() > 0)
        {
            // Limit the number of records per callout to respect the callout limit
            Integer batchSize = 50; // Or adjust as needed
            List<List<String>> accountBatches = new List<List<String>>();
            
            // Split records into batches
            for (Integer i = 0; i < accountsToUpdate.size(); i += batchSize) {
                List<String> batch = new List<String>();
                for (Integer j = i; j < Math.min(i + batchSize, accountsToUpdate.size()); j++) {
                    batch.add(accountsToUpdate[j]);
                }
                accountBatches.add(batch);
            }
            
            // Enqueue each batch for processing
            for (List<String> accountBatch : accountBatches) {
                updateAccounts(accountBatch);
            }
            
        }
    }
    
    public static void afterUpdate(List<Account> accountList,Map<Id,Account> oldMap)
    {
        List<RecordType> rt1 = [SELECT Id, Name, DeveloperName, IsActive,NamespacePrefix  FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = TRUE AND NamespacePrefix = 'aedCn7' LIMIT 1];
        //String clinetRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Client').getRecordTypeId();
        String clinetRecordTypeID = rt1[0].Id;
        List<Account> accountListSendEmail = new List<Account>();
        List<Account> accountListWelcomeEmailDC = new List<Account>();
        List<Account> accountListWelcomeEmailEngaged = new List<Account>();
        List<String> accountListSendSMS = new List<String>();
        for(Account acc: accountList)
        {
            if(acc.RecordTypeId == clinetRecordTypeID && acc.EncryptedKey__c != oldMap.get(acc.Id).EncryptedKey__c && acc.EncryptedKey__c != null)
            {
                accountListSendEmail.add(acc);
                accountListSendSMS.add(acc.Id);
            }
            if (acc.SC_Status__c != oldMap.get(acc.Id).SC_Status__c) {
                if (acc.SC_Status__c == 'Documents Completed'){
                    accountListWelcomeEmailDC.add(acc);
                }else if (acc.SC_Status__c == 'Engaged'){
                    accountListWelcomeEmailEngaged.add(acc);
                }
                
            }
        }
        if(accountListSendEmail.size()>0)
        {
            sendEmailNotification(accountListSendEmail);
            
            //sendSMStoCustomer(accountListSendSMS);
            System.enqueueJob(new SendSMSQueueableJob(accountListSendSMS));
        }
        if(accountListWelcomeEmailDC.size()>0)
        {
            sendWelcomeEmailDC(accountListWelcomeEmailDC);
        }
        if(accountListWelcomeEmailEngaged.size()>0)
        {
            sendWelcomeEmailEngaged(accountListWelcomeEmailEngaged);
        }
    }
    
    @future(callout=true)
    public static void updateAccounts(List<String> accountIds) {
        List<Account> accountsToUpdate = new List<Account>();
        for (string accId : accountIds) {
            // Generate encrypted key
            String encryptedKey = generateEncryptedKey(accId, Datetime.now());
            // Update Account
            Account acc = new Account();
            acc.Id = accId;
            acc.EncryptedKey__c = encryptedKey;
            Account accrec=new Account();
            accrec.id=accId;
            accrec.EncryptedKey__c=encryptedKey;
            accrec.SubContractor_URL__c = CuttlyService.shortUrl(System.Label.SubContractorURL+'?id='+encryptedKey);
            if(accrec.SubContractor_URL__c==''){
                accrec.SubContractor_URL__c =System.Label.SubContractorURL+'?id='+encryptedKey;
            }
            accountsToUpdate.add(accrec);
        }
        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;            
        }        
    }
    public static String generateEncryptedKey(Id accountId, Datetime currentTime) {
        String unencryptedKey = accountId + '_' + currentTime.format('yyyy-MM-dd HH:mm:ss');
        Blob hash = Crypto.generateDigest('MD5', Blob.valueOf(unencryptedKey));
        String encryptedKey = EncodingUtil.convertToHex(hash);
        //String encryptedKey = EncodingUtil.base64Encode(Blob.valueOf(unencryptedKey));
        return encryptedKey;
    }
    
    public static void sendEmailNotification(List<Account> accountList)
    {
        EmailTemplate et = [Select id,HtmlValue, Subject from EmailTemplate where name = 'Sub Contractor Email' limit 1];
        OrgWideEmailAddress[] owea = [SELECT Id,Address FROM OrgWideEmailAddress WHERE displayName =: label.noReplyOrgWideEmail];
        List<Contact> lstContact=[select id from contact limit 1];
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();
        for (Account acc : accountList) 
        {
            if(String.isNotBlank(acc.Email__c) && String.isNotBlank(acc.SubContractor_URL__c) && !lstContact.isEmpty())
            {
                //String url = acc.SubContractor_URL__c;
                //String name= acc.First_Name__c+' '+acc.Last_Name__c;
                //String emailBody = et.HtmlValue.replace('{{Url}}', url)
                  // .replace('{{name}}', name);
                
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                 if ( owea.size() > 0 ) {
                    mail.setOrgWideEmailAddressId(owea.get(0).Id); 
                }
                mail.setToAddresses(new String[]{acc.Email__c});
                //mail.setSaveAsActivity(false); 
                mail.setTemplateId(et.Id); 
                //mail.setSubject(et.Subject); 
                //mail.setHtmlBody(emailBody); 
                mail.SettargetObjectId(lstContact[0].Id);
                mail.setWhatId(acc.Id); 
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
    public static void sendWelcomeEmailDC(List<Account> accountList)
    {
        EmailTemplate et = [Select id,HtmlValue, Subject from EmailTemplate where name = 'Sub Contractor Welcome Email' limit 1];
        OrgWideEmailAddress[] owea = [SELECT Id,Address FROM OrgWideEmailAddress WHERE displayName =: label.noReplyOrgWideEmail];
        List<Contact> lstContact=[select id from contact limit 1];
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();
        for (Account acc : accountList) 
        {
            if(String.isNotBlank(acc.Email__c))
            {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                 if ( owea.size() > 0 ) {
                    mail.setOrgWideEmailAddressId(owea.get(0).Id); 
                }
                mail.setToAddresses(new String[]{acc.Email__c});
                mail.setTemplateId(et.Id); 
                mail.SettargetObjectId(lstContact[0].Id);
                mail.setWhatId(acc.Id); 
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
    
    public static void sendWelcomeEmailEngaged(List<Account> accountList)
    {
        System.debug('account list found--'+accountList);
        EmailTemplate et = [Select id,HtmlValue, Subject from EmailTemplate where name = 'Sub Contractor Welcome Email For Invoicing Product' limit 1];
        Connect_Product__c[] scp = [SELECT Id,name FROM Connect_Product__c where name =: label.productNameForEmailSend];
        OrgWideEmailAddress[] owea = [SELECT Id,Address FROM OrgWideEmailAddress WHERE displayName =: label.noReplyOrgWideEmail];
        List<Contact> lstContact=[select id from contact limit 1];
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();
        if (scp.size() > 0) { 
            for (Account acc : accountList) 
                {
                    if(String.isNotBlank(acc.Email__c) &&  acc.SC_Product__c == scp[0].Id)
                    {
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        if ( owea.size() > 0 ) {
                            mail.setOrgWideEmailAddressId(owea.get(0).Id); 
                        }
                        mail.setToAddresses(new String[]{acc.Email__c});
                        mail.setTemplateId(et.Id); 
                        mail.SettargetObjectId(lstContact[0].Id);
                        mail.setWhatId(acc.Id); 
                        mail.setTreatTargetObjectAsRecipient(false);
                        mailList.add(mail);

                    }else{
                        System.debug('Error: Email Not found');
                    }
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