@isTest
public class EndUserVATSummaryControllerTest {
    @testSetup 
    static void setup() {
        // Create test data for Accounts
        //RecordType recType = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'End User' LIMIT 1];
        
        RecordType recType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
       RecordType recMCType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType recTypeClient =[SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType recTypeAedon = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Aedon_Customer_Or_Supplier' AND IsActive = true LIMIT 1];
        
        Id rec = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Main Contractor').getRecordTypeId();
        
        // Create Accounts
        Account accountsEndUser = new Account(Name = 'Main Contractor 1', RecordTypeId = recType.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsEndUser;
        
        Account accountsMC = new Account(Name = 'Main Contractor rec type', RecordTypeId = recTypeAedon.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsMC;
        
        Account accountsClient = new Account(Name = 'Client acc1', RecordTypeId = recTypeClient.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsClient;
        
        Account accountmain = new Account(Name = 'Main Contractor ', RecordTypeId = recMCType.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountmain;
        
        aed0n7__Tax_Legislation__c taxLegi = new aed0n7__Tax_Legislation__c();
        taxLegi.Name = 'United Kingdom';
        taxLegi.aed0n7__Short_Code__c = 'UK';
        insert taxLegi;
        
        aed0n7__Company__c com = new aed0n7__Company__c();
        com.Name = 'Test company';
        com.aed0n7__Tax_Legislation__c = taxLegi.Id;
        com.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        insert com;
        
        
        // Create test data for aed0n7__Analysis_1__c
        List<aed0n7__Analysis_1__c> analysisList = new List<aed0n7__Analysis_1__c>();
        analysisList.add(new aed0n7__Analysis_1__c(Name = 'Analysis 1', End_User_Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id , Main_Contractor__c = accountsEndUser.Id));
        analysisList.add(new aed0n7__Analysis_1__c(Name = 'Analysis 2', End_User_Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id, Main_Contractor__c = accountsEndUser.Id));
        insert analysisList;
        
        // Create test data for aed0n7__Analysis_2__c
        List<aed0n7__Analysis_2__c> analysisList2 = new List<aed0n7__Analysis_2__c>();
        analysisList2.add(new aed0n7__Analysis_2__c(Name = 'Analysis 1', aed0n7__Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id ,Pay_Date__c = date.today()));
        analysisList2.add(new aed0n7__Analysis_2__c(Name = 'Analysis 2', aed0n7__Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id, Pay_Date__c = date.today()));
        insert analysisList2;
        
        // Create test data for aedCn7__Client_Sales_Invoice_Header__c
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(aedCn7__CL_Analysis_1__c = analysisList[0].Id, aedCn7__CL_Account__c = accountsMC.Id,aedCn7__Client_Account_Lookup__c = accountsClient.Id , aedCn7__CL_Due_On__c= Date.Today(),  aedCn7__CL_Invoice_Date__c= Date.Today()));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(aedCn7__CL_Analysis_1__c = analysisList[1].Id, aedCn7__CL_Account__c = accountsMC.Id,aedCn7__Client_Account_Lookup__c = accountsClient.Id , aedCn7__CL_Due_On__c= Date.Today(),  aedCn7__CL_Invoice_Date__c= Date.Today()));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(aedCn7__CL_Analysis_2__c = analysisList2[0].Id, aedCn7__CL_Account__c = accountsMC.Id,aedCn7__Client_Account_Lookup__c = accountsClient.Id , aedCn7__CL_Due_On__c= Date.Today(),  aedCn7__CL_Invoice_Date__c= Date.Today()));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(aedCn7__CL_Analysis_2__c = analysisList2[1].Id, aedCn7__CL_Account__c = accountsMC.Id,aedCn7__Client_Account_Lookup__c = accountsClient.Id , aedCn7__CL_Due_On__c= Date.Today(),  aedCn7__CL_Invoice_Date__c= Date.Today()));
        insert invoiceHeaders;
    }
    
    @isTest
    static void testConstructor() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserVATSummaryController endUserSummaryController = new EndUserVATSummaryController(controller);
        
        System.assertNotEquals(null, endUserSummaryController.mainContractorAccounts, 'Main Contractor Accounts should not be null');
        System.assertNotEquals(null, endUserSummaryController.endUserAccounts, 'End User Accounts should not be null');
        System.assertNotEquals(null, endUserSummaryController.relatedDataNames, 'Related Data Names should not be null');
        System.assertNotEquals(null, endUserSummaryController.CSIList, 'CSIList should not be null');
    }
    
    @isTest
    static void testFetchMainContractor() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserVATSummaryController endUserSummaryController = new EndUserVATSummaryController(controller);
        Test.startTest();
        endUserSummaryController.fetchMainContractor();
        Test.stopTest();
    }
    
    @isTest
    static void testFetchEndUserAccounts() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserVATSummaryController endUserSummaryController = new EndUserVATSummaryController(controller);
        Test.startTest();
        endUserSummaryController.fetchEndUserAccounts();
        Test.stopTest();
    }
    
    @isTest
    static void testFetchRelatedData() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserVATSummaryController endUserSummaryController = new EndUserVATSummaryController(controller);
        
        
        
        endUserSummaryController.selectedMainContractorEmail = 'none';
        endUserSummaryController.selectedAccountId = 'all';
        
        
        Test.startTest();
        endUserSummaryController.fetchRelatedData();
        Test.stopTest();
        
        System.assertNotEquals(null, endUserSummaryController.CSIList, 'CSIList should not be null');
        
    }
    
    @isTest
    static void testFetchRelatedDataWithEmailNotfound() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserVATSummaryController endUserSummaryController = new EndUserVATSummaryController(controller);
        
        endUserSummaryController.selectedMainContractorEmail = 'Email not found';
        endUserSummaryController.selectedAccountId = null;
        
        Test.startTest();
        endUserSummaryController.fetchRelatedData();
        Test.stopTest();
        
    }
    
    @isTest
    static void testSendEmail() {
        Account mc = [SELECT id,Name from Account where Name =: 'Main Contractor rec type'];
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserVATSummaryController endUserSummaryController = new EndUserVATSummaryController(controller);
        
        endUserSummaryController.selectedMainContractorEmail = mc.Id+':: main1@example.com';
        endUserSummaryController.selectedAccountId = 'all';
        endUserSummaryController.selectedMainContractorId = mc.Id;
        
        
        Test.startTest();
        PageReference result = endUserSummaryController.sendEmail();
        Test.stopTest();
        
        System.assertEquals(null, result, 'PageReference should be null after sending email');
        
    }
    
    @isTest
    static void testSendEmail1() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserVATSummaryController endUserSummaryController= new EndUserVATSummaryController(controller);
        
        endUserSummaryController.selectedMainContractorEmail = '';
        endUserSummaryController.selectedAccountId = '';
        
        
        Test.startTest();
        endUserSummaryController.fetchRelatedData();
        Test.stopTest();
        
        System.assertEquals('', endUserSummaryController.selectedAccountId);
        
    }
    
    @isTest
    static void testSendEmail2() { 
        Account endUser = [SELECT id,Name from Account where Name =: 'Main Contractor 1'];
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserVATSummaryController endUserSummaryController= new EndUserVATSummaryController(controller);
        
        endUserSummaryController.selectedMainContractorEmail = '';
        endUserSummaryController.selectedAccountId = endUser.Id;
        
        
        Test.startTest();
        endUserSummaryController.fetchRelatedData();
        
        Test.stopTest();
        
        System.assertEquals(endUser.Id, endUserSummaryController.selectedAccountId);
        
    }
}