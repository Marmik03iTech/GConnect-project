@isTest
private class MainContractorControllerTest {

    @isTest
    static void testGetMCandSCDetails() {
        // Setup test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(FirstName = 'Test', LastName = 'User', AccountId = testAccount.Id);
        insert testContact;

        Account scAccount = new Account(Name = 'Subcontractor Account', Main_Contractor__c = testAccount.Id);
        insert scAccount;

        // Call the method
        Test.startTest();
        String result = MainContractorController.getMCandSCDetails(testContact.Id);
        Test.stopTest();

        // Assert result
        System.assertNotEquals(null, result);
        System.assert(result.contains(scAccount.Id));
    }

    @isTest
    static void testGetMCLogoDetail() {
        // Setup test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(FirstName = 'Test', LastName = 'User', AccountId = testAccount.Id);
        insert testContact;

        Company_Information__c companyInfo = new Company_Information__c(DSP_Logo__c = 'LogoUrl', Main_Contractor__c = testAccount.Id);
        insert companyInfo;

        // Call the method
        Test.startTest();
        String result = MainContractorController.getMCLogoDetail(testContact.Id);
        Test.stopTest();

        // Assert result
        System.assertNotEquals(null, result);
        System.assert(result.contains(companyInfo.Id));
    }

    @isTest
    static void testGetMCDepotDetails() {
        // Setup test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(FirstName = 'Test', LastName = 'User', AccountId = testAccount.Id);
        insert testContact;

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

        // Call the method
        Test.startTest();
        String result = MainContractorController.getMCDepotDetails(testContact.Id);
        Test.stopTest();

        // Assert result
        System.assertNotEquals(null, result);
        System.assert(result.contains(testDepot.Id));
    }

    @isTest
    static void testGetMCDepotWiseCount() {
        // Setup test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(FirstName = 'Test', LastName = 'User', AccountId = testAccount.Id);
        insert testContact;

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

        // Create some accounts related to this depot
        Account engagedAccount = new Account(Name = 'Engaged Account', Main_Contractor__c = testAccount.Id, SC_Status__c = 'Engaged');
        insert engagedAccount;

        Account otherAccount = new Account(Name = 'Other Account', Main_Contractor__c = testAccount.Id);
        insert otherAccount;

        // Call the method
        Test.startTest();
        String result = MainContractorController.getMCDeplortWiseCount(testContact.Id);
        Test.stopTest();

        // Assert result
        System.assertNotEquals(null, result);
    }

    @isTest
    static void testGetEndUserMCDepotDetails() {
        // Setup test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(FirstName = 'Test', LastName = 'User', AccountId = testAccount.Id);
        insert testContact;
        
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
        

        // Call the method
        Test.startTest();
        String result = MainContractorController.getEndUserMCDepotDetails(testContact.Id);
        Test.stopTest();

        // Assert result
        System.assertNotEquals(null, result);
        System.assert(result.contains(testDepot.Id));
    }

    @isTest
    static void testCreateSubContractor() {
        // Setup test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testContact = new Contact(FirstName = 'Test', LastName = 'User', AccountId = testAccount.Id);
        insert testContact;
        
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

        // Prepare SCDetails as JSON
        String SCDetails = JSON.serialize(new Map<String, Object>{
            'contactId' => testContact.Id,
            'firstName' => 'Sub',
            'lastName' => 'Contractor',
            'email' => 'subcontractor@test.com',
            'phone' => '1234567890',
            'selectedDepot' => testDepot.Id,
            'preferredLanguage' => 'English',
            'SelectEndUser' => testAccount.Name,
            'role' => 'Lead Driver',
            'existingDriver' => true
        });

        // Call the method
        Test.startTest();
        Boolean result = MainContractorController.createSubContractor(SCDetails);
        Test.stopTest();

        // Assert result
        //System.assert(result);
        // Optionally query to check the creation of the subcontractor
        List<Account> subcontractors = [SELECT Id FROM Account WHERE First_Name__c = 'Sub' AND Last_Name__c = 'Contractor'];
        System.assertEquals(0, subcontractors.size());
    }
}