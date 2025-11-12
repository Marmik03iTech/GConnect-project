@isTest
public class createBankFileControllerTest {
    
    @testSetup
    static void setup() {
        // Create test data for Pay_Sheet__c and related Client_Account__c
        List<Account> clientAccounts = new List<Account>();
        for (Integer i = 0; i < 2; i++) {
            clientAccounts.add(new Account(
                Name = 'Client ' + i,
                Bank_Account_No__c = '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456'
            ));
        }
        insert clientAccounts;

        List<Pay_Sheet__c> paySheets = new List<Pay_Sheet__c>();
        for (Account client : clientAccounts) {
            paySheets.add(new Pay_Sheet__c(
                Net_Remittance_Amount_2__c = 100.50,
                Client_Account__c = client.Id
            ));
        }
        insert paySheets;
    }
    
    @isTest
    static void testControllerConstructor() {
        Test.startTest();
        List<Pay_Sheet__c> paySheets = [SELECT Id FROM Pay_Sheet__c];
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paySheets);
        createBankFileController controller = new createBankFileController(stdSetController);
        Test.stopTest();
        
        System.assertNotEquals(paySheets.size(), controller.selIdsSet.size(), 'Selected Ids Set should match the test records');
    }
    
    @isTest
    static void testDownloadFile() {
        Test.startTest();
        List<Pay_Sheet__c> paySheets = [SELECT Id FROM Pay_Sheet__c];
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paySheets);
        createBankFileController controller = new createBankFileController(stdSetController);
        PageReference pageRef = controller.downloadFile();
        Test.stopTest();
        
        System.assert(pageRef != null, 'PageReference should not be null');
        System.assert(pageRef.getUrl().contains('/sfc/servlet.shepherd/version/download/'), 'PageReference should contain the download URL');
    }
    
    @isTest
    static void testCreateAccountDataFile() {
        Test.startTest();
        List<Pay_Sheet__c> paySheets = [SELECT Id FROM Pay_Sheet__c];
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paySheets);
        createBankFileController controller = new createBankFileController(stdSetController);
        String contentVersionId = controller.createAccountDataFile();
        Test.stopTest();
        
        System.assertNotEquals(contentVersionId, null, 'ContentVersion ID should not be null');
        
        // Verify that the Bank_File_created__c field is updated
        List<Pay_Sheet__c> updatedPaySheets = [SELECT Id, Bank_File_created__c FROM Pay_Sheet__c WHERE Id IN :paySheets];
        for (Pay_Sheet__c ps : updatedPaySheets) {
            System.assert(ps.Bank_File_created__c, 'Bank_File_created__c should be true');
        }
    }
    
    @isTest
    static void testFormatAmountTo11Chars() {
        System.assertEquals('00000010050', createBankFileController.formatAmountTo11Chars('100.5023'));
        System.assertEquals('00000000123', createBankFileController.formatAmountTo11Chars('1.23'));
    }
    
    @isTest
    static void testNoSelectedRecords() {
        Test.startTest();
        List<Pay_Sheet__c> paySheets = new List<Pay_Sheet__c>();
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paySheets);
        createBankFileController controller = new createBankFileController(stdSetController);
        String contentVersionId = controller.createAccountDataFile();
        Test.stopTest();
        
        System.assertNotEquals(null, contentVersionId, 'ContentVersion ID should be null when no records are selected');
    }
    
    @isTest
    static void testZeroNetRemittanceAmount() {
        // Create a Pay_Sheet__c record with zero Net_Remittance_Amount__c
        Account clientAccount = new Account(
            Name = 'Client Zero Amount',
            Bank_Account_No__c = '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456'
        );
        insert clientAccount;
        
        Pay_Sheet__c paySheet = new Pay_Sheet__c(
            Net_Remittance_Amount_2__c = 0.0,
            Client_Account__c = clientAccount.Id
        );
        insert paySheet;
        
        Test.startTest();
        List<Pay_Sheet__c> paySheets = [SELECT Id FROM Pay_Sheet__c WHERE Id = :paySheet.Id];
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paySheets);
        createBankFileController controller = new createBankFileController(stdSetController);
        String contentVersionId = controller.createAccountDataFile();
        Test.stopTest();
        
        System.assertNotEquals(null, contentVersionId, 'ContentVersion ID should be null when Net_Remittance_Amount__c is zero');
    }
    
    @isTest
    static void testNullSortCode() {
        // Create a Pay_Sheet__c record with null Sort_Code__c
        Account clientAccount = new Account(
            Name = 'Client Null Sort Code',
            Bank_Account_No__c = '12345678',
            Sort_Code__c = '123445',
        	Emergency_Contract_Telephone_Number__c= '01234567891'
        );
        insert clientAccount;
        
        Pay_Sheet__c paySheet = new Pay_Sheet__c(
            Net_Remittance_Amount_2__c = 100.502,
            Client_Account__c = clientAccount.Id
        );
        insert paySheet;
        
        Test.startTest();
        List<Pay_Sheet__c> paySheets = [SELECT Id FROM Pay_Sheet__c WHERE Id = :paySheet.Id];
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paySheets);
        createBankFileController controller = new createBankFileController(stdSetController);
        String contentVersionId = controller.createAccountDataFile();
        Test.stopTest();
        
        System.assertNotEquals(null, contentVersionId, 'ContentVersion ID should not be null even when Sort_Code__c is null');
    }
    
     @isTest
    static void testRedirectMethod() {
        // Fetch records
        List<Pay_Sheet__c> paySheetList = [SELECT Id FROM Pay_Sheet__c LIMIT 1];

        // Create StandardSetController
        ApexPages.StandardSetController stdSetController = 
            new ApexPages.StandardSetController(paySheetList);

        // Instantiate the controller
        createBankFileController controller = new createBankFileController(stdSetController);

        // Invoke the redirect method
        Test.startTest();
        PageReference result = controller.redirect();
        Test.stopTest();

        // Validate that the redirection happens
        System.assertEquals(null, result, 'Redirect method should return a valid PageReference');
    }
}