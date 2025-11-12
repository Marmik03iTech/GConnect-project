@isTest
public class EmailSentFieldResetBatchTest {

    private static void setupData() {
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
        
        Product2 productObject = new Product2(Name = 'Test product', aed0n7__Standard_Price__c = 1000); 
        insert productObject;
        
        Pay_Sheet__c paysheetObject = new Pay_Sheet__c(End_User__c = accountsEndUser.Id, Pay_Date__c = Date.Today(), Deduction_1__c = productObject.Id, Deduction_1_Price__c = 10, Deduction_1_Quantity__c = 1);
        insert paysheetObject;
        
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(aedCn7__CL_Email_Sent__c = true, Pay_Sheet__c = paysheetObject.Id,aedCn7__CL_Total_Net_Amount__c = 2000, aedCn7__CL_Analysis_1__c = analysisList[0].Id, aedCn7__CL_Account__c = accountsMC.Id, aedCn7__Client_Account_Lookup__c = accountsClient.Id, aedCn7__CL_Due_On__c = Date.today(), aedCn7__CL_Invoice_Date__c = Date.today()));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(aedCn7__CL_Email_Sent__c = true, Pay_Sheet__c = paysheetObject.Id, aedCn7__CL_Total_Net_Amount__c = 1000, aedCn7__CL_Analysis_1__c = analysisList[1].Id, aedCn7__CL_Account__c = accountsMC.Id, aedCn7__Client_Account_Lookup__c = accountsClient.Id, aedCn7__CL_Due_On__c = Date.today(), aedCn7__CL_Invoice_Date__c = Date.today()));
        insert invoiceHeaders;
    }
    
    @isTest
    static void testBatchExecution() {
        // Create test data
        setupData();
        
        // Execute the batch
        Test.startTest();
        EmailSentFieldResetBatch batch = new EmailSentFieldResetBatch();
        Database.executeBatch(batch);
        Test.stopTest();
        
        // Verify that all records have aedCn7__CL_Email_Sent__c set to false
        List<aedCn7__Client_Sales_Invoice_Header__c> updatedRecords = [SELECT Id, aedCn7__CL_Email_Sent__c FROM aedCn7__Client_Sales_Invoice_Header__c WHERE aedCn7__CL_Email_Sent__c = false];
        System.assertEquals(2, updatedRecords.size(), 'All records should have aedCn7__CL_Email_Sent__c set to false');
    }
    
    @isTest
    static void testSchedulableExecution() {
        // Create test data
        setupData();
        
        // Execute the schedulable
        Test.startTest();
        String cronExp = '0 0 0 1 1 ? 2099'; // Any future date
        EmailSentFieldResetBatch batch = new EmailSentFieldResetBatch();
        System.schedule('Test Schedule', cronExp, batch);
        Test.stopTest();
        
        // Verify that all records have aedCn7__CL_Email_Sent__c set to false
        List<aedCn7__Client_Sales_Invoice_Header__c> updatedRecords = [SELECT Id, aedCn7__CL_Email_Sent__c FROM aedCn7__Client_Sales_Invoice_Header__c WHERE aedCn7__CL_Email_Sent__c = false];
        System.assertEquals(0, updatedRecords.size(), 'All records should have aedCn7__CL_Email_Sent__c set to false');
    }
}