@isTest
public class InvoicesControllerTest {
    
    @TestSetup
    static void setup() {
        // Create RecordType for End User
        RecordType recTypeEndUser = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'End User' LIMIT 1];
        
        RecordType recTypeClient = [SELECT Id FROM RecordType WHERE NamespacePrefix = 'aedCn7' AND Name = 'Client' LIMIT 1];
        
        // Create Accounts
        Account accountsEndUser = new Account(Name = 'Main Contractor 1', RecordTypeId = recTypeEndUser.Id, aed0n7__Email__c = 'main1@example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert accountsEndUser;
        
        Account accountsMC = new Account(Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456',Name = 'Main Contractor rec type', RecordTypeId = Schema.sObjectType.Account.getRecordTypeInfosByName().get('Aedon Customer Or Supplier').getRecordTypeId(), aed0n7__Email__c = 'main1@example.com', Address_Line_1__c = 'Test', Town__c='test',Postcode__c='34545', aedCn7__VAT_Registered__c='VAT Registered',aedCn7__Client_VAT_Number__c='377545065');
        insert accountsMC;
        
        Account accountsClient = new Account(Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456',Name = 'Client acc1', RecordTypeId = recTypeClient.Id, aed0n7__Email__c = 'main1@example.com',  aedCn7__VAT_Registered__c='VAT Registered',aedCn7__Client_VAT_Number__c='377545065');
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
        
        List<aed0n7__Analysis_2__c> analysisList2 = new List<aed0n7__Analysis_2__c>();
        analysisList2.add(new aed0n7__Analysis_2__c(Name = 'Analysis 12', aed0n7__Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id, Pay_Date__c =Date.Today() ));
        analysisList2.add(new aed0n7__Analysis_2__c(Name = 'Analysis 22', aed0n7__Account__c = accountsEndUser.Id, aed0n7__Company__c = com.Id, Pay_Date__c =Date.Today()));
        insert analysisList2;
        
        Product2 productObject = new Product2();
        productObject.Name = 'Test product';
        productObject.aed0n7__Standard_Price__c = 1000; 
        productObject.Is_Accountancy__c = True;
        productObject.aed0n7__Product_Type__c = 'Sales';
        insert productObject;
        
        Product2 productObject1 = new Product2();
        productObject1.Name = 'Test product2';
        productObject1.aed0n7__Standard_Price__c = 2000; 
        productObject1.Is_Accountancy__c = True;
        insert productObject1;
        
        
        Pay_Sheet__c paysheetObject = new Pay_Sheet__c();
        paysheetObject.Income_1__c = productObject.Id;
        paysheetObject.Income_2__c = productObject1.Id;
        paysheetObject.Income_3__c = productObject.Id;
        paysheetObject.Income_4__c = productObject1.Id;
        paysheetObject.Income_5__c = productObject.Id;
        paysheetObject.Income_6__c = productObject1.Id;
        paysheetObject.Income_7__c = productObject.Id;
        paysheetObject.Income_8__c = productObject1.Id;
        paysheetObject.Income_9__c = productObject.Id;
        paysheetObject.Income_10__c = productObject1.Id;
        paysheetObject.Income_11__c = productObject.Id;
        paysheetObject.Income_12__c = productObject1.Id;
        paysheetObject.End_User__c = accountsEndUser.Id;
        paysheetObject.Pay_Date__c = Date.Today();
        paysheetObject.Deduction_1__c = productObject.Id;
        paysheetObject.Deduction_1_Price__c = 10;
        paysheetObject.Deduction_1_Quantity__c = 1;
        paysheetObject.Deduction_2__c = productObject1.Id;
        paysheetObject.Deduction_2_Price__c = 15;
        paysheetObject.Deduction_2_Quantity__c = 2;
        paysheetObject.Deduction_3__c = productObject.Id;
        paysheetObject.Deduction_3_Price__c = 20;
        paysheetObject.Deduction_3_Quantity__c = 3;
        paysheetObject.Deduction_4__c = productObject1.Id;
        paysheetObject.Deduction_4_Price__c = 25;
        paysheetObject.Deduction_4_Quantity__c = 4;
        paysheetObject.Deduction_5__c = productObject.Id;
        paysheetObject.Deduction_5_Price__c = 30;
        paysheetObject.Deduction_5_Quantity__c = 5;
        paysheetObject.Deduction_6__c = productObject1.Id;
        paysheetObject.Deduction_6_Price__c = 35;
        paysheetObject.Deduction_6_Quantity__c = 6;
        paysheetObject.Deduction_7__c = productObject.Id;
        paysheetObject.Deduction_7_Price__c = 40;
        paysheetObject.Deduction_7_Quantity__c = 7;
        paysheetObject.Deduction_8__c = productObject1.Id;
        paysheetObject.Deduction_8_Price__c = 45;
        paysheetObject.Deduction_8_Quantity__c = 8;
        paysheetObject.Deduction_9__c = productObject.Id;
        paysheetObject.Deduction_9_Price__c = 50;
        paysheetObject.Deduction_9_Quantity__c = 9;
        paysheetObject.Deduction_10__c = productObject1.Id;
        paysheetObject.Deduction_10_Price__c = 55;
        paysheetObject.Deduction_10_Quantity__c = 10;
        paysheetObject.Deduction_11__c = productObject.Id;
        paysheetObject.Deduction_11_Price__c = 60;
        paysheetObject.Deduction_11_Quantity__c = 11;
        paysheetObject.Deduction_12__c = productObject1.Id;
        paysheetObject.Deduction_12_Price__c = 65;
        paysheetObject.Deduction_12_Quantity__c = 12;
        paysheetObject.Deduction_1_Net_Amount__c = 100;
        paysheetObject.Deduction_1_VAT__c = 100;
        paysheetObject.Deduction_2_Net_Amount__c = 110;
        paysheetObject.Deduction_2_VAT__c = 110;
        paysheetObject.Deduction_3_Net_Amount__c = 120;
        paysheetObject.Deduction_3_VAT__c = 120;
        paysheetObject.Deduction_4_Net_Amount__c = 130;
        paysheetObject.Deduction_4_VAT__c = 130;
        paysheetObject.Deduction_5_Net_Amount__c = 140;
        paysheetObject.Deduction_5_VAT__c = 140;
        paysheetObject.Deduction_6_Net_Amount__c = 150;
        paysheetObject.Deduction_6_VAT__c = 150;
        paysheetObject.Deduction_7_Net_Amount__c = 160;
        paysheetObject.Deduction_7_VAT__c = 160;
        paysheetObject.Deduction_8_Net_Amount__c = 170;
        paysheetObject.Deduction_8_VAT__c = 170;
        paysheetObject.Deduction_9_Net_Amount__c = 180;
        paysheetObject.Deduction_9_VAT__c = 180;
        paysheetObject.Deduction_10_Net_Amount__c = 190;
        paysheetObject.Deduction_10_VAT__c = 190;
        paysheetObject.Deduction_11_Net_Amount__c = 200;
        paysheetObject.Deduction_11_VAT__c = 200;
        paysheetObject.Deduction_12_Net_Amount__c = 210;
        paysheetObject.Deduction_12_VAT__c = 210;
        paysheetObject.Net_Remittance_Amount_2__c = 400;
        paysheetObject.Income_1_VAT__c = 10;
        paysheetObject.Income_1_Net_Amount__c  = 10;
        paysheetObject.Income_2_VAT__c = 20;
        paysheetObject.Income_2_Net_Amount__c  = 20;
        paysheetObject.Income_3_VAT__c = 30;
        paysheetObject.Income_3_Net_Amount__c  = 30;
        paysheetObject.Income_4_VAT__c = 40;
        paysheetObject.Income_4_Net_Amount__c  = 40;
        paysheetObject.Income_5_VAT__c = 50;
        paysheetObject.Income_5_Net_Amount__c  = 50;
        paysheetObject.Income_6_VAT__c = 60;
        paysheetObject.Income_6_Net_Amount__c  = 60;
        paysheetObject.Income_7_VAT__c = 70;
        paysheetObject.Income_7_Net_Amount__c  = 70;
        paysheetObject.Income_8_VAT__c = 80;
        paysheetObject.Income_8_Net_Amount__c  = 80;
        paysheetObject.Income_9_VAT__c = 90;
        paysheetObject.Income_9_Net_Amount__c  = 90;
        paysheetObject.Income_10_VAT__c = 100;
        paysheetObject.Income_10_Net_Amount__c  = 100;
        paysheetObject.Income_11_VAT__c = 110;
        paysheetObject.Income_11_Net_Amount__c  = 110;
        paysheetObject.Income_12_VAT__c = 120;
        paysheetObject.Income_12_Net_Amount__c  = 120;
        paysheetObject.Fee_Invoice_created__c = true;
        paysheetObject.VAT_Registered__c = true;
        paysheetObject.Client_Account__c = accountsClient.Id;
        paysheetObject.Generate_Product__c = productObject.Id;
        
        insert paysheetObject;
        
        
        // Create Client Sales Invoice Headers
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paysheetObject.Id,aedCn7__CL_Total_Net_Amount__c = 2000, aedCn7__CL_Analysis_1__c = analysisList[0].Id, aedCn7__CL_Account__c = accountsMC.Id, aedCn7__Client_Account_Lookup__c = accountsClient.Id, aedCn7__CL_Due_On__c = Date.today(), aedCn7__CL_Invoice_Date__c = Date.today(),aedCn7__CL_Analysis_2__c =analysisList2[0].Id));
        invoiceHeaders.add(new aedCn7__Client_Sales_Invoice_Header__c(Pay_Sheet__c = paysheetObject.Id, aedCn7__CL_Total_Net_Amount__c = 1000, aedCn7__CL_Analysis_1__c = analysisList[1].Id, aedCn7__CL_Account__c = accountsMC.Id, aedCn7__Client_Account_Lookup__c = accountsClient.Id, aedCn7__CL_Due_On__c = Date.today(), aedCn7__CL_Invoice_Date__c = Date.today(),aedCn7__CL_Analysis_2__c =analysisList2[1].Id));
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