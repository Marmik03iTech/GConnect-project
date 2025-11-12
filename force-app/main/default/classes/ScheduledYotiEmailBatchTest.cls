@isTest
private class ScheduledYotiEmailBatchTest {
    
    @testSetup
    static void setupTestData() {
        // Create test Account records
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 2; i++) {
            accounts.add(new Account(
                Name = 'Test Account ' + i,
                First_Name__c = 'TestFirstName' + i,
                Email__c = 'test' + i + '@example.com',
                Yoti_Session_URL__c = 'https://test-session-url.com/' + i,
                Yoti_Email_Sent__c = 'Pending',Bank_Account_No__c= '12345678',
                Emergency_Contract_Telephone_Number__c= '01234567891',
                Sort_Code__c = '123456'
            ));
        }
        insert accounts; 

        EmailTemplate emailTemplate = [SELECT Id, Subject, HtmlValue, Body FROM EmailTemplate WHERE Name = 'AML and KYC Check Reminders Orginal Email' LIMIT 1];
        
        // Create a test Session Configuration record
        YotiIDV__Session_Configuration__c sessionConfig = new YotiIDV__Session_Configuration__c(
            Name = 'KYC AML Check',
            YotiIDV__Email_Body__c = 'Hello {!Account.First_Name__c}, your session URL is {!yoti_Session_Url}.',
            YotiIDV__Email_Subject__c = 'Test Email Subject',
            YotiIDV__Email_Template_Id__c = emailTemplate.Id // Use a valid email template ID
        );
        insert sessionConfig;

        // Create a test Contact record (used as TargetObjectId in email)
        insert new Contact(LastName = 'Test Contact');

    }
    
    @isTest
    static void testBatchExecution() {
        Test.startTest();
        // Execute the batch class
        ScheduledYotiEmailBatch batchJob = new ScheduledYotiEmailBatch();
        Database.executeBatch(batchJob);
        Test.stopTest();

        // Verify that accounts are updated
        List<Account> updatedAccounts = [SELECT Id, Yoti_Email_Sent__c FROM Account WHERE Yoti_Email_Sent__c = 'Email Sent'];
        System.assert(updatedAccounts.size() > 0, 'Emails should have been sent, and accounts should be updated.');
    }

    
}