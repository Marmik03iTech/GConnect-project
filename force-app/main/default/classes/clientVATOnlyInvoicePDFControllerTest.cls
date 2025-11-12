@isTest
public class clientVATOnlyInvoicePDFControllerTest {

    @testSetup
    static void setupTestData() {
		RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mainContractorRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        
        Account maintAccount = new Account(
            Name = 'Main Account',
            Address_Line_1__c = '456 Street',
            Address_Line_2__c = 'Suite 789',
            Postcode__c = 'AB12 3CD',
            Email__c = 'test@test.com',
            VAT_Number_Entry__c = 'VAT123456', 
            RecordTypeId = mainContractorRecordType.Id,Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456'
        );
        insert maintAccount;
        
        Account clientAccount = new Account(
            Name = 'Client Account',
            Address_Line_1__c = '123 Street',
            Address_Line_2__c = 'Suite 456',
            Postcode__c = 'AB12 3CD',
            VAT_Number_Entry__c = 'VAT123456', 
            RecordTypeId = clientRecordType.Id,Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456'
        );
        insert clientAccount;
        
        Account accObj = [SELECT Id, Generate_ID__c FROM Account WHERE Name = :'Client Account' LIMIT 1];
		
        Pay_Sheet__c testPaySheet = new Pay_Sheet__c(
            Income_1_Net_Amount__c = 100,  // Setting Income fields
            Income_2_Net_Amount__c = 150,
            Income_3_Net_Amount__c = 200,
            Income_4_Net_Amount__c = 250,
            Income_5_Net_Amount__c = 0,
            Income_6_Net_Amount__c = 0,
            Income_7_Net_Amount__c = 0,
            Income_8_Net_Amount__c = 0,
            Income_9_Net_Amount__c = 0,
            Income_10_Net_Amount__c = 0,
            Income_11_Net_Amount__c = 0,
            Income_12_Net_Amount__c = 0,
            Pay_Date__c = Date.today().addDays(-10), 
            Client_Account__c = accObj.Id,
            G_Number__c = accObj.Generate_ID__c
        );
        insert testPaySheet;
 		
        Pay_Sheet__c testPaySheetObj = [SELECT Id, Total_Income__c FROM Pay_Sheet__c WHERE Client_Account__c = :accObj.Id LIMIT 1];
    
        aedCn7__Client_Sales_Invoice_Header__c testInvoice = new aedCn7__Client_Sales_Invoice_Header__c(
            
            aedCn7__CL_Currency_Exchange_Rate__c = 1.2,
            Pay_Sheet__c = testPaySheetObj.Id,
            aedCn7__Client_Account_Lookup__c = accObj.Id,
            aedCn7__CL_Invoice_Date__c = Date.today().addDays(-30), 
			aedCn7__CL_Due_On__c = Date.today().addDays(30),
            aedCn7__CL_Account__c = maintAccount.Id
			
 
        );
        insert testInvoice;
    }
    
    @isTest
    static void testConstructor() {
        
        Account accObj = [SELECT Id, Generate_ID__c FROM Account WHERE Name = :'Client Account' LIMIT 1];
        // Simulate Page Parameters
        Test.startTest();
        ApexPages.currentPage().getParameters().put('id', accObj.Id);
        ApexPages.currentPage().getParameters().put('fromdate', String.valueOf(Date.today().addMonths(-1)));
        ApexPages.currentPage().getParameters().put('todate', String.valueOf(Date.today()));

        // Instantiate Controller
        ApexPages.StandardController stdController = new ApexPages.StandardController(accObj);
        clientVATOnlyInvoicePDFController controller = new clientVATOnlyInvoicePDFController(stdController);
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, controller.accountId, 'AccountId should be initialized');
        System.assertNotEquals(null, controller.fromDate, 'From Date should be set');
        System.assertNotEquals(null, controller.toDate, 'To Date should be set');
    }
    
    @isTest
    static void testFetchVatOnlyData() {
        Test.startTest();
        ApexPages.currentPage().getParameters().put('id', [SELECT Id FROM Account LIMIT 1].Id);

        ApexPages.StandardController stdController = new ApexPages.StandardController([SELECT Id FROM Account LIMIT 1]);
        clientVATOnlyInvoicePDFController controller = new clientVATOnlyInvoicePDFController(stdController);
        controller.fetchVatOnlyData();
        Test.stopTest();

        // Assertions
        System.assert(controller.accRec != null, 'Account record should be retrieved');
    }

    
}