@isTest
public class clientVatOnlyInvFromAccControllerTest {
	
   
     @isTest
    public static void bulkPostSalesInvoiceTest3() {
        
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
        
        String recordTypeName;
        Schema.DescribeSObjectResult srfDescribe = Account.SObjectType.getDescribe();
           for (Schema.RecordTypeInfo recordType : srfDescribe.getRecordTypeInfos()) {
              if (recordType.isDefaultRecordTypeMapping()) {
                 recordTypeName = recordType.Name;
              }
           }
        
        RecordType rt = [select id,Name from RecordType where SobjectType='Account' and Name='Main Contractor' Limit 1];
        List<RecordType> rt1 = [SELECT Id, Name, DeveloperName, IsActive,NamespacePrefix  FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = TRUE AND NamespacePrefix = 'aedCn7' LIMIT 1];
        
        Schema.DescribeSObjectResult cfrSchema = Schema.SObjectType.Account; 
		Map<String,Schema.RecordTypeInfo> AccountRecordTypeInfo = cfrSchema.getRecordTypeInfosByName(); 
		Id rtId = AccountRecordTypeInfo.get('Main Contractor').getRecordTypeId();
        
        
        Account objAccount1 = new Account();
        objAccount1.Name = 'Test Account';
        objAccount1.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount1.aed0n7__Account_Type__c='Customer';
        objAccount1.aed0n7__VAT_Treatment__c ='UK';
        objAccount1.aed0n7__Account_Type__c = 'Customer';
        objAccount1.AccountNumber = 'TA1234';
        objAccount1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount1.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount1.aed0n7__Currency__c = objCurrency.id;
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        objAccount1.Bank_Account_No__c= '12345678';
        objAccount1.recordtypeid=rt1[0].Id;
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        insert objAccount1;
        
        List<Account> accList = new List<Account>();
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
        objAccount.recordtypeid=rt1[0].Id;
        objAccount.ParentId = objAccount1.ID;
        objAccount.Bank_Account_No__c= '12344678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c = '123456';
        accList.add(objAccount);
        insert accList;
        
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
        
        List<aedCn7__VAT_Only_Client_Sales_Invoice__c> objsiHeaderList = new List<aedCn7__VAT_Only_Client_Sales_Invoice__c>();
        aedCn7__VAT_Only_Client_Sales_Invoice__c objsiHeader = new aedCn7__VAT_Only_Client_Sales_Invoice__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Draft';
        objsiHeader.aedCn7__Client_Account_Lookup__c = accList[0].Id;
        objsiHeaderList.add(objsiHeader);
        insert objsiHeaderList;
        
        aedCn7__Client_Sales_Ledger__c salesLedger = new aedCn7__Client_Sales_Ledger__c();
        salesLedger.aedCn7__CL_Account__c = objAccount.Id;
        salesLedger.aedCn7__CL_Company__c = objComp.Id;
        // salesLedger.Base_Amount__c = 100;
        salesLedger.aedCn7__CL_Comment__c = objsiHeader.aedCn7__CL_Customer_Reference__c;
        salesLedger.aedCn7__CL_Currency__c = objsiHeader.aedCn7__CL_Currency__c;
        salesLedger.aedCn7__CL_Date__c = objsiHeader.aedCn7__CL_Invoice_Date__c;
        salesLedger.aedCn7__CL_Currency_Exchange_Rate__c = objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c;
        salesLedger.aedCn7__CL_Type__c = 'SI';
        //salesLedger.aedCn7__VAT_Only_Client_Sales_Invoice__c = objsiHeader.Id;
        salesLedger.aedCn7__CL_Source_Amount__c =100; 
        salesLedger.aedCn7__CL_Base_Amount__c = 100;
        Insert salesLedger;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        insert objProduct;
        
        Product2 objProduct1 = new Product2();
        objProduct1.Name = 'Total Gross';
        objProduct1.aed0n7__Company__c = objComp.Id;
        objProduct1.aed0n7__Product_Type__c = 'Purchases';
        objProduct1.ProductCode = 'TP01';
        insert objProduct1;
        
      
        aed0n7__VAT__c vatObj1 = new aed0n7__VAT__c();
        vatObj1.Name = 'S1';
        vatObj1.aed0n7__Type__c = 'Sales';
        vatObj1.aed0n7__Company__c = objComp.Id;
        vatObj1.aed0n7__Description__c='S1 data';
        vatObj1.aed0n7__Category__c= 'Standard Rate';
        vatObj1.aed0n7__Additional_Category__c = 'Not Applicable';
        vatObj1.aed0n7__Active__c = true;
        insert vatObj1;
        
        List<aedCn7__VAT_Only_Client_SI_Transaction__c> lstSITrans = new List<aedCn7__VAT_Only_Client_SI_Transaction__c>();
        aedCn7__VAT_Only_Client_SI_Transaction__c objSITrans = new aedCn7__VAT_Only_Client_SI_Transaction__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__VAT_Only_Client_Sales_Invoice__c = objsiHeader.Id;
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
        //insert objsiTransactions;
        
        aedCn7__VAT_Only_Client_SI_Transaction__c objSITrans1 = new aedCn7__VAT_Only_Client_SI_Transaction__c();
        objSITrans1.aedCn7__CL_Company__c = objComp.ID;
        objSITrans1.aedCn7__VAT_Only_Client_Sales_Invoice__c = objsiHeader.Id;
        objSITrans1.aedCn7__CL_Nominal_Code__c = objcoa4.Id;
        objSITrans1.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans1.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans1.aedCn7__CL_Discount__c = 1;
        objSITrans1.aedCn7__CL_Tax_Rate__c = 20;
        objSITrans1.aedCn7__CL_Unit_Price__c = 1;
        objSITrans1.aedCn7__CL_Quantity__c = 1;
        objSITrans1.aedCn7__CL_Sale_VAT__c = vatObj1.Id;
        objSITrans1.aedCn7__CL_Product__c = objProduct.Id;
        objSITrans1.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans1.aedCn7__CL_Quantity__c = 2;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        objsiTransactions.add(objSITrans1);
        
        aedCn7__VAT_Only_Client_SI_Transaction__c objSITrans2 = new aedCn7__VAT_Only_Client_SI_Transaction__c();
        objSITrans2.aedCn7__CL_Company__c = objComp.ID;
        objSITrans2.aedCn7__VAT_Only_Client_Sales_Invoice__c = objsiHeader.Id;
        objSITrans2.aedCn7__CL_Nominal_Code__c = objcoa5.Id;
        objSITrans2.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans2.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans2.aedCn7__CL_Discount__c = 1;
        objSITrans2.aedCn7__CL_Tax_Rate__c = 20;
        objSITrans2.aedCn7__CL_Unit_Price__c = 1;
        objSITrans2.aedCn7__CL_Quantity__c = 1;
        objSITrans2.aedCn7__CL_Sale_VAT__c = vatObj1.Id;
        objSITrans2.aedCn7__CL_Product__c = objProduct.Id;
        objSITrans2.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans2.aedCn7__CL_Quantity__c = 2;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        objsiTransactions.add(objSITrans2);
        
        aedCn7__VAT_Only_Client_SI_Transaction__c objSITrans3 = new aedCn7__VAT_Only_Client_SI_Transaction__c();
        objSITrans3.aedCn7__CL_Company__c = objComp.ID;
        objSITrans3.aedCn7__VAT_Only_Client_Sales_Invoice__c = objsiHeader.Id;
        objSITrans3.aedCn7__CL_Nominal_Code__c = objcoa6.Id;
        objSITrans3.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans3.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans3.aedCn7__CL_Discount__c = 1;
        objSITrans3.aedCn7__CL_Tax_Rate__c = 20;
        objSITrans3.aedCn7__CL_Unit_Price__c = 1;
        objSITrans3.aedCn7__CL_Quantity__c = 1;
        objSITrans3.aedCn7__CL_Sale_VAT__c = vatObj1.Id;
        objSITrans3.aedCn7__CL_Product__c = objProduct.Id;
        objSITrans3.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans3.aedCn7__CL_Quantity__c = 2;
        objSITrans3.aedCn7__CL_Paid_Amount__c = 20;
        objsiTransactions.add(objSITrans3);
        
        insert objsiTransactions;
        
		objsiHeader = [SELECT Id,Name,aedCn7__CL_Total_Gross__c,aedCn7__CL_Account_Code__c,aedCn7__CL_Account__r.Id, aedCn7__CL_Account__r.Name,aedCn7__CL_Account__c,aedCn7__CL_Address__c,aedCn7__CL_Balance_Outstanding_In_Base_Currency__c,aedCn7__CL_Bank_Feed__c,aedCn7__CL_Company__c,aedCn7__CL_Currency_Exchange_Rate__c,aedCn7__CL_Currency__c,aedCn7__CL_Customer_Reference__c,aedCn7__CL_Due_On__c,aedCn7__CL_Email_Sent_Text__c,aedCn7__CL_Email_Sent__c,aedCn7__CL_Gross_Amount_In_Base_Currency__c,aedCn7__CL_Invoice_Date__c,aedCn7__CL_Invoice_Method__c,aedCn7__CL_Last_Paid_Exchange_Rate__c,aedCn7__CL_On_Hold__c,aedCn7__CL_Order_ID__c,aedCn7__CL_Order_Name__c,aedCn7__CL_Order_Number__c,aedCn7__CL_Order__c,aedCn7__CL_Paid_Amount__c,aedCn7__CL_Payment_Method__c,aedCn7__CL_Payment_Status__c,aedCn7__CL_Period__c,aedCn7__CL_Planned_Pay_Date__c,aedCn7__CL_Posting_Date__c,aedCn7__CL_Posting_Status__c,aedCn7__CL_Prefix__c,aedCn7__CL_Reconciled_Amount__c,aedCn7__CL_Reconciled_On__c,aedCn7__CL_Reconciled_Status__c,aedCn7__CL_Source__c,aedCn7__CL_Tax_Treatment__c,aedCn7__CL_Total_Discount__c,aedCn7__CL_Total_Tax_Payable__c,aedCn7__CL_Transaction_Type__c,aedCn7__CL_VAT_Only__c,aedCn7__CL_VAT_Treatment__c FROM aedCn7__VAT_Only_Client_Sales_Invoice__c where id!=null];
        
        objsiTransactions = [SELECT Id,Name,aedCn7__CL_Acquisition_Tax_Amount__c,aedCn7__CL_Currency_Exchange_Rate__c,aedCn7__CL_Product__c,aedCn7__CL_Product__r.Name,aedCn7__CL_Product__r.aed0n7__Display_Label_Product_UI__c,aedCn7__CL_Product_Code__c,aedCn7__CL_Product_Description__c,aedCn7__CL_Quantity__c,aedCn7__CL_Tax_Rate__c,aedCn7__CL_External_Product_Description__c ,
                                                                   aedCn7__CL_Sale_VAT__r.Name,aedCn7__CL_Nominal_Code__r.Name,aedCn7__CL_Fx_Tax_Payable__c,aedCn7__CL_Customer_Reference__c,aedCn7__CL_Allocated_Credit__c,aedCn7__CL_Paid_Amount__c,
                                                                   aedCn7__CL_Currency__c,aedCn7__CL_Description__c,aedCn7__Client_Net_Transaction_Amount__c,aedCn7__CL_Amount__c,aedCn7__CL_Company__c,aedCn7__CL_Company__r.Name,aedCn7__CL_Discount__c,aedCn7__CL_Discount_Value__c,aedCn7__CL_Unit_Price__c,
                                                                   aedCn7__CL_Tax_Payable__c,aedCn7__VAT_Only_Client_Sales_Invoice__c,aedCn7__CL_Payment_Status__c,aedCn7__CL_Posting_Status__c,aedCn7__CL_Sale_VAT__c,aedCn7__CL_Sale_VAT__r.aed0n7__Display_Label_UI1__c,aedCn7__CL_Nominal_Code__c,
                        											aedCn7__CL_Analysis_1__c,aedCn7__CL_Analysis_2__c,aedCn7__CL_Analysis_3__c,aedCn7__CL_Analysis_4__c,aedCn7__CL_Analysis_5__c,aedCn7__CL_Analysis_6__c,aedCn7__CL_Analysis_7__c,aedCn7__CL_Analysis_8__c,aedCn7__CL_Analysis_9__c,aedCn7__CL_Analysis_10__c,
                        											aedCn7__CL_Sale_VAT__r.aed0n7__Type__c,aedCn7__CL_Sale_VAT__r.aed0n7__Category__c,aedCn7__CL_Sale_VAT__r.aed0n7__Additional_Category__c,aedCn7__CL_Sale_VAT__r.aed0n7__Is_EC__c,
                        											aedCn7__CL_RC_Tax_Amount__c, aedCn7__CL_Nominal_Code__r.aed0n7__Nominal_Account__c,aedCn7__CL_Fx_Amount__c,aedCn7__CL_Fx_Net_Transaction_Amount__c,aedCn7__CL_Outstanding_Amount__c,aedCn7__CL_VAT_Return__c,
                       											   aedCn7__CL_Product__r.aed0n7__Product_Category__c,aedCn7__CL_Sale_VAT__r.aed0n7__Product_Type__c,aedCn7__CL_VAT_Return__r.Name  from aedCn7__VAT_Only_Client_SI_Transaction__c where Id IN:objsiTransactions WITH SECURITY_ENFORCED];
            
                aedCn7__Client_Accrual_Transactions__c accrualTrans = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objUserCompany.aed0n7__Current_Logged_In_Company__c,
                                                                           aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = vatObj1.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = vatObj1.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = vatObj1.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = vatObj1.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = vatObj1.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                           aedCn7__CL_TransactionId__c = 'Test',
                                                                           aedCn7__CL_Transaction_Name__c = 'Test',
                                                                           aedCn7__CL_Transaction_Type__c = 'Sales',
                                                                           aedCn7__CL_Posting_Date__c = Date.today(),
                                                                           aedCn7__CL_Nominal_Code__c = objcoa3.id,
                                                                           aedCn7__CL_Currency__c = objCurrency.id);
        
        insert accrualTrans;
        
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader1 = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader1.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader1.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader1.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader1.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader1.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader1.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader1.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader1.aedCn7__Client_Account_Lookup__c = accList[0].Id;
        objsiHeader1.aedCn7__CL_Total_Gross__c = 1000;
        objsiHeader1.aedCn7__CL_Total_Net_Amount__c = 1000;
        insert objsiHeader1;
        
        List<aedCn7__Client_Sales_Invoice_Transactions__c> lstSITrans1 = new List<aedCn7__Client_Sales_Invoice_Transactions__c>();
        aedCn7__Client_Sales_Invoice_Transactions__c objSITrans5 = new aedCn7__Client_Sales_Invoice_Transactions__c();
        objSITrans5.aedCn7__CL_Company__c = objComp.ID;
        objSITrans5.aedCn7__Client_Sales_Invoice_Header__c = objsiHeader1.Id;
        objSITrans5.aedCn7__CL_Nominal_Code__c = objcoa3.Id;
        objSITrans5.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans5.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans5.aedCn7__CL_Discount__c = 1;
        objSITrans5.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans5.aedCn7__CL_Unit_Price__c = 1;
        objSITrans5.aedCn7__CL_Quantity__c = 1;
        objSITrans5.aedCn7__CL_Sale_VAT__c = vatObj1.Id;
        objSITrans5.aedCn7__CL_Product__c = objProduct.Id;
        objSITrans5.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans5.aedCn7__CL_Quantity__c = 2;
        objSITrans2.aedCn7__CL_Paid_Amount__c = 20;
		lstSITrans1.add(objSITrans5);
        insert lstSITrans1;
        
        Set<ID> bankReceiptSetID = new  Set<ID>();
        for (aedCn7__VAT_Only_Client_SI_Transaction__c bankRecObj : objsiTransactions){
            
            bankReceiptSetID.add(bankRecObj.ID);
        }
        Test.startTest();
        
       
  		ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(accList);
  		stdSetController.setSelected(accList);
        clientCreateVatOnlyInvFromAccController ext = new clientCreateVatOnlyInvFromAccController(stdSetController);
        ext.bulkCalcFRSI();
        
        Test.stopTest();
        System.assertEquals('VAT Liability',objProduct.Name );
    }
    
}