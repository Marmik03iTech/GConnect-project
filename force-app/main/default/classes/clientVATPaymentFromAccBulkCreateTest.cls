@isTest
public class clientVATPaymentFromAccBulkCreateTest {
@isTest
    public static void bulkPostManualJournalTest2() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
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
        
        aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5001;
        objcoa.Name = 'Test Nominal code';
        objcoa.aed0n7__Credit__c = 200;
        objcoa.aed0n7__Nominal_Account_UID__c = 'VAT820';
        objcoa.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa;
        
        aed0n7__Financial_Year__c objFY = new aed0n7__Financial_Year__c();
        objFY.aed0n7__Company__c = objComp.id;
        objFY.aed0n7__Start_Date__c = Date.today().addDays(-15);
        objFY.aed0n7__End_Date__c = Date.today().addDays(15);   
        insert objFY;
        
        aed0n7__Period__c objPeriod  = new aed0n7__Period__c();
        objPeriod.Name = 'Test Period';
        objPeriod.aed0n7__Company__c= objComp.ID;
        objPeriod.aed0n7__Start_Date__c = Date.today();
        objPeriod.aed0n7__End_Date__c = Date.today();
        objPeriod.aed0n7__Period_Financial_Year__c = objFY.id;
        objPeriod.aed0n7__Period_Number__c = 20;
        insert objPeriod;
        
        List<aedCn7__VAT_Payment__c> mjhList = new List<aedCn7__VAT_Payment__c>();
        aedCn7__VAT_Payment__c ManualJournalHeader = new aedCn7__VAT_Payment__c();
        ManualJournalHeader.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalHeader.aedCn7__CL_Date__c = Date.today();
        ManualJournalHeader.aedCn7__CL_Posting_Status__c = 'Draft';
        ManualJournalHeader.aedCn7__Journal_Description__c = 'Test';
        mjhList.add(ManualJournalHeader);
        insert mjhList;
        
        List<aedCn7__VAT_Payment_Transactions__c> ManualJournalTransactionList = new List<aedCn7__VAT_Payment_Transactions__c>();
        aedCn7__VAT_Payment_Transactions__c ManualJournalTransaction = new aedCn7__VAT_Payment_Transactions__c();
        
        ManualJournalTransaction.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalTransaction.aedCn7__CL_Nominal_Code__c = objcoa.Id;
        ManualJournalTransaction.aedCn7__CL_Tax_Rate__c = 0;
        ManualJournalTransaction.aedCn7__VAT_Payment__c = ManualJournalHeader.Id;ManualJournalTransaction.aedCn7__CL_Tax_Payable__c = 30;
        ManualJournalTransaction.aedCn7__CL_Period__c = objPeriod.id;
        insert ManualJournalTransaction;       
        ManualJournalTransactionList.add(ManualJournalTransaction);
        String strManualJournal = JSON.serialize(ManualJournalTransactionList);
        
        aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
		objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Chart_Of_Accounts__c objcoa11 = new aed0n7__Chart_Of_Accounts__c();
		objcoa11.aed0n7__Nominal_Code__c = 4444;
		objcoa11.Name = 'Testing COA';
		objcoa11.aed0n7__Nominal_Account_UID__c = '9800';
		objcoa11.aed0n7__Company__c=objComp.id;
		objcoa11.aed0n7__Reporting_Class__c='Cash and Bank';
		objcoa11.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        objcoa11.aed0n7__Description__c = 'test11';
		insert objcoa11;

		aed0n7__Chart_Of_Accounts__c objcoa2 = new aed0n7__Chart_Of_Accounts__c();
        objcoa2.aed0n7__Nominal_Code__c = 5009;
        objcoa2.Name = 'Test COA1';
        objcoa2.aed0n7__Nominal_Account_UID__c = '9840';
        objcoa2.aed0n7__Debit__c = 50;
        objcoa2.aed0n7__Credit__c  = null;
        objcoa2.aed0n7__Company__c=objComp.id;
        objcoa2.aed0n7__Description__c = 'test11';
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5006;
        objcoa3.Name = 'Test COA2';
        objcoa3.aed0n7__Nominal_Account_UID__c = '9830';
        objcoa3.aed0n7__Debit__c = null;
        objcoa3.aed0n7__Credit__c  = 50;
        objcoa3.aed0n7__Company__c=objComp.id;
        objcoa3.aed0n7__Description__c = 'test12';
        insert objcoa3;
        
        aed0n7__Chart_Of_Accounts__c objcoa4 = new aed0n7__Chart_Of_Accounts__c();
        objcoa4.aed0n7__Nominal_Code__c = 5008;
        objcoa4.Name = 'Test COA223';
        objcoa4.aed0n7__Nominal_Account_UID__c = '9670';
        objcoa4.aed0n7__Debit__c = null;
        objcoa4.aed0n7__Credit__c  = 50;
        objcoa4.aed0n7__Company__c=objComp.id;
        objcoa4.aed0n7__Description__c = 'test1sgf2';
        insert objcoa4;
        
        List<Account> accList = new List<Account>();
        Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Nominal_Code__c =objcoa11.Id;
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
		objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aedcn7__VAT_Effective_Date__c = date.today();
        objAccount.aedcn7__VAT_Flat_Rate__c = 10;
        objAccount.aedCn7__Client_VAT_Number__c = '1234566';
        objAccount.aedCn7__VAT_Registered__c = 'VAT Registered';
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c = '123456';
        accList.add(objAccount);
        insert accList;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        insert objProduct;
        
        aed0n7__VAT__c vatObj1 = new aed0n7__VAT__c();
        vatObj1.Name = 'S1';
        vatObj1.aed0n7__Type__c = 'Sales';
        vatObj1.aed0n7__Company__c = objComp.Id;
        vatObj1.aed0n7__Description__c='S1 data';
        vatObj1.aed0n7__Category__c= 'Standard Rate';
        vatObj1.aed0n7__Additional_Category__c = 'Not Applicable';
        vatObj1.aed0n7__Active__c = true;
        insert vatObj1;
        
        List<aedCn7__Client_Sales_Invoice_Header__c> objsiHeaderList= new List<aedCn7__Client_Sales_Invoice_Header__c>();
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = accList[0].Id;
        objsiHeader.aedCn7__CL_Company__c =  objComp.Id; 
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        objsiHeader.aedCn7__CL_Amount_Due__c = 1000;
        objsiHeader.aedCn7__CL_Total_Net_Amount__c = 700;
        objsiHeader.aedCn7__Client_Account_Lookup__c =  accList[0].Id;
        objsiHeader.aedCn7__CL_Amount_Due__c = 0;
        objsiHeaderList.add(objsiHeader);
        insert objsiHeaderList;
        
        List<aedCn7__Client_Sales_Invoice_Transactions__c> objsiTransactions= new List<aedCn7__Client_Sales_Invoice_Transactions__c>();

        List<aedCn7__Client_Sales_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Sales_Invoice_Transactions__c>();
        aedCn7__Client_Sales_Invoice_Transactions__c objSITrans = new aedCn7__Client_Sales_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Sales_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa3.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = 1;
        objSITrans.aedCn7__CL_Quantity__c = 1;
        objSITrans.aedCn7__CL_Sale_VAT__c = vatObj1.Id;
        objSITrans.aedCn7__CL_Product__c = objProduct.Id;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = 2;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        objsiTransactions.add(objSITrans);
        insert objsiTransactions;
        
        Test.startTest();
        
  		ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(accList);
  		stdSetController.setSelected(accList);
        
        clientVATPaymentFromAccBulkCreate ext1 = new clientVATPaymentFromAccBulkCreate(stdSetController);
        ext1.generateKV();
        
        Test.stopTest();
        System.assertEquals(  'Test Period', objPeriod.Name);
    }
}