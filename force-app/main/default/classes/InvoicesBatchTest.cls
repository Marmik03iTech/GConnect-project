@isTest
public class InvoicesBatchTest {
    
    private static List<aedCn7__Client_Sales_Invoice_Header__c> createTestData() {
        // Create RecordType for End User
        RecordType recType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
       RecordType recMCType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType recTypeClient =[SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType recTypeAedon = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Aedon_Customer_Or_Supplier' AND IsActive = true LIMIT 1];
        
        // Create Accounts
        Account accountsEndUser = new Account(Name = 'Main Contractor 1', RecordTypeId = recType.Id, Email__c = 'main1@exampleEU.com',aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsEndUser;
        
        Account accountsMC = new Account(Name = 'Main Contractor rec type', RecordTypeId =recTypeAedon.Id, Email__c = 'main1@exampleMC.com',aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsMC;
        
        Account accountsClient = new Account(Name = 'Client acc1', RecordTypeId = recTypeClient.Id, Email__c = 'main1@example.com',aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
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
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paysheetObject.Id,aedCn7__CL_Total_Net_Amount__c = 2000, aedCn7__CL_Analysis_1__c = analysisList[0].Id, aedCn7__CL_Account__c = accountsMC.Id, aedCn7__Client_Account_Lookup__c = accountsClient.Id, aedCn7__CL_Due_On__c = Date.today(), aedCn7__CL_Invoice_Date__c = Date.today()));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paysheetObject.Id, aedCn7__CL_Total_Net_Amount__c = 1000, aedCn7__CL_Analysis_1__c = analysisList[1].Id, aedCn7__CL_Account__c = accountsMC.Id, aedCn7__Client_Account_Lookup__c = accountsClient.Id, aedCn7__CL_Due_On__c = Date.today(), aedCn7__CL_Invoice_Date__c = Date.today()));
        insert invoiceHeaders;
  
        return invoiceHeaders;
    }

    @isTest
    static void testInvoicesBatch() {
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = createTestData();

        // Create batch instance
        Set<Id> invoiceIds = new Set<Id>{invoiceHeaders[0].Id, invoiceHeaders[1].Id};
        String invoiceType = 'Actual'; // or 'Draft', depending on what you want to test

        InvoicesBatch batch = new InvoicesBatch(invoiceIds, invoiceType);
        
        Test.startTest();
        // Execute batch
        Database.executeBatch(batch);
        Test.stopTest();
    }
}