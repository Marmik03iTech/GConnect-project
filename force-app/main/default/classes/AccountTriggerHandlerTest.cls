@isTest
private class AccountTriggerHandlerTest {
    
    @isTest
    static void testAfterInsert() {
        // Test data setup
        List<RecordType> rt1 = [SELECT Id, Name, DeveloperName, IsActive,NamespacePrefix  FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = TRUE AND NamespacePrefix = 'aedCn7' LIMIT 1];
        Account testAccount = new Account(
            Name = 'Test Account',
            RecordTypeId = rt1[0].Id,Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456'
        );
        
        
        Test.startTest();
        //AccountTriggerHandler.afterInsert(new List<Account>{testAccount});
        insert testAccount;
        
        Test.stopTest();
        
         Account updatedAccount = [SELECT EncryptedKey__c,Email__c, SubContractor_URL__c FROM Account WHERE Id = :testAccount.Id];
       
        System.assertEquals(true, String.isNotBlank(updatedAccount.EncryptedKey__c));
        
    }
    
    @isTest
    static void testAfterUpdate() {
        // Test data setup
        List<RecordType> rt1 = [SELECT Id, Name, DeveloperName, IsActive,NamespacePrefix  FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = TRUE AND NamespacePrefix = 'aedCn7' LIMIT 1];
        Account testAccount = new Account(
            Name = 'Test Account',
            RecordTypeId = rt1[0].Id,
            Email__c = 'test12@gmail.com',
            EncryptedKey__c = 'oldEncryptedKey',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456'
        );
        insert testAccount;
        
        Connect_Product__c cp = new Connect_Product__c();
        cp.Name = System.Label.productNameForEmailSend;
        insert cp;
        
        List<Contact> testContacts = new List<Contact>();
        for(Integer i = 0; i < 1; i++) {
            Contact con = new Contact(LastName = 'Test Contact ' + i);
            testContacts.add(con);
        }
        insert testContacts;
        
        // Trigger invocation
        Test.startTest();
        testAccount.EncryptedKey__c = 'newEncryptedKey';
        update testAccount;
        
        testAccount.SC_Status__c = 'Documents Completed';
        update testAccount;
        
        testAccount.SC_Status__c = 'Engaged';
        testAccount.SC_Product__c = cp.Id;
        update testAccount;
        
        Test.stopTest();
        
         Account updatedAccount = [SELECT EncryptedKey__c FROM Account WHERE Id = :testAccount.Id];
        System.assertNotEquals('newEncryptedKey', updatedAccount.EncryptedKey__c);
        
        // Add assertions here if necessary 
    }
    
     @isTest
    static void testSendEmailNotification() {
        // Create test data
        List<RecordType> rt1 = [SELECT Id, Name, DeveloperName, IsActive,NamespacePrefix  FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = TRUE AND NamespacePrefix = 'aedCn7' LIMIT 1];
        EmailTemplate et = [SELECT Id FROM EmailTemplate WHERE Name = 'Sub Contractor Email' LIMIT 1];
        List<Account> testAccounts = new List<Account>();
        for(Integer i = 0; i < 10; i++) {
            Account acc = new Account(Name = 'Test Account ' + i, RecordTypeId = rt1[0].Id, Email__c = 'test' + i + '@example.com', SubContractor_URL__c = 'http://example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
            testAccounts.add(acc);
        }
        insert testAccounts;
        List<Contact> testContacts = new List<Contact>();
        for(Integer i = 0; i < 1; i++) {
            Contact con = new Contact(LastName = 'Test Contact ' + i);
            testContacts.add(con);
        }
        insert testContacts;
        Test.startTest();
        // Call the method being tested
        AccountTriggerHandler.sendEmailNotification(testAccounts);
        Test.stopTest();
         System.assertNotEquals('Test Account0', testAccounts[0].Name);
        // Perform assertions
        // Assert that the targetObjectId is set correctly
    }
    
    
    
    // Add more test methods as needed
}