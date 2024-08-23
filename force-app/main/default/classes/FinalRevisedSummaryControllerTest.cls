@isTest
private class FinalRevisedSummaryControllerTest {
    // Created setup method for dummay data 
    @testSetup
    static void setup() {
        
       RecordType recType = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'End User' LIMIT 1];
        
        RecordType recTypeClient = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'Client' LIMIT 1];
        
        // Create Accounts
        Account accountsEndUser = new Account(Name = 'Main Contractor 1', RecordTypeId = recType.Id, aed0n7__Email__c = 'main1@example.com');
        insert accountsEndUser;
        
        Account accountsMC = new Account(Name = 'Main Contractor rec type', RecordTypeId = Schema.sObjectType.Account.getRecordTypeInfosByName().get('Aedon Customer Or Supplier').getRecordTypeId(), aed0n7__Email__c = 'main1@example.com');
        insert accountsMC;
        
        Account accountsClient = new Account(Name = 'Client acc1', RecordTypeId = recTypeClient.Id, aed0n7__Email__c = 'main1@example.com');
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
    
    // Testing send mail method
    @isTest
    static void testSendEmail() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        FinalRevisedSummaryController finalRevisedSummaryController = new FinalRevisedSummaryController(controller);
        
        finalRevisedSummaryController.selectedMainContractorEmail = 'main1@example.com';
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