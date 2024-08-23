@isTest
public class InvoicesControllerTest {
    
    @TestSetup
    static void setup() {
        // Create RecordType for End User
        RecordType recTypeEndUser = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'End User' LIMIT 1];
        
        RecordType recTypeClient = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'Client' LIMIT 1];

        // Create Accounts
        Account accountsEndUser = new Account(Name = 'Main Contractor 1', RecordTypeId = recTypeEndUser.Id, aed0n7__Email__c = 'main1@example.com');
        insert accountsEndUser;
        
        Account accountsMC = new Account(Name = 'Main Contractor rec type', RecordTypeId = Schema.sObjectType.Account.getRecordTypeInfosByName().get('Aedon Customer Or Supplier').getRecordTypeId(), aed0n7__Email__c = 'main1@example.com');
        insert accountsMC;
        
        Account accountsClient = new Account(Name = 'Client acc1', RecordTypeId = recTypeClient.Id, aed0n7__Email__c = 'main1@example.com');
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
        
        Product2 productObject = new Product2();
        productObject.Name = 'Test product';
        productObject.aed0n7__Standard_Price__c = 1000; 
        insert productObject;
        
        Pay_Sheet__c paysheetObject = new Pay_Sheet__c();
        paysheetObject.End_User__c = accountsEndUser.Id;
        paysheetObject.Pay_Date__c =  Date.Today();
        paysheetObject.Deduction_1__c = productObject.Id;
        paysheetObject.Deduction_1_Price__c = 10;
        paysheetObject.Deduction_1_Quantity__c = 1;
        insert paysheetObject;
        
        // Create Client Sales Invoice Headers
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paysheetObject.Id,aedCn7__CL_Total_Net_Amount__c = 2000, aedCn7__CL_Analysis_1__c = analysisList[0].Id, aedCn7__CL_Account__c = accountsMC.Id, aedCn7__Client_Account_Lookup__c = accountsClient.Id, aedCn7__CL_Due_On__c = Date.today(), aedCn7__CL_Invoice_Date__c = Date.today()));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paysheetObject.Id, aedCn7__CL_Total_Net_Amount__c = 1000, aedCn7__CL_Analysis_1__c = analysisList[1].Id, aedCn7__CL_Account__c = accountsMC.Id, aedCn7__Client_Account_Lookup__c = accountsClient.Id, aedCn7__CL_Due_On__c = Date.today(), aedCn7__CL_Invoice_Date__c = Date.today()));
        insert invoiceHeaders;
        
        aed0n7__VAT__c  vatObject = new aed0n7__VAT__c();
        vatObject.Name = 'CX';
        vatObject.aed0n7__Description__c = 'Description';
        vatObject.aed0n7__Category__c = 'Zero Rate';
        insert vatObject;
        
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Profile profile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));
        String uniqueName = orgId + dateString + randomInt;
        User tuser = new User(  firstname = 'test',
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
        
        aed0n7__User_Company__c objUserCompany = new aed0n7__User_Company__c();
        objUserCompany.aed0n7__User__c = tuser.Id;
        objUserCompany.aed0n7__Current_Logged_In_Company__c = com.Id;
        insert objUserCompany;
        
        aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = '9810';
        objcoa.aed0n7__Company__c = objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa;
        
        aedCn7__Client_Sales_Invoice_Transactions__c salesInvoiceTransaction = new aedCn7__Client_Sales_Invoice_Transactions__c(
            aedCn7__Client_Sales_Invoice_Header__c = invoiceHeaders[0].Id,
            aedCn7__CL_Product__c = productObject.Id,
            aedCn7__CL_Quantity__c = 10,
            aedCn7__CL_Unit_Price__c = 100,
            aedCn7__CL_Sale_VAT__c = vatObject.Id,
            aedCn7__CL_Nominal_Code__c = objcoa.Id
        );
        insert salesInvoiceTransaction;
        
        aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  com.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.Pay_Sheet__c = paysheetObject.Id;
        objsiHeader.aedCn7__CL_Account__c = accountsMC.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        aedCn7__Client_Fee_Invoice_Transactions__c feeInvoiceTransaction = new aedCn7__Client_Fee_Invoice_Transactions__c(
            aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id,
            aedCn7__CL_Product__c = productObject.Id,
            aedCn7__CL_Quantity__c = 5,
            aedCn7__CL_Unit_Price__c = 50,
            aedCn7__CL_Sale_VAT__c = vatObject.Id,
            aedCn7__CL_Nominal_Code__c = objcoa.Id
        );
        insert feeInvoiceTransaction;
    }
    
    @isTest
    static void testInvoicesController() {
        
        List<aedCn7__Client_Sales_Invoice_Header__c> getInvoiceData = [select id, Pay_Sheet__c , aedCn7__CL_Total_Net_Amount__c, aedCn7__CL_Analysis_1__c, aedCn7__CL_Account__c, aedCn7__Client_Account_Lookup__c, aedCn7__CL_Due_On__c, aedCn7__CL_Invoice_Date__c from aedCn7__Client_Sales_Invoice_Header__c];
        Test.startTest();
        ApexPages.StandardController stdController = new ApexPages.StandardController(getInvoiceData[0]);
        InvoicesController controller = new InvoicesController(stdController);
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(null, controller.salesInvoice);
        System.assertNotEquals(null, controller.salesInvoiceTransactions);
        
    }
}