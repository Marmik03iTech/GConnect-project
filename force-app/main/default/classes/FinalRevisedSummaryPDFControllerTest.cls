@isTest
private class FinalRevisedSummaryPDFControllerTest {
    
    @TestSetup
    static void setup() {
        // Create RecordType for End User
        RecordType recType = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'End User' LIMIT 1];
        
        RecordType recTypeClient = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'Client' LIMIT 1];
        
        // Create Accounts
        Account accountsEndUser = new Account(Name = 'Main Contractor 1', RecordTypeId = recType.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsEndUser;
        
        Account accountsMC = new Account(Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456',Name = 'Main Contractor rec type', RecordTypeId = Schema.sObjectType.Account.getRecordTypeInfosByName().get('Aedon Customer Or Supplier').getRecordTypeId(), aed0n7__Email__c = 'main1@example.com');
        insert accountsMC;
        
        Account accountsClient = new Account(Name = 'Client acc1', RecordTypeId = recTypeClient.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsClient;
        
        // Create Tax Legislation
        aed0n7__Tax_Legislation__c taxLegi = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', aed0n7__Short_Code__c = 'UK');
        insert taxLegi;
        
        // Create Company
        aed0n7__Company__c com = new aed0n7__Company__c(Name = 'Test company', aed0n7__Tax_Legislation__c = taxLegi.Id, aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly');
        insert com;
        
        // Create Analysis records
        List<aed0n7__Analysis_1__c> analysisList = new List<aed0n7__Analysis_1__c>();
        analysisList.add(new aed0n7__Analysis_1__c(Name = 'Analysis 1', End_User_Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id, Main_Contractor__c = accountsMC.Id));
        analysisList.add(new aed0n7__Analysis_1__c(Name = 'Analysis 2', End_User_Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id, Main_Contractor__c = accountsMC.Id));
        insert analysisList;
        
        Pay_Sheet__c paysheetObject = new Pay_Sheet__c();
        paysheetObject.End_User__c = accountsEndUser.Id;
        paysheetObject.Pay_Date__c =  Date.Today();
        //paysheetObject.Total_VAT__c = 200;
        insert paysheetObject;
        
        // Create Client Sales Invoice Headers
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paysheetObject.Id,aedCn7__CL_Total_Net_Amount__c = 2000, aedCn7__CL_Analysis_1__c = analysisList[0].Id, aedCn7__CL_Account__c = accountsMC.Id, aedCn7__Client_Account_Lookup__c = accountsClient.Id, aedCn7__CL_Due_On__c = Date.today(), aedCn7__CL_Invoice_Date__c = Date.today()));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paysheetObject.Id, aedCn7__CL_Total_Net_Amount__c = 1000, aedCn7__CL_Analysis_1__c = analysisList[1].Id, aedCn7__CL_Account__c = accountsMC.Id, aedCn7__Client_Account_Lookup__c = accountsClient.Id, aedCn7__CL_Due_On__c = Date.today(), aedCn7__CL_Invoice_Date__c = Date.today()));
        insert invoiceHeaders;
    }
    
    
    @isTest
    static void testAggregateData() {
        // Instantiate controller
        ApexPages.StandardSetController setController = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        FinalRevisedSummaryPDFController controller = new FinalRevisedSummaryPDFController(setController);
        
        // Call aggregateData method
        Test.startTest();
        controller.aggregateData();
        Test.stopTest();
        
        // Verify results
        List<FinalRevisedSummaryPDFController.AggregatedResult> aggregatedResults = controller.aggregatedResults;
        
        // Verify aggregated totals
        Decimal expectedTotalNetAmount = 0;
        Decimal expectedTotalVat = 0;
        Decimal expectedTotalAmount = 0;
        
        System.assertNotEquals(0, aggregatedResults[0].totalNetAmount, 'Total net amount should not be zero');
        System.assertNotEquals(0, aggregatedResults[0].totalAmount, 'Total amount should not be zero');
    }
    
    @isTest
    static void testAggregatedResultConstructor() {
        String endUserName = 'Test End User';
        String payDate = '01/01/2024';
        String DspName = 'Test DSP';
        String week = 'Week 1';
        String weekDescription = 'Week 1 Description';
        
        FinalRevisedSummaryPDFController.AggregatedResult result = new FinalRevisedSummaryPDFController.AggregatedResult(endUserName, payDate, DspName, week, weekDescription);
        
        System.assertEquals(endUserName, result.endUserName, 'End User Name should match');
        System.assertEquals(payDate, result.payDate, 'Pay Date should match');
    }
    
    @isTest
    static void testAnalysisWrapperConstructor() {
        String analysisName = 'Test Analysis';
        Decimal totalNetAmount = 100;
        Decimal vat = 20;
        
        FinalRevisedSummaryPDFController.AnalysisWrapper wrapper = new FinalRevisedSummaryPDFController.AnalysisWrapper(analysisName, totalNetAmount, vat);
        
        System.assertEquals(analysisName, wrapper.analysisName, 'Analysis Name should match');
    }
}