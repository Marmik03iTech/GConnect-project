/*
Shree Hari :: 1 August 2025 :: Changing the account SC status to engaged on Account SC_Status__c field when all the applications are disengaed or single application is disengaged.
*/

public class ApplicationTriggerHandler {
	
    public static void afterInsert(List<Application__c> applicationList)
    {
        List<string> appsToUpdate = new List<string>();
        for (Application__c app : applicationList) {
            appsToUpdate.add(app.id);
        }
        if(appsToUpdate.size() > 0)
        {
            // Limit the number of records per callout to respect the callout limit
            Integer batchSize = 50; // Or adjust as needed
            List<List<String>> applicationBatches = new List<List<String>>();

            for (Integer i = 0; i < appsToUpdate.size(); i += batchSize) {
                List<String> batch = new List<String>();
                for (Integer j = i; j < Math.min(i + batchSize, appsToUpdate.size()); j++) {
                    batch.add(appsToUpdate[j]);
                }
                applicationBatches.add(batch);
            }
            
            for (List<String> appBatch : applicationBatches) {
                System.debug('appBatch-->'+ appBatch);
                updateApplications(appBatch);
            }
        }
    }
    
    public static void afterUpdate(List<Application__c> applicationList,Map<Id,Application__c> oldMap){
        List<Application__c> appListSendEmail = new List<Application__c>();
        List<Application__c> appListWelcomeEmailDC = new List<Application__c>();
        List<Application__c> appListWelcomeEmailEngaged = new List<Application__c>();
        List<String> appListSendSMS = new List<String>();
        Set<Id> appIdSet = new Set<Id>();
        for(Application__c appObj: applicationList)
        {   
            appIdSet.add(appObj.Id);
            if( appObj.EncryptedKey__c != oldMap.get(appObj.Id).EncryptedKey__c && appObj.EncryptedKey__c != null)
            {
                appListSendEmail.add(appObj);
                appListSendSMS.add(appObj.Id);
            }
            if (appObj.SC_Status__c != oldMap.get(appObj.Id).SC_Status__c) {
                if (appObj.SC_Status__c == 'Documents Completed'){
                    appListWelcomeEmailDC.add(appObj);
                }else if (appObj.SC_Status__c == 'Engaged'){
                    appListWelcomeEmailEngaged.add(appObj);
                }
                
            }
        }
        /* modify logic
         * String gNumber;
        if(!appIdSet.isEmpty()){
            Associate__c associateData = [
                SELECT Id, Account__c, Application__c, Account__r.Generate_ID__c FROM Associate__c WHERE Application__c In :appIdSet LIMIT 1
            ];
            if(associateData != null){
                gNumber = associateData.Account__r.Generate_ID__c;
            }
        }*/
        /*if(appListWelcomeEmailDC.size()>0)
        {
            sendWelcomeEmailDC(appListWelcomeEmailDC);
        }*/
        if(appListWelcomeEmailEngaged.size()>0)
        {
            sendWelcomeEmailEngaged(appListWelcomeEmailEngaged);
        }
        if(appListSendEmail.size()>0)
        {
            sendEmailNotification(appListSendEmail);
            
            System.enqueueJob(new SendSMSQueueableJob(appListSendSMS, 'newContractor'));
        }

        updateAccountScStatus(applicationList,oldMap);

    }

    @future(callout=true)
    public static void updateApplications(List<String> applicationIds) {
        List<Application__c> appsToUpdate = new List<Application__c>();
        for (string appId : applicationIds) {
            // Generate encrypted key
            String encryptedKey = generateEncryptedKey(appId, Datetime.now());
            Application__c apprec = new Application__c();
            apprec.id = appId;
            apprec.EncryptedKey__c = encryptedKey;
            apprec.SubContractor_URL__c = CuttlyService.shortUrl(System.Label.SubContractorURL+'?id='+encryptedKey);
            if(apprec.SubContractor_URL__c == '' || apprec.SubContractor_URL__c == null){
                apprec.SubContractor_URL__c = System.Label.SubContractorURL+'?id='+encryptedKey;
            }
            appsToUpdate.add(apprec);
        }
        if (!appsToUpdate.isEmpty()) {
            update appsToUpdate;            
        }        
    }

    public static String generateEncryptedKey(Id recordtId, Datetime currentTime) {
        String unencryptedKey = recordtId + '_' + currentTime.format('yyyy-MM-dd HH:mm:ss');
        Blob hash = Crypto.generateDigest('MD5', Blob.valueOf(unencryptedKey));
        String encryptedKey = EncodingUtil.convertToHex(hash);
        return encryptedKey;
    }

    public static void sendEmailNotification(List<Application__c> applicatioList)
    {
        System.debug('account list found--'+applicatioList);
        EmailTemplate et = [Select id,HtmlValue, Subject from EmailTemplate where name = 'Sub Contractor Email' limit 1];
        OrgWideEmailAddress[] owea = [SELECT Id,Address FROM OrgWideEmailAddress WHERE displayName =: label.noReplyOrgWideEmail];
        List<Contact> lstContact=[select id from contact limit 1];
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();
        for (Application__c app : applicatioList) 
        {
            if(String.isNotBlank(app.Email__c) && String.isNotBlank(app.SubContractor_URL__c) && !lstContact.isEmpty())
            {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                 if ( owea.size() > 0 ) {
                    mail.setOrgWideEmailAddressId(owea.get(0).Id); 
                }
                mail.setToAddresses(new String[]{app.Email__c});
                mail.setTemplateId(et.Id); 
                mail.SettargetObjectId(lstContact[0].Id);
                mail.setWhatId(app.Id); 
                mail.setTreatTargetObjectAsRecipient(false);
                
                mailList.add(mail);

            }else{
                System.debug('Error: Email Not found');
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
    }

    public static void sendWelcomeEmailDC(List<Application__c> applicatioList)
    {
        System.debug('account list found--'+applicatioList);
        EmailTemplate et = [Select id,HtmlValue, Subject from EmailTemplate where name = 'Sub Contractor Welcome Email' limit 1];
        OrgWideEmailAddress[] owea = [SELECT Id,Address FROM OrgWideEmailAddress WHERE displayName =: label.noReplyOrgWideEmail];
        List<Contact> lstContact=[select id from contact limit 1];
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();
        for (Application__c app : applicatioList) 
        {
            if(String.isNotBlank(app.Email__c))
            {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                 if ( owea.size() > 0 ) {
                    mail.setOrgWideEmailAddressId(owea.get(0).Id); 
                }
                mail.setToAddresses(new String[]{app.Email__c});
                mail.setTemplateId(et.Id); 
                mail.SettargetObjectId(lstContact[0].Id);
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

    public static void sendWelcomeEmailEngaged(List<Application__c> applicatioList)
    {
        System.debug('account list found--'+applicatioList);
        EmailTemplate et = [Select id,HtmlValue, Subject from EmailTemplate where name = 'Sub Contractor Welcome Email For Invoicing Product' limit 1];
        Connect_Product__c[] scp = [SELECT Id,name FROM Connect_Product__c where name =: label.productNameForEmailSend];
        OrgWideEmailAddress[] owea = [SELECT Id,Address FROM OrgWideEmailAddress WHERE displayName =: label.noReplyOrgWideEmail];
        List<Contact> lstContact=[select id from contact limit 1];
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();

        
        if (scp.size() > 0) { 
            for (Application__c app : applicatioList) 
                {
                    
                    if(String.isNotBlank(app.Email__c) &&  app.SC_Product__c == scp[0].Id)
                    {
                        /*String emailHtml = et.HtmlValue;
                        emailHtml = emailHtml
                            .replace('{firstName}', app.First_Name__c != null ? app.First_Name__c : 'there')
                            .replace('{GNumber}', app.G_Number__c != null ? app.G_Number__c : 'N/A');*/
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        if ( owea.size() > 0 ) {
                            mail.setOrgWideEmailAddressId(owea.get(0).Id); 
                        }
                        mail.setToAddresses(new String[]{app.Email__c});
                        mail.setTemplateId(et.Id); 
                        mail.SettargetObjectId(lstContact[0].Id);
                        mail.setWhatId(app.Id); 
                        //mail.setHtmlBody(emailHtml);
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
    
    public static void shareAccountWithAssociateContractor(List<Application__c> applicationList, Map<Id,Application__c> oldMap){
        Set<String> accountToContractors = new Set<String>();
        Set<Id> contractorIds = new Set<Id>();
        for(Application__c app: applicationList)
        {   
            if(app.Gconnect_Account__c != null && app.Main_Contractor__c != null &&
               (oldMap == null || (oldMap !=null && (oldMap.get(app.Id).Gconnect_Account__c != app.Gconnect_Account__c || oldMap.get(app.Id).Main_Contractor__c != app.Main_Contractor__c))))
            {
                accountToContractors.add(app.Gconnect_Account__c  + ':' + app.Main_Contractor__c);
                contractorIds.add(app.Main_Contractor__c);
            }
        } 
       
        if(accountToContractors.size() > 0){
            shareAccountWithMainContractor(accountToContractors, contractorIds);
        }
    }
    
    public static void shareAccountWithMainContractor(Set<String> accountToContractors, Set<Id> contractorIds){
        // Fetch all users whose Contact.AccountId == contractor account
        Map<Id, List<Id>> contractorUsersMap = getUsersForContractors(contractorIds);
        
        // Share Account__c with users of Main_Contractor__c
        List<AccountShare> sharesToInsert = new List<AccountShare>();
        for (String accountToContractor : accountToContractors) {
            String[] parts = accountToContractor.split(':');
            Id accId = Id.valueOf(parts[0]);
            Id contractorId = Id.valueOf(parts[1]);
            
            if (contractorUsersMap.containsKey(contractorId)) {
                for (Id userId : contractorUsersMap.get(contractorId)) {
                    AccountShare share = new AccountShare();
                    share.AccountId = accId;
                    share.UserOrGroupId = userId;
                    share.AccountAccessLevel = 'Edit';
                    share.OpportunityAccessLevel = 'None';
                    share.CaseAccessLevel = 'None';
                    share.RowCause = Schema.AccountShare.RowCause.Manual;
                    sharesToInsert.add(share);
                }
            }
        }
        
        if (!sharesToInsert.isEmpty()) {
            List<Database.SaveResult>  saveResult =  Database.Insert(sharesToInsert, false);
        }
    }
    
    public static Map<Id,List<Id>> getUsersForContractors(Set<Id> contractorIds){
        Map<Id, List<Id>> result = new Map<Id, List<Id>>();
        List<User> users = [SELECT Id, Contact.AccountId FROM User 
                            WHERE Contact.AccountId IN :contractorIds];
        
        for (User u : users) {
            if (!result.containsKey(u.Contact.AccountId)) {
                result.put(u.Contact.AccountId, new List<Id>());
            }
            result.get(u.Contact.AccountId).add(u.Id);
        }
        return result;
    }

    public static void updateAccountScStatus(List<Application__c> applicationList, Map<Id,Application__c> oldMap){

        Set<Id> appIdSet = new Set<Id>();
        Set<Id> accountIdSet = new Set<Id>();
        Map<Id, Integer> acctToMaxIdx = new Map<Id, Integer>();
        Map<Id, String>  acctToTopStatus = new Map<Id, String>();

        if(!applicationList.isEmpty()){
            for(Application__c app : applicationList){
                if(app.Gconnect_Account__c != null && app.SC_Status__c != oldMap.get(app.Id).SC_Status__c ){
                    appIdSet.add(app.Id);
                    accountIdSet.add(app.Gconnect_Account__c);
                }
            }
        }
        if (accountIdSet.isEmpty()) {
            return;
        }
        Map<Id, Integer> acctTotalCount = new Map<Id, Integer>();
        Map<Id, Integer> acctDisengagedCount = new Map<Id, Integer>();
        Map<Id, Integer> acctFailedCount = new Map<Id, Integer>();

        // Get picklist value by order
        Schema.DescribeFieldResult dr = Application__c.SC_Status__c.getDescribe();
        List<Schema.PicklistEntry> picklistValues = dr.getPicklistValues();
        Map<String, Integer> scStatusOrderMap = new Map<String, Integer>();
        for (Integer i = 0; i < picklistValues.size(); i++) {
            if(picklistValues[i].getValue() != 'Disengaged' && picklistValues[i].getValue() != 'Failed Onboarding'){
                scStatusOrderMap.put( picklistValues[i].getValue(), i );
            }
        }
        
        
        if(!accountIdSet.isEmpty()){
            for(Application__c  application : [SELECT Id, Gconnect_Account__c, SC_Status__c, Gconnect_Account__r.SC_Status__c 
                                                FROM Application__c 
                                                WHERE Gconnect_Account__c IN :accountIdSet 
                                                AND  SC_Status__c != NULL])
            {
                String SC_Status = application.SC_Status__c;
                Id acctId = application.Gconnect_Account__c;

                acctTotalCount.put(acctId, acctTotalCount.get(acctId) == null ? 1 : acctTotalCount.get(acctId) + 1);
                if (SC_Status == 'Disengaged') {
                    acctDisengagedCount.put(acctId, acctDisengagedCount.get(acctId) == null ? 1 : acctDisengagedCount.get(acctId) + 1);
                } else if (SC_Status == 'Failed Onboarding') {
                    acctFailedCount.put(acctId, acctFailedCount.get(acctId) == null ? 1 : acctFailedCount.get(acctId) + 1);
                } else if(SC_Status != 'Disengaged' && SC_Status != 'Failed Onboarding'){
                    Integer idx = scStatusOrderMap.get(SC_Status);
                    if (!acctToMaxIdx.containsKey(acctId) || idx > acctToMaxIdx.get(acctId)) {
                        acctToMaxIdx.put(acctId, idx);
                        acctToTopStatus.put(acctId, SC_Status);
                    }
                }
                
            }
        }
        
        List<Account> accountsToUpdate = new List<Account>();
        for (Id acctId : accountIdSet) {
            Integer total = acctTotalCount.get(acctId) == null ? 0 : acctTotalCount.get(acctId);
            Integer disCount = acctDisengagedCount.get(acctId) == null ? 0 : acctDisengagedCount.get(acctId);
            Integer failCount = acctFailedCount.get(acctId) == null ? 0 : acctFailedCount.get(acctId);
            String finalStatus;
            
            if (total > 0 && disCount == total) {
                //finalStatus = 'Disengaged';
                //Shree Hari :: 1 August 2025 : START
                 finalStatus = 'Engaged';
                //Shree Hari :: 1 August 2025 : END
            } else if (total > 0 && failCount == total) {
                finalStatus = 'Failed Onboarding';
            } else if (acctToTopStatus.containsKey(acctId)) {
                finalStatus = acctToTopStatus.get(acctId);
            }
            
            if (finalStatus != null) {
                accountsToUpdate.add(new Account(
                    Id = acctId,
                    SC_Status__c = finalStatus
                ));
            }
        }
        

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
        
    }
}