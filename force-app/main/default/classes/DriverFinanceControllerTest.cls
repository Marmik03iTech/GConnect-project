@isTest
public class DriverFinanceControllerTest {
	@isTest
    static void testAccountFiancialInformationData() {
        
        // Create a mock Account record
        Account testAccount = new Account(
            Name = 'Test Account',
            Bank_Account_Name__c = 'Test Bank Account',
            Sort_Code__c = '123456',
            Bank_Account_No__c = '98765432',
            VAT_Status__c = 'Active',
            UTR_Registration_Status__c = 'Registered',
            VAT_Number__c = 'VAT12345',
            URT_Number_Entry__c = 'URT67890',
            Effective_Date_of_VAT_Registration__c = Date.today(),
        	Emergency_Contract_Telephone_Number__c= '01234567891'
        );
        insert testAccount;
        
        Test.startTest();
        List<Account> result = DriverFinanceController.accountFiancialInformationData(testAccount.Id);
        Test.stopTest();
        
        System.assertEquals(1, result.size(), 'Expected one account to be returned');
        System.assertEquals(testAccount.Bank_Account_Name__c, result[0].Bank_Account_Name__c, 'Bank Account Name should match');
        System.assertEquals(testAccount.Sort_Code__c, result[0].Sort_Code__c, 'Sort Code should match');
        System.assertEquals(testAccount.Bank_Account_No__c, result[0].Bank_Account_No__c, 'Bank Account No should match');
        System.assertEquals(testAccount.VAT_Status__c, result[0].VAT_Status__c, 'VAT Status should match');
        System.assertEquals(testAccount.UTR_Registration_Status__c, result[0].UTR_Registration_Status__c, 'UTR Registration Status should match');
        System.assertEquals(testAccount.VAT_Number__c, result[0].VAT_Number__c, 'VAT Number should match');
        System.assertEquals(testAccount.URT_Number_Entry__c, result[0].URT_Number_Entry__c, 'URT Number Entry should match');
        System.assertEquals(testAccount.Effective_Date_of_VAT_Registration__c, result[0].Effective_Date_of_VAT_Registration__c, 'Effective Date of VAT Registration should match');
        
    }
}