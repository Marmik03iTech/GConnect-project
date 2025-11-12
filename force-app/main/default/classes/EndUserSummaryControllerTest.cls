@isTest
private class EndUserSummaryControllerTest {

    @testSetup
    static void setup() {
        // Create RecordTypes
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User', 'Aedon_Customer_Or_Supplier')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }

        // Accounts
        Account mainContractor = new Account(
            Name = 'Main Contractor 1',
            RecordTypeId = recordTypeMap.get('Main_Contractor'),
            aed0n7__Email__c = 'main1@example.com'
        );
        insert mainContractor;

        Account endUser = new Account(
            Name = 'End User 1',
            RecordTypeId = recordTypeMap.get('End_User')
        );
        insert endUser;

        Account client = new Account(
            Name = 'Client 1',
            RecordTypeId = recordTypeMap.get('Client')
        );
        insert client;

        // Tax & Company
        aed0n7__Tax_Legislation__c taxLeg = new aed0n7__Tax_Legislation__c(
            Name = 'United Kingdom',
            aed0n7__Short_Code__c = 'UK'
        );
        insert taxLeg;

        aed0n7__Company__c company = new aed0n7__Company__c(
            Name = 'Test Company',
            aed0n7__Tax_Legislation__c = taxLeg.Id,
            aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly'
        );
        insert company;

        // Analysis_1 records (Depot)
        aed0n7__Analysis_1__c depot1 = new aed0n7__Analysis_1__c(
            Name = 'Depot 1',
            Main_Contractor__c = mainContractor.Id,
            aed0n7__Company__c = company.Id
        );
        insert depot1;

        // Analysis_2 records (Time Period)
        aed0n7__Analysis_2__c timePeriod1 = new aed0n7__Analysis_2__c(
            Name = 'Week 1',
            aed0n7__Account__c = endUser.Id,
            aed0n7__Company__c = company.Id,
            Pay_Date__c = Date.today()
        );
        insert timePeriod1;

        // Pay_Sheet
        Pay_Sheet__c ps = new Pay_Sheet__c(
            Client_Account__c = client.Id,
            Document_Summary__c = 'To be Processed',
            Time_Period__c = timePeriod1.Id,
            Depot_Code__c = depot1.Id,
            Pay_Date__c = Date.today()
        );
        insert ps;

        // Client Sales Invoice Headers
        aedCn7__Client_Sales_Invoice_Header__c inv = new aedCn7__Client_Sales_Invoice_Header__c(
            Pay_Sheet__c = ps.Id,
            aedCn7__CL_Analysis_1__c = depot1.Id,
            aedCn7__CL_Account__c = mainContractor.Id,
            aedCn7__End_User__c = endUser.Id,
            aedCn7__Client_Account_Lookup__c = client.Id,
            aedCn7__CL_Invoice_Date__c = Date.today(),
            aedCn7__CL_Due_On__c = Date.today()
        );
        insert inv;
    }

    @isTest
    static void testConstructorAndFetchMainContractor() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(
            new List<aedCn7__Client_Sales_Invoice_Header__c>()
        );
        EndUserSummaryController ctrl = new EndUserSummaryController(controller);

        System.assertNotEquals(null, ctrl.mainContractorAccounts, 'Main Contractor Accounts should not be null');
        System.assertNotEquals(null, ctrl.endUserAccounts, 'End User Accounts should not be null');
        System.assertNotEquals(null, ctrl.timePeriodOptions, 'Time Period options should not be null');

        // fetchMainContractor branch
        Test.startTest();
        ctrl.fetchMainContractor();
        Test.stopTest();
        System.assert(ctrl.mainContractorAccounts.size() > 0, 'Should fetch at least one main contractor');
    }

    @isTest
    static void testHandleMainContractorChangeAndDepotAndPayYear() {
        Account mc = [SELECT Id, aed0n7__Email__c FROM Account WHERE RecordType.DeveloperName='Main_Contractor' LIMIT 1];
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(
            new List<aedCn7__Client_Sales_Invoice_Header__c>()
        );
        EndUserSummaryController ctrl = new EndUserSummaryController(controller);
        ctrl.selectedMainContractorEmail = mc.Id + '::' + mc.aed0n7__Email__c;

        Test.startTest();
        ctrl.handleMainContractorChange();
        ctrl.handleDepotChange();
        ctrl.handlePayYearChange();
        Test.stopTest();

        System.assert(ctrl.depotOptions.size() > 0, 'Depot options should be populated');
        System.assert(ctrl.payYearOptions.size() > 0, 'Pay Year options should be populated');
    }

    @isTest
    static void testFetchTimePeriodAndRelatedData() {
        Account mc = [SELECT Id, aed0n7__Email__c FROM Account WHERE RecordType.DeveloperName='Main_Contractor' LIMIT 1];
        aed0n7__Analysis_2__c tp = [SELECT Id FROM aed0n7__Analysis_2__c LIMIT 1];
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(
            new List<aedCn7__Client_Sales_Invoice_Header__c>()
        );
        EndUserSummaryController ctrl = new EndUserSummaryController(controller);
        ctrl.selectedMainContractorEmail = mc.Id + '::' + mc.aed0n7__Email__c;
        ctrl.selectedMainContractorId = mc.Id;
        ctrl.selectedDepotId = [SELECT Id FROM aed0n7__Analysis_1__c LIMIT 1].Id;
        ctrl.selectedPayYear = String.valueOf(Date.today().year());
        ctrl.selectedTimePeriod = new List<String>{ tp.Id };

        Test.startTest();
        ctrl.fetchTimePeriod();
        ctrl.fetchRelatedData();
        Test.stopTest();

        System.assert(ctrl.timePeriodOptions.size() > 0, 'Time Period options should be populated');
        System.assert(ctrl.CSIList.size() > 0, 'CSIList should be populated');
    }

    @isTest
    static void testFetchRelatedDataWithErrors() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(
            new List<aedCn7__Client_Sales_Invoice_Header__c>()
        );
        EndUserSummaryController ctrl = new EndUserSummaryController(controller);

        // No main contractor selected
        ctrl.selectedMainContractorEmail = 'none';
        ctrl.selectedDepotId = 'none';
        ctrl.selectedPayYear = 'none';
        ctrl.selectedTimePeriod = null;

        Test.startTest();
        ctrl.fetchRelatedData();
        Test.stopTest();

        System.assertEquals('Please select a main contractor!', ctrl.errorMessage);
    }
    
    @isTest
    static void testFetchRelatedDataWithErrorsShow() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(
            new List<aedCn7__Client_Sales_Invoice_Header__c>()
        );
        EndUserSummaryController ctrl = new EndUserSummaryController(controller);

        // No main contractor selected
        ctrl.selectedMainContractorEmail = null;
        ctrl.selectedDepotId = null;
        ctrl.selectedPayYear = null;
        ctrl.selectedTimePeriod = null;

        Test.startTest();
        ctrl.fetchRelatedData();
        Test.stopTest();

    }
    
    

    @isTest
    static void testSendEmail() {
        Account mc = [SELECT Id, aed0n7__Email__c FROM Account WHERE RecordType.DeveloperName='Main_Contractor' LIMIT 1];
        Pay_Sheet__c ps = [SELECT Id, Time_Period__c FROM Pay_Sheet__c LIMIT 1];
        aed0n7__Analysis_1__c depot = [SELECT Id FROM aed0n7__Analysis_1__c LIMIT 1];

        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(
            new List<aedCn7__Client_Sales_Invoice_Header__c>()
        );
        EndUserSummaryController ctrl = new EndUserSummaryController(controller);

        ctrl.selectedMainContractorEmail = mc.Id + '::' + mc.aed0n7__Email__c;
        ctrl.selectedMainContractorId = mc.Id;
        ctrl.selectedDepotId = depot.Id;
        ctrl.selectedPayYear = String.valueOf(Date.today().year());
        ctrl.selectedTimePeriod = new List<String>{ ps.Time_Period__c };

        Test.startTest();
        PageReference result = ctrl.sendEmail();
        Test.stopTest();

        System.assertEquals(null, result, 'sendEmail should return null PageReference');
        System.assert(ctrl.successMessage != null, 'Success message should be set');
    }
    
    @isTest
    static void testFetchRelatedData_DepotNone() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(
            new List<aedCn7__Client_Sales_Invoice_Header__c>()
        );
        EndUserSummaryController ctrl = new EndUserSummaryController(controller);
        
        ctrl.selectedMainContractorEmail = 'someId::main1@example.com'; // valid email
        ctrl.selectedDepotId = 'none';  
        ctrl.selectedPayYear = String.valueOf(Date.today().year());
        ctrl.selectedTimePeriod = new List<String>{ 'fakeId' };
            
        Test.startTest();
        ctrl.fetchRelatedData();
        Test.stopTest();
        
        System.assertEquals('Please select a depot!', ctrl.errorMessage);
    }
    
    @isTest
    static void testFetchRelatedData_PayYearNone() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(
            new List<aedCn7__Client_Sales_Invoice_Header__c>()
        );
        EndUserSummaryController ctrl = new EndUserSummaryController(controller);
        
        ctrl.selectedMainContractorEmail = 'someId::main1@example.com';
        ctrl.selectedDepotId = 'fakeDepot';
        ctrl.selectedPayYear = 'none'; 
        ctrl.selectedTimePeriod = new List<String>{ 'fakeId' };
            
        Test.startTest();
        ctrl.fetchRelatedData();
        Test.stopTest();
        
        System.assertEquals('Please select a pay year!', ctrl.errorMessage);
    }
    
    @isTest
    static void testFetchRelatedData_EmailNotFound() {
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(
            new List<aedCn7__Client_Sales_Invoice_Header__c>()
        );
        EndUserSummaryController ctrl = new EndUserSummaryController(controller);
        
        ctrl.selectedMainContractorEmail = 'Email not found'; 
        ctrl.selectedDepotId = 'fakeDepot';
        ctrl.selectedPayYear = String.valueOf(Date.today().year());
        ctrl.selectedTimePeriod = new List<String>{ 'fakeId' };
            
        Test.startTest();
        ctrl.fetchRelatedData();
        Test.stopTest();
        
        System.assertEquals('Email is not found in this selected main contractor!', ctrl.errorMessage);
    }

}