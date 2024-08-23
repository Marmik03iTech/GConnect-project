@isTest
private class EndUserSummaryPDFControllerTest {

    @testSetup
    static void setup() {
         // Create test data: Example Account and related Analysis records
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
        
        // Create test data for aed0n7__Analysis_1__c
        List<aed0n7__Analysis_1__c> analysisList = new List<aed0n7__Analysis_1__c>();
        analysisList.add(new aed0n7__Analysis_1__c(Name = 'Analysis 1', End_User_Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id , Main_Contractor__c = accountsEndUser.Id));
        analysisList.add(new aed0n7__Analysis_1__c(Name = 'Analysis 2', End_User_Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id, Main_Contractor__c = accountsEndUser.Id));
        insert analysisList;
        
        
        // Create test data for aedCn7__Client_Sales_Invoice_Header__c
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(aedCn7__CL_Analysis_1__c = analysisList[0].Id, aedCn7__CL_Account__c = accountsMC.Id,aedCn7__Client_Account_Lookup__c = accountsClient.Id , aedCn7__CL_Due_On__c= Date.Today(),  aedCn7__CL_Invoice_Date__c= Date.Today()));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(aedCn7__CL_Analysis_1__c = analysisList[1].Id, aedCn7__CL_Account__c = accountsMC.Id,aedCn7__Client_Account_Lookup__c = accountsClient.Id , aedCn7__CL_Due_On__c= Date.Today(),  aedCn7__CL_Invoice_Date__c= Date.Today()));
        insert invoiceHeaders;
    }

    // Test method for when accountId is provided
    @isTest
    static void testControllerWithAccountId() {
       
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserSummaryController endUserSummaryController = new EndUserSummaryController(controller);
        endUserSummaryController.selectedAccountId = 'all';

        // Set up page parameters
        PageReference pageRef = Page.EndUserSummaryPDFViewer;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('accountId', endUserSummaryController.selectedAccountId);
        
        // Start test context
        Test.startTest();
        EndUserSummaryPDFController controller1 = new EndUserSummaryPDFController();
        Test.stopTest();
    }
    
    @isTest
    static void testControllerWithNullAccountId() {
       
        ApexPages.StandardSetController controller2 = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserSummaryController endUserSummaryController = new EndUserSummaryController(controller2);
        List<aed0n7__Analysis_1__c> getanalysisId = [SELECT Id, End_User_Account__c FROM aed0n7__Analysis_1__c limit 1];
        endUserSummaryController.selectedAccountId =  getanalysisId[0].End_User_Account__c;

        // Set up page parameters
        PageReference pageRef = Page.EndUserSummaryPDFViewer; 
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('accountId', endUserSummaryController.selectedAccountId);
        
        // Start test context
        Test.startTest();
        EndUserSummaryPDFController controller1 = new EndUserSummaryPDFController();
        Test.stopTest();
    }
}