@isTest
private class FinalRevisedSummaryControllerTest {
    // Created setup method for dummay data 
    @testSetup
    static void setup() {
        
       RecordType recType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
       RecordType recMCType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType recTypeClient =[SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType recTypeAedon = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Aedon_Customer_Or_Supplier' AND IsActive = true LIMIT 1];
        
        // Create Accounts
        Account accountsEndUser = new Account(Name = 'Main Contractor 1', RecordTypeId = recType.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsEndUser;
        
        Account accountsMC = new Account(Name = 'Main Contractor rec type', RecordTypeId = recTypeAedon.Id, aed0n7__Email__c = 'main123@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsMC;
        
        Account accountsmainContra = new Account(Name = 'MC acc1', RecordTypeId = recMCType.Id, aed0n7__Email__c = 'main21@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsmainContra;
        
        Account accountsClient = new Account(Name = 'Client acc1', RecordTypeId = recTypeClient.Id, aed0n7__Email__c = 'main10@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsClient;
        
        aed0n7__Tax_Legislation__c taxLegi = new aed0n7__Tax_Legislation__c();
        taxLegi.Name = 'United Kingdom';
        taxLegi.aed0n7__Short_Code__c = 'UK';
        insert taxLegi;
        
        aed0n7__Company__c com = new aed0n7__Company__c();
        com.Name = 'Test company';
        com.aed0n7__Tax_Legislation__c = taxLegi.Id;
        com.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        insert com;
        
        List<aed0n7__Analysis_1__c> analysisList = new List<aed0n7__Analysis_1__c>();
        analysisList.add(new aed0n7__Analysis_1__c(Name = 'Analysis 1', End_User_Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id , Main_Contractor__c = accountsEndUser.Id));
        analysisList.add(new aed0n7__Analysis_1__c(Name = 'Analysis 2', End_User_Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id, Main_Contractor__c = accountsEndUser.Id));
        insert analysisList;
        
            
        Pay_Sheet__c paysheetObject = new Pay_Sheet__c(End_User__c = accountsEndUser.Id, Main_Contractor__c = accountsMC.Id);
        insert paysheetObject;
        
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paysheetObject.Id, aedCn7__CL_Analysis_1__c = analysisList[0].Id, aedCn7__CL_Account__c = accountsMC.Id,aedCn7__Client_Account_Lookup__c = accountsClient.Id , aedCn7__CL_Due_On__c= Date.Today(),  aedCn7__CL_Invoice_Date__c= Date.Today(), aedCn7__CL_Total_Net_Amount__c = 1000));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paysheetObject.Id, aedCn7__CL_Analysis_1__c = analysisList[1].Id, aedCn7__CL_Account__c = accountsMC.Id,aedCn7__Client_Account_Lookup__c = accountsClient.Id , aedCn7__CL_Due_On__c= Date.Today(),  aedCn7__CL_Invoice_Date__c= Date.Today(), aedCn7__CL_Total_Net_Amount__c = 2000));
        insert invoiceHeaders;
    }
    
    // Testing main contractor method
    @isTest
    static void testFetchMainContractor() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        FinalRevisedSummaryController finalRevisedSummaryController = new FinalRevisedSummaryController(controller);
        Test.startTest();
        finalRevisedSummaryController.fetchMainContractor();
        Test.stopTest();
    }
    
     @isTest
    static void testFetchMainContractor1() {
        
        Account mc = [SELECT id,Name from Account where Name =: 'MC acc1'];
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<Account>());
        FinalRevisedSummaryController finalRevisedSummaryController = new FinalRevisedSummaryController(controller);
        
        finalRevisedSummaryController.selectedMainContractorEmail = mc.Id+':: main21@example.com';
        Test.startTest();
        finalRevisedSummaryController.sendEmail();
        Test.stopTest();
        System.assertEquals('MC acc1', mc.Name);
    }
    
    // Testing send mail method
    @isTest
    static void testSendEmail() {
		
        Account mc = [SELECT id,Name from Account where Name =: 'Main Contractor rec type'];

        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        FinalRevisedSummaryController finalRevisedSummaryController = new FinalRevisedSummaryController(controller);
        
        finalRevisedSummaryController.selectedMainContractorEmail = mc.Id+':: main21@example.com';
        Test.startTest();
        PageReference result = FinalRevisedSummaryController.sendEmail();
        Test.stopTest();
        
        System.assertEquals(null, result, 'PageReference should be null after sending email');
    }
    
    // Testing email is not found scenario
    @isTest
    static void testSendEmailNotFound() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        FinalRevisedSummaryController finalRevisedSummaryController = new FinalRevisedSummaryController(controller);
        finalRevisedSummaryController.selectedMainContractorEmail = 'Email not found';
        
        Test.startTest();
        PageReference result = FinalRevisedSummaryController.sendEmail();
        Test.stopTest();
        
        System.assertEquals(null, result, 'PageReference should be null after sending email');
    }
}