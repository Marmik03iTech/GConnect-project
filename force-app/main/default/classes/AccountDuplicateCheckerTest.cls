@isTest
public class AccountDuplicateCheckerTest {
    
    @testSetup
    public static void setupData() {
        
        Account acc1 = new Account(
            Name = 'John Doe',
            Email__c = 'john@example.com',
            Driving_Licence_Number__c = 'DL123456',
            National_Insurance_Number__c = 'NI654321'
        );
        insert acc1;
        
        // Create an account with partial match
        Account acc2 = new Account(
            Name = 'Jane Smith',
            Email__c = 'john@example.com',
            Driving_Licence_Number__c = 'DL000000',
            National_Insurance_Number__c = 'NI000000'
        );
        insert acc2;

        // Create Application__c record
        Application__c app = new Application__c(
            Email__c = 'john@example.com',
            Driving_Licence_Number__c = 'DL123456',
            National_Insurance_Number__c = 'NI654321'
        );
        insert app;
    }
    
    @isTest
    public static void testSearchExistingAccounts_FullMatch() {
        // Get inserted Application
        Application__c app = [SELECT Id, Email__c, Driving_Licence_Number__c, National_Insurance_Number__c FROM Application__c LIMIT 1];

        // Create request map
        Map<String, String> requestMap = new Map<String, String>{
            'Email__c' => app.Email__c,
            'Driving_Licence_Number__c' => app.Driving_Licence_Number__c,
            'National_Insurance_Number__c' => app.National_Insurance_Number__c
        };
        String requestData = JSON.serialize(requestMap);

        Test.startTest();
        AccountDuplicateChecker.ResponseWrapper response = AccountDuplicateChecker.searchExistingAccounts(requestData, app.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, response);
        System.assertEquals(true, response.duplicateFound);
        System.assertNotEquals(null, response.matchAccountId);
        System.assert(response.matchedAccounts.containsKey(response.matchAccountId));
    }

    @isTest
    public static void testSearchExistingAccounts_PartialMatchOnly() {
        // Use partial match values (only email matches)
        Account acc = [SELECT Email__c FROM Account WHERE Driving_Licence_Number__c = 'DL000000' LIMIT 1];
        Application__c app = new Application__c(
            Email__c = acc.Email__c,
            Driving_Licence_Number__c = 'Mismatch',
            National_Insurance_Number__c = 'Mismatch'
        );
        insert app;
        
        Map<String, String> requestMap = new Map<String, String>{
            'Email__c' => app.Email__c,
            'Driving_Licence_Number__c' => app.Driving_Licence_Number__c,
            'National_Insurance_Number__c' => app.National_Insurance_Number__c
        };
        String requestData = JSON.serialize(requestMap);

        Test.startTest();
        AccountDuplicateChecker.ResponseWrapper response = AccountDuplicateChecker.searchExistingAccounts(requestData, app.Id);
        Test.stopTest();

        System.assertEquals(true, response.duplicateFound);
        System.assertEquals(null, response.matchAccountId);
    }

    @isTest
    public static void testSearchExistingAccounts_NoMatch() {
        Application__c app = new Application__c(
            Email__c = 'nomatch@example.com',
            Driving_Licence_Number__c = 'DLXXX',
            National_Insurance_Number__c = 'NIXXX'
        );
        insert app;

        Map<String, String> requestMap = new Map<String, String>{
            'Email__c' => app.Email__c,
            'Driving_Licence_Number__c' => app.Driving_Licence_Number__c,
            'National_Insurance_Number__c' => app.National_Insurance_Number__c
        };
        String requestData = JSON.serialize(requestMap);

        Test.startTest();
        AccountDuplicateChecker.ResponseWrapper response = AccountDuplicateChecker.searchExistingAccounts(requestData, app.Id);
        Test.stopTest();

        System.assertEquals(false, response.duplicateFound);
        System.assertEquals(null, response.matchAccountId);
        System.assertEquals(null, response.matchedAccounts);
    }

    @isTest
    public static void testGetApplicationDetails() {
        Application__c app = [SELECT Id FROM Application__c LIMIT 1];

        Test.startTest();
        AccountDuplicateChecker.ResponseWrapper result = AccountDuplicateChecker.getApplicationDetails(app.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(true, result.duplicateFound);
        System.assertNotEquals(null, result.matchAccountId);
    }
}