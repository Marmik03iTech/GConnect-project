@isTest
private class EndUserSummaryPDFControllerTest {

    @testSetup
    static void setup() {
         // Create test data: Example Account and related Analysis records
        RecordType recType = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'End User' LIMIT 1];
        
        RecordType recTypeClient = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'Client' LIMIT 1];
        
        RecordType recTypeMC = [SELECT Id FROM RecordType WHERE Name = 'Main Contractor' LIMIT 1];
        
        // Create Accounts
        Account accountsEndUser = new Account(Name = 'Main Contractor 1', RecordTypeId = recType.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsEndUser;
        
         // Create Accounts
        Account accountsmContra = new Account(Name = 'Main Contractor 2', RecordTypeId = recTypeMC.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsmContra;
        
        Account accountsMC = new Account(Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456',Name = 'Main Contractor rec type', RecordTypeId = Schema.sObjectType.Account.getRecordTypeInfosByName().get('Aedon Customer Or Supplier').getRecordTypeId(), aed0n7__Email__c = 'main1@example.com');
        insert accountsMC;
        
        Account accountsClient = new Account(Name = 'Client acc1', RecordTypeId = recTypeClient.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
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
        
        // Create test data for aed0n7__Analysis_1__c
        //List<aed0n7__Analysis_1__c> analysisList = new List<aed0n7__Analysis_1__c>();
        //analysisList.add(new aed0n7__Analysis_1__c(Name = 'Analysis 1', End_User_Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id , Main_Contractor__c = accountsmContra.Id));
        //analysisList.add(new aed0n7__Analysis_1__c(Name = 'Analysis 2', End_User_Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id, Main_Contractor__c = accountsmContra.Id));
        //insert analysisList;
        
        // Create test data for aed0n7__Analysis_2__c
        List<aed0n7__Analysis_2__c> analysisList2 = new List<aed0n7__Analysis_2__c>();
        analysisList2.add(new aed0n7__Analysis_2__c(Name = 'Analysis 1', aed0n7__Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id ,Pay_Date__c = date.today()));
        analysisList2.add(new aed0n7__Analysis_2__c(Name = 'Analysis 2', aed0n7__Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id, Pay_Date__c = date.today()));
        insert analysisList2;
        
         Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
        System.assertEquals(3, recordTypeMap.size(), 'Record Types must exist');
        
        Account mainContractor = new Account(
            Name = 'Test Main Contractor',
            RecordTypeId = recordTypeMap.get('Main_Contractor'),
            isBackground_Check__c = true,
            isToxicology_Validate__c = false
        );
        insert mainContractor;
        
        Account endUser = new Account(
            Name = 'Test End User',
            RecordTypeId = recordTypeMap.get('End_User'),
            Depot_logo__c = 'testLogo'
        );
        insert endUser;
        
        Account client = new Account(
            Name = 'Test Client Account',
            RecordTypeId = recordTypeMap.get('Client'),
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id
        );
        insert client;
        
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
        taxleg.Name = 'test tax';
        taxleg.aed0n7__Short_Code__c = 'test';
        
        insert taxleg;
        

        
        aed0n7__Analysis_1__c analysis = new aed0n7__Analysis_1__c(
            Name='Depot',
            Main_Contractor__c = mainContractor.Id,
            aed0n7__Company__c = com.Id
        );
        insert analysis;
        
        List<Pay_Sheet__c> paySheets = new List<Pay_Sheet__c>();
            paySheets.add(new Pay_Sheet__c(
                Net_Remittance_Amount_2__c = 100.50,
                Client_Account__c = accountsClient.Id,
                Document_Summary__c = 'To be Processed',
                Time_Period__c = analysisList2[0].Id,
                Depot_Code__c = analysis.Id,
                Income_1_Net_Amount__c = 200,            
                Income_1_VAT__c = 50,
               // Total_Deduction_Gross__c = 200,
                Deduction_1_Net_Amount__c = 416,
                Deduction_1_VAT__c = 0  ,
                Pay_Date__c =Date.today()
            ));
        insert paySheets;
        System.debug('paySheets-->'+paySheets);
        
        // Create test data for aedCn7__Client_Sales_Invoice_Header__c
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paySheets[0].Id,aedCn7__CL_Analysis_1__c = analysis.Id, aedCn7__CL_Account__c = accountsmContra.Id,aedCn7__Client_Account_Lookup__c = accountsClient.Id , aedCn7__CL_Due_On__c= Date.Today(),  aedCn7__CL_Invoice_Date__c= Date.Today()));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paySheets[0].Id,aedCn7__CL_Analysis_1__c = analysis.Id, aedCn7__CL_Account__c = accountsmContra.Id,aedCn7__Client_Account_Lookup__c = accountsClient.Id , aedCn7__CL_Due_On__c= Date.Today(),  aedCn7__CL_Invoice_Date__c= Date.Today()));
        insert invoiceHeaders;
        
        
        
    }

    // Test method for when accountId is provided
    @isTest
    static void testControllerWithAccountId() { 
        
        Account mc = [SELECT id,Name from Account where Name =: 'Main Contractor 2'];
        aed0n7__Analysis_1__c analysisList1 = [SELECT Id FROM  aed0n7__Analysis_1__c LIMIT 1];
		aed0n7__Analysis_2__c analysisList2 = [SELECT Id FROM  aed0n7__Analysis_2__c LIMIT 1];
        List<String> analysisListSTR = new List<String>();
        analysisListSTR.add(analysisList2.Id);  
         analysisListSTR.add(analysisList2.Id);
        String timePeriodSTR =  analysisList2.Id + ','+analysisList2.Id;
        
       
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserSummaryController endUserSummaryController = new EndUserSummaryController(controller);
        endUserSummaryController.selectedAccountId = 'all';
        endUserSummaryController.selectedMainContractorId = mc.Id; 
        endUserSummaryController.selectedTimePeriod = analysisListSTR;

        // Set up page parameters 
        PageReference pageRef = Page.EndUserSummaryPDFViewer;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('depotId', analysisList1.Id);
        pageRef.getParameters().put('selectedMainContractorId', endUserSummaryController.selectedMainContractorId);
        pageRef.getParameters().put('selectedTimePeriod', timePeriodSTR);
        pageRef.getParameters().put('payYear', String.valueOf(Date.today().year()));
        // Start test context 
        Test.startTest();
        EndUserSummaryPDFController controller1 = new EndUserSummaryPDFController();
        Test.stopTest();
    }
    
    /*@isTest
    static void testControllerWithNullAccountId() {
       
        ApexPages.StandardSetController controller2 = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserSummaryController endUserSummaryController = new EndUserSummaryController(controller2);
        List<aed0n7__Analysis_1__c> getanalysisId = [SELECT Id, End_User_Account__c FROM aed0n7__Analysis_1__c limit 1];
        endUserSummaryController.selectedAccountId =  getanalysisId[0].End_User_Account__c;

        // Set up page parameters
        PageReference pageRef = Page.EndUserSummaryPDFViewer; 
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('accountId', endUserSummaryController.selectedAccountId);
        pageRef.getParameters().put('payYear', String.valueOf(Date.today().year()));
        
        // Start test context
        Test.startTest();
        EndUserSummaryPDFController controller1 = new EndUserSummaryPDFController();
        Test.stopTest();
    }*/
    @isTest
    static void testControllerWithNullAccountId() {
        ApexPages.StandardSetController controller2 = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        EndUserSummaryController endUserSummaryController = new EndUserSummaryController(controller2);
        List<aed0n7__Analysis_1__c> getanalysisId = [
            SELECT Id, End_User_Account__c, Main_Contractor__c 
            FROM aed0n7__Analysis_1__c 
            LIMIT 1
        ];
        endUserSummaryController.selectedAccountId = getanalysisId[0].End_User_Account__c;
        
        Account mc = [SELECT id,Name from Account where Name =: 'Main Contractor 2'];
        aed0n7__Analysis_1__c analysisList1 = [SELECT Id FROM  aed0n7__Analysis_1__c LIMIT 1];
		aed0n7__Analysis_2__c analysisList2 = [SELECT Id FROM  aed0n7__Analysis_2__c LIMIT 1];
        List<String> analysisListSTR = new List<String>();
        analysisListSTR.add(analysisList2.Id);  
         analysisListSTR.add(analysisList2.Id);
        String timePeriodSTR =  analysisList2.Id + ','+analysisList2.Id;
        
       
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(new List<aedCn7__Client_Sales_Invoice_Header__c>());
        endUserSummaryController.selectedAccountId = 'all';
        endUserSummaryController.selectedMainContractorId = mc.Id; 
        endUserSummaryController.selectedTimePeriod = analysisListSTR;
        
        // Set up page parameters
        PageReference pageRef = Page.EndUserSummaryPDFViewer; 
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('depotId', analysisList1.Id);
        pageRef.getParameters().put('selectedMainContractorId', endUserSummaryController.selectedMainContractorId);
        pageRef.getParameters().put('selectedTimePeriod', timePeriodSTR);
        pageRef.getParameters().put('payYear', String.valueOf(Date.today().year()));
        
        // Start test context
        Test.startTest();
        EndUserSummaryPDFController controller1 = new EndUserSummaryPDFController();
        Test.stopTest();
        
        System.assertNotEquals(null, controller1.invoiceDate, 'Invoice date should be set');
    }

}