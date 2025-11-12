@isTest
private class clientVatOnlyInvoiceAccControllerTest {
    
    @testSetup
    static void setupTestData() {
        List<Account> accList = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            Account acc = new Account(
                Name = 'Test Account ' + i,
                aedCn7__VAT_Effective_Date__c = Date.today().addYears(-1),
                aedCn7__VAT_Registered__c = 'VAT Registered',Bank_Account_No__c = '12345678',
        	Emergency_Contract_Telephone_Number__c = '01234567891',
        	Sort_Code__c = '123456'
            );
            accList.add(acc);
        }
        insert accList;
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Company__c objComp1 = new aed0n7__Company__c();
        objComp1.Name = 'Test Comp1';
        objComp1.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp1.Financial_Year__c = '2019';
        objComp1.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp1;
        
        aed0n7__Company__c objComp2 = new aed0n7__Company__c();
        objComp2.Name = 'Test Comp2';
        objComp2.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp2.Financial_Year__c = '2019';
        objComp2.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp2;
        
        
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
        objUserCompany.aed0n7__Current_Logged_In_Company__c = objComp.Id;
        insert objUserCompany;
        
        
        List<aed0n7__Chart_Of_Accounts__c> objcoaList = new List<aed0n7__Chart_Of_Accounts__c>();
        aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = '9810';
        objcoa.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa;
        
        aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Chart_Of_Accounts__c objcoa11 = new aed0n7__Chart_Of_Accounts__c();
        objcoa11.aed0n7__Nominal_Code__c = 4444;
        objcoa11.Name = 'Testing COA';
        objcoa11.aed0n7__Nominal_Account_UID__c = 'ABC101';
        objcoa11.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        objcoa11.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa11.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        objcoa11.aed0n7__Description__c = 'test';
        insert objcoa11;
        
        Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Currency__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.Bank_Account_No__c = '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c = '01234567891';
        objAccount.Sort_Code__c = '123456';
        insert objAccount;
        
        
        List<aedCn7__VAT_Only_Client_SI_Transaction__c> objsiTransactions= new List<aedCn7__VAT_Only_Client_SI_Transaction__c>();
        
        List<aedCn7__VAT_Only_Client_SI_Transaction__c> objremoveSiTransactions = new List<aedCn7__VAT_Only_Client_SI_Transaction__c>();
        
        aed0n7__Chart_Of_Accounts__c objcoa2 = new aed0n7__Chart_Of_Accounts__c();
        objcoa2.aed0n7__Nominal_Code__c = 5002;
        objcoa2.Name = 'Test COA1';
        objcoa2.aed0n7__Nominal_Account_UID__c = '9840';
        objcoa2.aed0n7__Debit__c = 50;
        objcoa2.aed0n7__Credit__c  = null;
        objcoa2.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        objcoa2.aed0n7__Description__c = 'test11';
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5003;
        objcoa3.Name = 'Test COA2';
        objcoa3.aed0n7__Nominal_Account_UID__c = '9670';
        objcoa3.aed0n7__Debit__c = null;
        objcoa3.aed0n7__Credit__c  = 50;
        objcoa3.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        objcoa3.aed0n7__Description__c = 'test12';
        insert objcoa3;
        
        aed0n7__Chart_Of_Accounts__c objcoa4 = new aed0n7__Chart_Of_Accounts__c();
        objcoa4.aed0n7__Nominal_Code__c = 5013;
        objcoa4.Name = 'Test COA212';
        objcoa4.aed0n7__Nominal_Account_UID__c = '9600';
        objcoa4.aed0n7__Debit__c = null;
        objcoa4.aed0n7__Credit__c  = 50;
        objcoa4.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        objcoa4.aed0n7__Description__c = 'test1212';
        insert objcoa4;
        
        aed0n7__Chart_Of_Accounts__c objcoa5 = new aed0n7__Chart_Of_Accounts__c();
        objcoa5.aed0n7__Nominal_Code__c = 5032;
        objcoa5.Name = 'Test COA2ad';
        objcoa5.aed0n7__Nominal_Account_UID__c = '9700';
        objcoa5.aed0n7__Debit__c = null;
        objcoa5.aed0n7__Credit__c  = 50;
        objcoa5.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        objcoa5.aed0n7__Description__c = 'test12gsd';
        insert objcoa5;
        
        aed0n7__Chart_Of_Accounts__c objcoa6 = new aed0n7__Chart_Of_Accounts__c();
        objcoa6.aed0n7__Nominal_Code__c = 5303;
        objcoa6.Name = 'Test COA2sf';
        objcoa6.aed0n7__Nominal_Account_UID__c = '9750';
        objcoa6.aed0n7__Debit__c = null;
        objcoa6.aed0n7__Credit__c  = 50;
        objcoa6.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        objcoa6.aed0n7__Description__c = 'test12as';
        insert objcoa6;
        
        aed0n7__Financial_Year__c objFY = new aed0n7__Financial_Year__c();
        objFY.aed0n7__Company__c = objComp.id;
        objFY.aed0n7__Start_Date__c = Date.today().addDays(-15);
        objFY.aed0n7__End_Date__c = Date.today().addDays(15);   
        insert objFY;
        
        aed0n7__Period__c objPeriod  = new aed0n7__Period__c();
        objPeriod.Name = 'Test Period';
        objPeriod.aed0n7__Company__c= objComp.ID;
        objPeriod.aed0n7__Start_Date__c = Date.today().addDays(-1);
        objPeriod.aed0n7__End_Date__c = Date.today().addDays(1);
        objPeriod.aed0n7__Period_Financial_Year__c = objFY.id;
        objPeriod.aed0n7__Period_Number__c = 20;
        insert objPeriod;
        
        aed0n7__Ledger_Entry__c objleDebitAR = new aed0n7__Ledger_Entry__c();
        objleDebitAR.aed0n7__Account_Name__c ='Test LedgerEntry';
        objleDebitAR.aed0n7__Company__c = objComp.ID;
        objleDebitAR.aed0n7__Debit__c = 10000;
        objleDebitAR.aed0n7__Credit__c = 0;
        insert objleDebitAR;
        
        List<aedCn7__VAT_Only_Client_Sales_Invoice__c> siList = new List<aedCn7__VAT_Only_Client_Sales_Invoice__c>();
        aedCn7__VAT_Only_Client_Sales_Invoice__c objsiHeader = new aedCn7__VAT_Only_Client_Sales_Invoice__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        siList.add(objsiHeader);
        
        aedCn7__VAT_Only_Client_Sales_Invoice__c objsiHeader1 = new aedCn7__VAT_Only_Client_Sales_Invoice__c();
        objsiHeader1.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader1.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader1.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader1.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader1.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader1.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader1.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader1.aedCn7__Client_Account_Lookup__c = objAccount.Id;
        objsiHeader1.aedCn7__CL_Total_Gross__c = 1000;
        siList.add(objsiHeader1);
        
        insert siList;
    }
	
    
   /* @isTest
    static void testConstructor() {
        List<aedCn7__VAT_Only_Client_Sales_Invoice__c> selectedAccounts = [SELECT Id FROM aedCn7__VAT_Only_Client_Sales_Invoice__c LIMIT 1];
        // Creating a StandardSetController
        ApexPages.StandardSetController stdCtrl = new ApexPages.StandardSetController(selectedAccounts);
        // **Explicitly setting selected records**
        stdCtrl.setSelected(selectedAccounts);
        // Instantiate controller
        Test.startTest();
        clientVatOnlyInvoiceAccountController controller = new clientVatOnlyInvoiceAccountController(stdCtrl);
        Test.stopTest();
		// Assertions
        System.assertEquals(1, controller.invoicesCount, 'Invoices count should match selected accounts');
    }*/
    @isTest
    static void testConstructor() {
       
        List<Account> selectedAccounts = [SELECT Id, Name FROM Account LIMIT 1];
        
        ApexPages.StandardSetController stdCtrl = new ApexPages.StandardSetController(selectedAccounts);
        stdCtrl.setSelected(selectedAccounts);
        
        Test.startTest();
        clientVatOnlyInvoiceAccountController controller = new clientVatOnlyInvoiceAccountController(stdCtrl);
        Test.stopTest();
        
        System.assertEquals(1, controller.invoicesCount, 'Invoices count should match selected accounts');
    }
    @isTest
    static void testBulkCalcFRSI() {
        
        List<Account> selectedAccounts = [SELECT Id, Name FROM Account LIMIT 1];
        
        ApexPages.StandardSetController stdCtrl = new ApexPages.StandardSetController(selectedAccounts);
        stdCtrl.setSelected(selectedAccounts);
        
        clientVatOnlyInvoiceAccountController controller = new clientVatOnlyInvoiceAccountController(stdCtrl);
        
        Test.startTest();
      
        String result = controller.bulkCalcFRSI();
        Test.stopTest();
        System.assertEquals(false, clientVatOnlyInvoiceAccountController.isErrorReturn, 'Error flag should remain false by default');
    }

}