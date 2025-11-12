@isTest
public class AccountRecordShareBatchTest {
    @isTest
    static void shouldShareAccountWithContractorForCommunityUser() {
        // Get record types
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        
        // Create Main Contractor
        Account mcAccount = new Account(
            Name = 'Main Contractor Test',
            RecordTypeId = mcRecordType.Id,
            isBackground_Check__c = true,
            isToxicology_Validate__c = false
        );
        insert mcAccount;
        
        // Step 2: Create a Contact
        Contact contact = new Contact(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@example.com',
            AccountId = mcAccount.Id
        );
        insert contact;
        
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        
        Account acc = new Account(Name = 'Test Account',  RecordTypeId = clientRecordType.Id);
        insert acc;
        
        Application__c app1 = new Application__c(
            Email__c = 'test1@example.com',
            SC_Status__c = 'Engaged',
            Gconnect_Account__c = acc.Id,
            Main_Contractor__c = mcAccount.Id
        );
        
        Application__c app2 = new Application__c(
            Email__c = 'test2@example.com',
            Gconnect_Account__c = acc.Id,
            SC_Status__c = 'Documents Completed',
            Main_Contractor__c = mcAccount.Id
        );
        
        insert new List<Application__c>{ app1, app2 };
            
        // Step 3: Create a Community User
        Profile communityProfile = [SELECT Id FROM Profile WHERE Name LIKE '%Community%' LIMIT 1];
        User communityUser = new User(
            Username = 'testcommunityuser@example.com',
            Alias = 'tuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/New_York',
            ProfileId = communityProfile.Id,
            ContactId = contact.Id
        );
        insert communityUser;
        
        Test.startTest();
        Map<Id, List<Id>> mainContractorWiseUsers = new Map<Id, List<Id>>();
        mainContractorWiseUsers.put(mcAccount.Id, new List<Id> {communityUser.Id});
        AccountRecordShareBatch batchProcess = new AccountRecordShareBatch();
        batchProcess.mainContractorWiseUsers = mainContractorWiseUsers;
        database.executebatch(batchProcess,200);
         Test.stopTest();
    }
    
    
    @isTest
    static void shouldShareAccountWithContractorForCommunityUserBatch() {
        // Get record types
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        
        // Create Main Contractor
        Account mcAccount = new Account(
            Name = 'Main Contractor Test',
            RecordTypeId = mcRecordType.Id,
            isBackground_Check__c = true,
            isToxicology_Validate__c = false
        );
        insert mcAccount;
        
        // Step 2: Create a Contact
        Contact contact = new Contact(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@example.com',
            AccountId = mcAccount.Id
        );
        insert contact;
        
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        
        Account acc = new Account(Name = 'Test Account',  RecordTypeId = clientRecordType.Id);
        insert acc;
        
        Application__c app1 = new Application__c(
            Email__c = 'test1@example.com',
            SC_Status__c = 'Engaged',
            Gconnect_Account__c = acc.Id,
            Main_Contractor__c = mcAccount.Id
        );
        
        Application__c app2 = new Application__c(
            Email__c = 'test2@example.com',
            Gconnect_Account__c = acc.Id,
            SC_Status__c = 'Documents Completed',
            Main_Contractor__c = mcAccount.Id
        );
        
        insert new List<Application__c>{ app1, app2 };
            
            // Step 3: Create a Community User
            Profile communityProfile = [SELECT Id FROM Profile WHERE Name LIKE '%Community%' LIMIT 1];
        User communityUser = new User(
            Username = 'testcommunityuser@example.com',
            Alias = 'tuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/New_York',
            ProfileId = communityProfile.Id,
            ContactId = contact.Id
        );
        insert communityUser;
        
        Test.startTest();
        // Schedule the job
        String cronExp = '0 0 0 15 5 ? 2055'; // Set a future date/time
        String jobId = System.schedule('Test Account Share Job', cronExp, new AccountRecordShareBatch());
        Test.stopTest();
    }
}