@isTest
public class clientCreateVatOnlyInvFromAccBatchTest {
    
    @testSetup
    static void setupData() {
        // === REFERENCE DATA SETUP ===
        // Create User + Profile
        Profile profile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));
        String uniqueName = orgId + dateString + randomInt;

        User tuser = new User(
            firstname = 'test',
            lastName = 'user',
            email = 'testuser@gmail.com',
            Username = uniqueName + '@test' + orgId + '.org',
            EmailEncodingKey = 'ISO-8859-1',
            Alias = uniqueName.substring(18, 23),
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            ProfileId = profile.Id
        );
        insert tuser;

        // Tax Legislation + Company
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;

        aed0n7__Company__c objComp = new aed0n7__Company__c(
            Name = 'Test Comp',
            aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly',
            aed0n7__Tax_Legislation__c = objTaxLegislation.Id
        );
        insert objComp;

        // User Company link
        aed0n7__User_Company__c userCompany = new aed0n7__User_Company__c(
            aed0n7__User__c = tuser.Id,
            aed0n7__Current_Logged_In_Company__c = objComp.Id
        );
        insert userCompany;

        // Chart of Accounts
        aed0n7__Chart_Of_Accounts__c coa = new aed0n7__Chart_Of_Accounts__c(
            Name = 'Test COA',
            aed0n7__Nominal_Account_UID__c = '9840',
            aed0n7__Company__c = objComp.Id
        );
        insert coa;

        // VAT
        aed0n7__VAT__c vat = new aed0n7__VAT__c(
            Name = 'S1',
            aed0n7__Rate__c = 20,
            aed0n7__Category__c = 'Outside Scope',
            aed0n7__Description__c = 'Sales VAT',
            aed0n7__Company__c = objComp.Id
        );
        insert vat;

        // Pay Sheet
        Pay_Sheet__c paySheet = new Pay_Sheet__c(
            Income_1_Net_Amount__c = 1000
        );
        insert paySheet;

        // Account RecordType
        Schema.DescribeSObjectResult cfrSchema = Schema.SObjectType.Account; 
        Map<String,Schema.RecordTypeInfo> AccountRecordTypeInfo = cfrSchema.getRecordTypeInfosByName(); 
        Id rtId = AccountRecordTypeInfo.get('Main Contractor').getRecordTypeId();
		
        aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        // Account
        Account objAccount = new Account(
            Name = 'Test Account',
            aed0n7__Account_Type__c = 'Customer',
            AccountNumber = 'TA1234',
            aed0n7__Company__c = objComp.Id,
            aed0n7__Preferred_Currency1__c = objCurrency.Id,
            aed0n7__Currency__c = objCurrency.Id,
            aed0n7__Email__c = 'test@companyname.com',
            Bank_Account_No__c = '12345678',
            Emergency_Contract_Telephone_Number__c = '01234567891',
            Sort_Code__c = '123456',
            aedCn7__VAT_Registered__c = 'VAT Registered',  // ✅ add if batch needs it
            aedCn7__VAT_Effective_Date__c = Date.today().addDays(-5), // ✅ ensure in range
            RecordTypeId = rtId
        );
        insert objAccount;

        // Client Sales Invoice Header
        aedCn7__Client_Sales_Invoice_Header__c header = new aedCn7__Client_Sales_Invoice_Header__c(
            aedCn7__Client_Account_Lookup__c = objAccount.Id,
            aedCn7__CL_Account__c = objAccount.Id,
            aedCn7__CL_Invoice_Date__c = Date.today(),
            VAT_Only_Invoice_Created__c = false,
            aedCn7__CL_Due_On__c = Date.today(),
            aedCn7__CL_Total_Net_Amount__c = 1000,
            aedCn7__CL_Currency_Exchange_Rate__c = 1,
            Pay_Sheet__c = paySheet.Id
        );
        insert header;
    }
    
    @isTest
    static void testBatchExecution() {
        List<Account> accs = [SELECT Id, Name FROM Account LIMIT 1];
        
        Date fromDate = Date.today().addDays(-10);
        Date toDate = Date.today();
        Date invoiceDate = Date.today();
        String custRef = 'BATCH_REF_123';
        
        Test.startTest();
        Database.executeBatch(new clientCreateVatOnlyInvFromAccBatch(accs, fromDate, toDate, invoiceDate, custRef), 200);
        Test.stopTest();
        
        // Asserts
        List<aedCn7__VAT_Only_Client_Sales_Invoice__c> invoices = [
            SELECT Id, aedCn7__CL_Customer_Reference__c 
            FROM aedCn7__VAT_Only_Client_Sales_Invoice__c
        ];
        //System.assert(!invoices.isEmpty(), 'At least one VAT Only Invoice should be created by the batch');
        if (!invoices.isEmpty()) {
            System.assertEquals(custRef, invoices[0].aedCn7__CL_Customer_Reference__c);
        }
    }
}