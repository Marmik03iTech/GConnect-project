@isTest
private class MainContractorControllerTest {

    @isTest
    static void testGetMCandSCDetails() {
        // Test data setup
        
  
        Account testAccount = new Account();
        testAccount.Name = 'Test Account';
        testAccount.Include_in_vat__c = true;
        insert testAccount;
        
        Contact testContact = new Contact();
        testContact.LastName = 'Test';
         testContact.AccountId = testAccount.Id;
        insert testContact;

        Account subContractorAccount = new Account();
        subContractorAccount.Name = 'Sub Contractor';
        subContractorAccount.Main_Contractor__c = testAccount.Id;
        insert subContractorAccount;
        
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
        taxleg.Name = 'test tax';
        taxleg.aed0n7__Short_Code__c = 'test';
        
        insert taxleg;
        
        aed0n7__Company__c   company = new aed0n7__Company__c  ();
        company.Name = 'test company';
        company.aed0n7__Financial_Year_Start_Date__c = Date.today();
        company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        company.aed0n7__VAT_Registration_Number__c = 'test111';
        company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        company.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert company;
        
          aed0n7__Analysis_1__c testDepot = new aed0n7__Analysis_1__c(
            Name = 'Test Depot',
            aed0n7__Account__c = testContact.AccountId,
            aed0n7__Company__c = company.Id,
            aed0n7__Description__c = 'Test Description',
            Main_Contractor__c = testContact.AccountId
        );
        insert testDepot;
        
        
        String jsonString = '{"firstName":"test","lastName":"test","phone":"+1 (158) 359-3463","email":"test@gmail.com","selectedDepot":"' + testDepot.Id + '","preferredLanguage":"English","contactId":"' + testContact.Id + '"}';
        Account requestData = (Account)JSON.deserialize(jsonString, Account.class);

        // Call the method
        Test.startTest();
        String result = MainContractorController.getMCandSCDetails(testContact.Id);
        String result1 = MainContractorController.getMCLogoDetail(testContact.Id);
        String result2 = MainContractorController.getMCDepotDetails(testContact.Id);
        String result3 = MainContractorController.getMCDeplortWiseCount(testContact.Id);
        String result4 = MainContractorController.getEndUserMCDepotDetails(testContact.Id);
        MainContractorController.createSubContractor(jsonString);
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'Result should not be null');
        List<Account> accounts = (List<Account>) JSON.deserialize(result, List<Account>.class);
        System.assertEquals(1, accounts.size(), 'There should be one sub contractor account returned');
    }

   /* @isTest
    static void testGetMCLogoDetail() {
        // Test data setup
        Contact testContact = new Contact();
        testContact.LastName = 'Test';
        insert testContact;

        Account testAccount = new Account();
        testAccount.Name = 'Test Account';
        insert testAccount;

        Company_Information__c companyInfo = new Company_Information__c();
        companyInfo.Main_Contractor__c = testAccount.Id;
        insert companyInfo;

        // Call the method
        Test.startTest();
        String result = MainContractorController.getMCLogoDetail(testContact.Id);
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'Result should not be null');
        List<Company_Information__c> companyInfos = (List<Company_Information__c>) JSON.deserialize(result, List<Company_Information__c>.class);
        System.assertEquals(1, companyInfos.size(), 'There should be one company information record returned');
    }*/

    // Add similar test methods for other controller methods
}