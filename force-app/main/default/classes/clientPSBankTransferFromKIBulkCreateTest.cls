@isTest
public class clientPSBankTransferFromKIBulkCreateTest {
	@isTest
    public static void bulkPostManualJournalTest2() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        
        aed0n7__Chart_Of_Accounts__c objcoa1 = new aed0n7__Chart_Of_Accounts__c();
        objcoa1.aed0n7__Nominal_Code__c = 2334;
        objcoa1.Name = 'Test Nominal code ab';
        objcoa1.aed0n7__Credit__c = 23;
        objcoa1.aed0n7__Nominal_Account_UID__c = '7600';
        objcoa1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa1;
        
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
        
        List<aedCn7__Client_Bank_Transfer__c> mjhList = new List<aedCn7__Client_Bank_Transfer__c>();
        aedCn7__Client_Bank_Transfer__c ManualJournalHeader = new aedCn7__Client_Bank_Transfer__c();
        ManualJournalHeader.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalHeader.aedCn7__CL_Date__c = Date.today();
        ManualJournalHeader.aedCn7__CL_Posting_Status__c = 'Draft';
        ManualJournalHeader.aedCn7__Journal_Description__c = 'Test';
        mjhList.add(ManualJournalHeader);
        insert mjhList;
        
        List<aedCn7__Client_Bank_Transfer_Transactions__c> ManualJournalTransactionList = new List<aedCn7__Client_Bank_Transfer_Transactions__c>();
        aedCn7__Client_Bank_Transfer_Transactions__c ManualJournalTransaction = new aedCn7__Client_Bank_Transfer_Transactions__c();
        
        ManualJournalTransaction.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalTransaction.aedCn7__CL_Nominal_Code__c = objcoa.Id;
        ManualJournalTransaction.aedCn7__CL_Tax_Rate__c = 0;
        ManualJournalTransaction.aedCn7__Client_Bank_Transfer__c = ManualJournalHeader.Id;ManualJournalTransaction.aedCn7__CL_Tax_Payable__c = 30;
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
        objcoa2.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa2.aed0n7__Debit__c = 50;
        objcoa2.aed0n7__Credit__c  = null;
        objcoa2.aed0n7__Company__c=objComp.id;
        objcoa2.aed0n7__Description__c = 'test11';
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5006;
        objcoa3.Name = 'Test COA2';
        objcoa3.aed0n7__Nominal_Account_UID__c = '8110';
        objcoa3.aed0n7__Debit__c = null;
        objcoa3.aed0n7__Credit__c  = 50;
        objcoa3.aed0n7__Company__c=objComp.id;
        objcoa3.aed0n7__Description__c = 'test12';
        insert objcoa3;
        
        aed0n7__Chart_Of_Accounts__c objcoa4 = new aed0n7__Chart_Of_Accounts__c();
        objcoa4.aed0n7__Nominal_Code__c = 5008;
        objcoa4.Name = 'Test COA223';
        objcoa4.aed0n7__Nominal_Account_UID__c = '7601';
        objcoa4.aed0n7__Debit__c = null;
        objcoa4.aed0n7__Credit__c  = 50;
        objcoa4.aed0n7__Company__c=objComp.id;
        objcoa4.aed0n7__Description__c = 'test1sgf2';
        insert objcoa4;
        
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
        
        Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Tax_Treatment__c =objTaxTreatment.Id;
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Currency__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c = '123456';
        objAccount.recordtypeid=AccountRecordTypeInfo.get('Main Contractor').getRecordTypeId();
        insert objAccount;
        
        Account objAccount1 = new Account();
        objAccount1.Name = 'Test Account';
        objAccount1.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount1.aed0n7__Account_Type__c='Customer';
        objAccount1.aed0n7__VAT_Treatment__c ='UK';
        objAccount1.aed0n7__Tax_Treatment__c =objTaxTreatment.Id;
        objAccount1.aed0n7__Account_Type__c = 'Customer';
        objAccount1.AccountNumber = 'TA1234';
        objAccount1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount1.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount1.aed0n7__Currency__c = objCurrency.id;
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        objAccount1.aedCn7__Client_VAT_Number__c = '123456';
        objAccount1.aedCn7__VAT_Registered__c = 'VAT Registered';
        objAccount1.Bank_Account_No__c= '12345678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        objAccount1.recordtypeid=rt1[0].Id;
        objAccount1.aedCn7__Client_VAT_Number__c= '123456789';
        insert objAccount1;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = true;
        insert objProduct;
        
        Product2 objProduct1 = new Product2();
        objProduct1.Name = 'VAT Liability';
        objProduct1.aed0n7__Company__c = objComp.Id;
        objProduct1.aed0n7__Product_Type__c = 'Purchases';
        objProduct1.ProductCode = 'TP01';
        objProduct1.aed0n7__Purchase_Account1__c = objcoa.Id;
        insert objProduct1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Generate_Product__c = objProduct.Id;
        paysheetObj.Generate_Product_Quantity__c = 1;
        paysheetObj.Generate_Product_Price__c = 100;
        paysheetObj.Income_1__c = objProduct.Id;
        paysheetObj.Income_1_Quantity__c = 1;
        paysheetObj.Income_1_Price__c = 100;
        paysheetObj.Income_1_VAT__c = 10;
        paysheetObj.Income_2__c = objProduct.Id;
        paysheetObj.Income_2_Quantity__c = 1;
        paysheetObj.Income_2_Price__c = 100;
        paysheetObj.Income_3__c = objProduct.Id;
        paysheetObj.Income_3_Quantity__c = 1;
        paysheetObj.Income_3_Price__c = 100;
        paysheetObj.Income_4__c = objProduct.Id;
        paysheetObj.Income_4_Quantity__c = 1;
        paysheetObj.Income_4_Price__c = 100;
        paysheetObj.Income_5__c = objProduct.Id;
        paysheetObj.Income_5_Quantity__c = 1;
        paysheetObj.Income_5_Price__c = 100;
        paysheetObj.Income_6__c = objProduct.Id;
        paysheetObj.Income_6_Quantity__c = 1;
        paysheetObj.Income_6_Price__c = 100;
        paysheetObj.Income_7__c = objProduct.Id;
        paysheetObj.Income_7_Quantity__c = 1;
        paysheetObj.Income_7_Price__c = 100;
        paysheetObj.Income_8__c = objProduct.Id;
        paysheetObj.Income_8_Quantity__c = 1;
        paysheetObj.Income_8_Price__c = 100;
        paysheetObj.Income_9__c = objProduct.Id;
        paysheetObj.Income_9_Quantity__c = 1;
        paysheetObj.Income_9_Price__c = 100;
        paysheetObj.Income_10__c = objProduct.Id;
        paysheetObj.Income_10_Quantity__c = 1;
        paysheetObj.Income_10_Price__c = 100;
        paysheetObj.Income_11__c = objProduct.Id;
        paysheetObj.Income_11_Quantity__c = 1;
        paysheetObj.Income_11_Price__c = 100;
        paysheetObj.Income_12__c = objProduct.Id;
        paysheetObj.Income_12_Quantity__c = 1;
        paysheetObj.Income_12_Price__c = 100;
        paysheetObj.Income_1_Net_Amount__c = 100;
        paysheetObj.Income_2_Net_Amount__c = 100;
        paysheetObj.Income_3_Net_Amount__c = 100;
        paysheetObj.Income_4_Net_Amount__c = 100;
        paysheetObj.Income_5_Net_Amount__c = 100;
        paysheetObj.Income_6_Net_Amount__c = 100;
        paysheetObj.Income_7_Net_Amount__c = 100;
        paysheetObj.Deduction_1_Net_Amount__c = 0; 
        paysheetObj.Deduction_2_Net_Amount__c = 0; 
        paysheetObj.Deduction_3_Net_Amount__c = 0;  
        paysheetObj.Deduction_4_Net_Amount__c = 0; 
        paysheetObj.Deduction_5_Net_Amount__c = 0;  
        paysheetObj.Deduction_6_Net_Amount__c = 0; 
        paysheetObj.Deduction_7_Net_Amount__c = 0; 
        paysheetObj.Deduction_8_Net_Amount__c = 0; 
        paysheetObj.Deduction_9_Net_Amount__c = 0; 
        paysheetObj.Deduction_10_Net_Amount__c = 0; 
        paysheetObj.Deduction_11_Net_Amount__c = 0; 
        paysheetObj.Deduction_12_Net_Amount__c = 0; 
        paysheetObj.Generate_Product_Gross_Amount__c = 1; 
        //paysheetObj.G_Number__c = acc.Generate_ID__c;
        paysheetObj.G_Number__c = objAccount.Generate_ID_Prod__c;
        //paysheetList.add(paysheetObj);
        insert paysheetObj;
        
        List<aedCn7__Client_Sales_Invoice_Header__c> objsiHeaderList= new List<aedCn7__Client_Sales_Invoice_Header__c>();
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objComp.Id; 
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        objsiHeader.aedCn7__CL_Amount_Due__c = 1000;
        objsiHeader.aedCn7__CL_Total_Net_Amount__c = 700;
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount1.Id;
        objsiHeader.Pay_Sheet__c = paysheetObj.ID;
        objsiHeaderList.add(objsiHeader);
        insert objsiHeaderList;
        
        Test.startTest();
        
  		ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(objsiHeaderList);
  		stdSetController.setSelected(objsiHeaderList);
        clientPSBankTransferFromKIBulkCreate ext1 = new clientPSBankTransferFromKIBulkCreate(stdSetController);
        ext1.siList = objsiHeaderList; 
        ext1.selectedDate = date.today(); 
        ext1.selectedPicklistValue = objcoa.Id;
        ext1.selectedJournalDescription = 'test';
        ext1.generateKT();
        
        ext1.getItems();
        clientPSDuplicateBankTransferFromKIBatch batchJob = new clientPSDuplicateBankTransferFromKIBatch(objsiHeaderList,date.today(),objcoa11.Id,'b');
        Database.executeBatch(batchJob, 1);
            
        
        Test.stopTest();
        System.assertEquals(  'Test Period', objPeriod.Name);
    }
    
    @isTest
    public static void bulkPostManualJournalTest22() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        
        List<aedCn7__Client_Bank_Transfer__c> mjhList = new List<aedCn7__Client_Bank_Transfer__c>();
        aedCn7__Client_Bank_Transfer__c ManualJournalHeader = new aedCn7__Client_Bank_Transfer__c();
        ManualJournalHeader.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalHeader.aedCn7__CL_Date__c = Date.today();
        ManualJournalHeader.aedCn7__CL_Posting_Status__c = 'Draft';
        ManualJournalHeader.aedCn7__Journal_Description__c = 'Test';
        mjhList.add(ManualJournalHeader);
        insert mjhList;
        
        List<aedCn7__Client_Bank_Transfer_Transactions__c> ManualJournalTransactionList = new List<aedCn7__Client_Bank_Transfer_Transactions__c>();
        aedCn7__Client_Bank_Transfer_Transactions__c ManualJournalTransaction = new aedCn7__Client_Bank_Transfer_Transactions__c();
        
        ManualJournalTransaction.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalTransaction.aedCn7__CL_Nominal_Code__c = objcoa.Id;
        ManualJournalTransaction.aedCn7__CL_Tax_Rate__c = 0;
        ManualJournalTransaction.aedCn7__Client_Bank_Transfer__c = ManualJournalHeader.Id;ManualJournalTransaction.aedCn7__CL_Tax_Payable__c = 30;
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
        objcoa2.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa2.aed0n7__Debit__c = 50;
        objcoa2.aed0n7__Credit__c  = null;
        objcoa2.aed0n7__Company__c=objComp.id;
        objcoa2.aed0n7__Description__c = 'test11';
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5006;
        objcoa3.Name = 'Test COA2';
        objcoa3.aed0n7__Nominal_Account_UID__c = '8110';
        objcoa3.aed0n7__Debit__c = null;
        objcoa3.aed0n7__Credit__c  = 50;
        objcoa3.aed0n7__Company__c=objComp.id;
        objcoa3.aed0n7__Description__c = 'test12';
        insert objcoa3;
        
        aed0n7__Chart_Of_Accounts__c objcoa4 = new aed0n7__Chart_Of_Accounts__c();
        objcoa4.aed0n7__Nominal_Code__c = 5008;
        objcoa4.Name = 'Test COA223';
        objcoa4.aed0n7__Nominal_Account_UID__c = '7601';
        objcoa4.aed0n7__Debit__c = null;
        objcoa4.aed0n7__Credit__c  = 50;
        objcoa4.aed0n7__Company__c=objComp.id;
        objcoa4.aed0n7__Description__c = 'test1sgf2';
        insert objcoa4;
        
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
        
        Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Tax_Treatment__c =objTaxTreatment.Id;
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Currency__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c = '123456';
        objAccount.recordtypeid=AccountRecordTypeInfo.get('Main Contractor').getRecordTypeId();
        insert objAccount;
        
        Account objAccount1 = new Account();
        objAccount1.Name = 'Test Account';
        objAccount1.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount1.aed0n7__Account_Type__c='Customer';
        objAccount1.aed0n7__VAT_Treatment__c ='UK';
        objAccount1.aed0n7__Tax_Treatment__c =objTaxTreatment.Id;
        objAccount1.aed0n7__Account_Type__c = 'Customer';
        objAccount1.AccountNumber = 'TA1234';
        objAccount1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount1.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount1.aed0n7__Currency__c = objCurrency.id;
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        objAccount1.aedCn7__Client_VAT_Number__c = '123456';
        objAccount1.aedCn7__VAT_Registered__c = 'VAT Registered';
        objAccount1.Bank_Account_No__c= '12552678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        objAccount1.recordtypeid=rt1[0].Id;
        objAccount1.aedCn7__Client_VAT_Number__c= '123456789';
        insert objAccount1;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = true;
        insert objProduct;
        
        Product2 objProduct1 = new Product2();
        objProduct1.Name = 'VAT Liability';
        objProduct1.aed0n7__Company__c = objComp.Id;
        objProduct1.aed0n7__Product_Type__c = 'Purchases';
        objProduct1.ProductCode = 'TP01';
        objProduct1.aed0n7__Purchase_Account1__c = objcoa.Id;
        insert objProduct1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Generate_Product__c = objProduct.Id;
        paysheetObj.Generate_Product_Quantity__c = 1;
        paysheetObj.Generate_Product_Price__c = 100;
        paysheetObj.Income_1__c = objProduct.Id;
        paysheetObj.Income_1_Quantity__c = 1;
        paysheetObj.Income_1_Price__c = 100;
        paysheetObj.Income_1_VAT__c = 10;
        paysheetObj.Income_2__c = objProduct.Id;
        paysheetObj.Income_2_Quantity__c = 1;
        paysheetObj.Income_2_Price__c = 100;
        paysheetObj.Income_3__c = objProduct.Id;
        paysheetObj.Income_3_Quantity__c = 1;
        paysheetObj.Income_3_Price__c = 100;
        paysheetObj.Income_4__c = objProduct.Id;
        paysheetObj.Income_4_Quantity__c = 1;
        paysheetObj.Income_4_Price__c = 100;
        paysheetObj.Income_5__c = objProduct.Id;
        paysheetObj.Income_5_Quantity__c = 1;
        paysheetObj.Income_5_Price__c = 100;
        paysheetObj.Income_6__c = objProduct.Id;
        paysheetObj.Income_6_Quantity__c = 1;
        paysheetObj.Income_6_Price__c = 100;
        paysheetObj.Income_7__c = objProduct.Id;
        paysheetObj.Income_7_Quantity__c = 1;
        paysheetObj.Income_7_Price__c = 100;
        paysheetObj.Income_8__c = objProduct.Id;
        paysheetObj.Income_8_Quantity__c = 1;
        paysheetObj.Income_8_Price__c = 100;
        paysheetObj.Income_9__c = objProduct.Id;
        paysheetObj.Income_9_Quantity__c = 1;
        paysheetObj.Income_9_Price__c = 100;
        paysheetObj.Income_10__c = objProduct.Id;
        paysheetObj.Income_10_Quantity__c = 1;
        paysheetObj.Income_10_Price__c = 100;
        paysheetObj.Income_11__c = objProduct.Id;
        paysheetObj.Income_11_Quantity__c = 1;
        paysheetObj.Income_11_Price__c = 100;
        paysheetObj.Income_12__c = objProduct.Id;
        paysheetObj.Income_12_Quantity__c = 1;
        paysheetObj.Income_12_Price__c = 100;
        paysheetObj.Income_1_Net_Amount__c = 1;
        paysheetObj.Income_2_Net_Amount__c = 0;
        paysheetObj.Income_3_Net_Amount__c = 0;
        paysheetObj.Income_4_Net_Amount__c = 0;
        paysheetObj.Income_5_Net_Amount__c = 0;
        paysheetObj.Income_6_Net_Amount__c = 0;
        paysheetObj.Income_7_Net_Amount__c = 0;
        paysheetObj.Deduction_1_Net_Amount__c = 0; 
        paysheetObj.Deduction_2_Net_Amount__c = 0; 
        paysheetObj.Deduction_3_Net_Amount__c = 0;  
        paysheetObj.Deduction_4_Net_Amount__c = 0; 
        paysheetObj.Deduction_5_Net_Amount__c = 0;  
        paysheetObj.Deduction_6_Net_Amount__c = 0; 
        paysheetObj.Deduction_7_Net_Amount__c = 0; 
        paysheetObj.Deduction_8_Net_Amount__c = 0; 
        paysheetObj.Deduction_9_Net_Amount__c = 0; 
        paysheetObj.Deduction_10_Net_Amount__c = 0; 
        paysheetObj.Deduction_11_Net_Amount__c = 0; 
        paysheetObj.Deduction_12_Net_Amount__c = 0; 
        paysheetObj.Generate_Product_Gross_Amount__c = 1; 
        //paysheetObj.G_Number__c = acc.Generate_ID__c;
        paysheetObj.G_Number__c = objAccount.Generate_ID_Prod__c;
        //paysheetList.add(paysheetObj);
        insert paysheetObj;
        
        List<aedCn7__Client_Sales_Invoice_Header__c> objsiHeaderList= new List<aedCn7__Client_Sales_Invoice_Header__c>();
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objComp.Id; 
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        objsiHeader.aedCn7__CL_Amount_Due__c = 1000;
        objsiHeader.aedCn7__CL_Total_Net_Amount__c = 700;
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount1.Id;
        objsiHeader.Pay_Sheet__c = paysheetObj.ID;
        objsiHeaderList.add(objsiHeader);
        insert objsiHeaderList;
        
        Test.startTest();
        
  		ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(objsiHeaderList);
  		stdSetController.setSelected(objsiHeaderList);
        
        clientPSBankTransferFromKIBulkCreate ext1 = new clientPSBankTransferFromKIBulkCreate(stdSetController);
        ext1.siList = objsiHeaderList; 
        ext1.selectedDate = date.today(); 
        ext1.selectedPicklistValue = objcoa.Id;
        ext1.selectedJournalDescription = 'test';
        ext1.generateKT();
        
        clientPSDuplicateBankTransferFromKIBatch batchJob = new clientPSDuplicateBankTransferFromKIBatch(objsiHeaderList,date.today(),objcoa11.Id,'b');
        Database.executeBatch(batchJob, 1);
            
        
        Test.stopTest();
        System.assertEquals(  'Test Period', objPeriod.Name);
    }
    
    @isTest
    public static void bulkPostManualJournalTest3() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        
        List<aedCn7__Client_Bank_Transfer__c> mjhList = new List<aedCn7__Client_Bank_Transfer__c>();
        aedCn7__Client_Bank_Transfer__c ManualJournalHeader = new aedCn7__Client_Bank_Transfer__c();
        ManualJournalHeader.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalHeader.aedCn7__CL_Date__c = Date.today();
        ManualJournalHeader.aedCn7__CL_Posting_Status__c = 'Draft';
        ManualJournalHeader.aedCn7__Journal_Description__c = 'Test';
        mjhList.add(ManualJournalHeader);
        insert mjhList;
        
        List<aedCn7__Client_Bank_Transfer_Transactions__c> ManualJournalTransactionList = new List<aedCn7__Client_Bank_Transfer_Transactions__c>();
        aedCn7__Client_Bank_Transfer_Transactions__c ManualJournalTransaction = new aedCn7__Client_Bank_Transfer_Transactions__c();
        
        ManualJournalTransaction.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalTransaction.aedCn7__CL_Nominal_Code__c = objcoa.Id;
        ManualJournalTransaction.aedCn7__CL_Tax_Rate__c = 0;
        ManualJournalTransaction.aedCn7__Client_Bank_Transfer__c = ManualJournalHeader.Id;ManualJournalTransaction.aedCn7__CL_Tax_Payable__c = 30;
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
        objcoa2.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa2.aed0n7__Debit__c = 50;
        objcoa2.aed0n7__Credit__c  = null;
        objcoa2.aed0n7__Company__c=objComp.id;
        objcoa2.aed0n7__Description__c = 'test11';
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5006;
        objcoa3.Name = 'Test COA2';
        objcoa3.aed0n7__Nominal_Account_UID__c = '8110';
        objcoa3.aed0n7__Debit__c = null;
        objcoa3.aed0n7__Credit__c  = 50;
        objcoa3.aed0n7__Company__c=objComp.id;
        objcoa3.aed0n7__Description__c = 'test12';
        insert objcoa3;
        
        aed0n7__Chart_Of_Accounts__c objcoa4 = new aed0n7__Chart_Of_Accounts__c();
        objcoa4.aed0n7__Nominal_Code__c = 5008;
        objcoa4.Name = 'Test COA223';
        objcoa4.aed0n7__Nominal_Account_UID__c = '7601';
        objcoa4.aed0n7__Debit__c = null;
        objcoa4.aed0n7__Credit__c  = 50;
        objcoa4.aed0n7__Company__c=objComp.id;
        objcoa4.aed0n7__Description__c = 'test1sgf2';
        insert objcoa4;
        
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
        
        Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Tax_Treatment__c =objTaxTreatment.Id;
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Currency__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c = '123456';
        objAccount.recordtypeid=AccountRecordTypeInfo.get('Main Contractor').getRecordTypeId();
        insert objAccount;
        
        Account objAccount1 = new Account();
        objAccount1.Name = 'Test Account';
        objAccount1.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount1.aed0n7__Account_Type__c='Customer';
        objAccount1.aed0n7__VAT_Treatment__c ='UK';
        objAccount1.aed0n7__Tax_Treatment__c =objTaxTreatment.Id;
        objAccount1.aed0n7__Account_Type__c = 'Customer';
        objAccount1.AccountNumber = 'TA1234';
        objAccount1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount1.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount1.aed0n7__Currency__c = objCurrency.id;
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        //objAccount1.aedCn7__Client_VAT_Number__c = '123456';
        objAccount1.aedCn7__VAT_Registered__c = 'VAT Registered';
        objAccount1.Bank_Account_No__c= '12565678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        objAccount1.recordtypeid=rt1[0].Id;
        insert objAccount1;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = true;
        insert objProduct;
        
        Product2 objProduct1 = new Product2();
        objProduct1.Name = 'VAT Liability';
        objProduct1.aed0n7__Company__c = objComp.Id;
        objProduct1.aed0n7__Product_Type__c = 'Purchases';
        objProduct1.ProductCode = 'TP01';
        objProduct1.aed0n7__Purchase_Account1__c = objcoa.Id;
        insert objProduct1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Generate_Product__c = objProduct.Id;
        paysheetObj.Generate_Product_Quantity__c = 1;
        paysheetObj.Generate_Product_Price__c = 100;
        paysheetObj.Income_1__c = objProduct.Id;
        paysheetObj.Income_1_Quantity__c = 1;
        paysheetObj.Income_1_Price__c = 100;
        paysheetObj.Income_1_VAT__c = 10;
        paysheetObj.Income_2__c = objProduct.Id;
        paysheetObj.Income_2_Quantity__c = 1;
        paysheetObj.Income_2_Price__c = 100;
        paysheetObj.Income_3__c = objProduct.Id;
        paysheetObj.Income_3_Quantity__c = 1;
        paysheetObj.Income_3_Price__c = 100;
        paysheetObj.Income_4__c = objProduct.Id;
        paysheetObj.Income_4_Quantity__c = 1;
        paysheetObj.Income_4_Price__c = 100;
        paysheetObj.Income_5__c = objProduct.Id;
        paysheetObj.Income_5_Quantity__c = 1;
        paysheetObj.Income_5_Price__c = 100;
        paysheetObj.Income_6__c = objProduct.Id;
        paysheetObj.Income_6_Quantity__c = 1;
        paysheetObj.Income_6_Price__c = 100;
        paysheetObj.Income_7__c = objProduct.Id;
        paysheetObj.Income_7_Quantity__c = 1;
        paysheetObj.Income_7_Price__c = 100;
        paysheetObj.Income_8__c = objProduct.Id;
        paysheetObj.Income_8_Quantity__c = 1;
        paysheetObj.Income_8_Price__c = 100;
        paysheetObj.Income_9__c = objProduct.Id;
        paysheetObj.Income_9_Quantity__c = 1;
        paysheetObj.Income_9_Price__c = 100;
        paysheetObj.Income_10__c = objProduct.Id;
        paysheetObj.Income_10_Quantity__c = 1;
        paysheetObj.Income_10_Price__c = 100;
        paysheetObj.Income_11__c = objProduct.Id;
        paysheetObj.Income_11_Quantity__c = 1;
        paysheetObj.Income_11_Price__c = 100;
        paysheetObj.Income_12__c = objProduct.Id;
        paysheetObj.Income_12_Quantity__c = 1;
        paysheetObj.Income_12_Price__c = 100;
        paysheetObj.Income_1_Net_Amount__c = 100;
        paysheetObj.Income_2_Net_Amount__c = 100;
        paysheetObj.Income_3_Net_Amount__c = 100;
        paysheetObj.Income_4_Net_Amount__c = 100;
        paysheetObj.Income_5_Net_Amount__c = 100;
        paysheetObj.Income_6_Net_Amount__c = 100;
        paysheetObj.Income_7_Net_Amount__c = 100;
        paysheetObj.Deduction_1_Net_Amount__c = 0; 
        paysheetObj.Deduction_2_Net_Amount__c = 0; 
        paysheetObj.Deduction_3_Net_Amount__c = 0;  
        paysheetObj.Deduction_4_Net_Amount__c = 0; 
        paysheetObj.Deduction_5_Net_Amount__c = 0;  
        paysheetObj.Deduction_6_Net_Amount__c = 0; 
        paysheetObj.Deduction_7_Net_Amount__c = 0; 
        paysheetObj.Deduction_8_Net_Amount__c = 0; 
        paysheetObj.Deduction_9_Net_Amount__c = 0; 
        paysheetObj.Deduction_10_Net_Amount__c = 0; 
        paysheetObj.Deduction_11_Net_Amount__c = 0; 
        paysheetObj.Deduction_12_Net_Amount__c = 0; 
        paysheetObj.Generate_Product_Gross_Amount__c = 1; 
        //paysheetObj.G_Number__c = acc.Generate_ID__c;
        paysheetObj.G_Number__c = objAccount.Generate_ID_Prod__c;
        //paysheetList.add(paysheetObj);
        insert paysheetObj;
        
        List<aedCn7__Client_Sales_Invoice_Header__c> objsiHeaderList= new List<aedCn7__Client_Sales_Invoice_Header__c>();
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objComp.Id; 
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        objsiHeader.aedCn7__CL_Amount_Due__c = 1000;
        objsiHeader.aedCn7__CL_Total_Net_Amount__c = 700;
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount1.Id;
        objsiHeader.Pay_Sheet__c = paysheetObj.ID;
        objsiHeaderList.add(objsiHeader);
        insert objsiHeaderList;
        
        Test.startTest();
        
  		ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(objsiHeaderList);
  		stdSetController.setSelected(objsiHeaderList);
        
        clientPSBankTransferFromKIBulkCreate ext1 = new clientPSBankTransferFromKIBulkCreate(stdSetController);
        ext1.siList = objsiHeaderList; 
        ext1.selectedDate = date.today(); 
        ext1.selectedPicklistValue = objcoa.Id;
        ext1.selectedJournalDescription = 'test';
        ext1.generateKT();
        
        clientPSDuplicateBankTransferFromKIBatch batchJob = new clientPSDuplicateBankTransferFromKIBatch(objsiHeaderList,date.today(),objcoa11.Id,'b');
        Database.executeBatch(batchJob, 1);
            
        
        Test.stopTest();
        System.assertEquals(  'Test Period', objPeriod.Name);
    }
    
     @isTest
    public static void bulkPostManualJournalTest4() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        
        List<aedCn7__Client_Bank_Transfer__c> mjhList = new List<aedCn7__Client_Bank_Transfer__c>();
        aedCn7__Client_Bank_Transfer__c ManualJournalHeader = new aedCn7__Client_Bank_Transfer__c();
        ManualJournalHeader.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalHeader.aedCn7__CL_Date__c = Date.today();
        ManualJournalHeader.aedCn7__CL_Posting_Status__c = 'Draft';
        ManualJournalHeader.aedCn7__Journal_Description__c = 'Test';
        mjhList.add(ManualJournalHeader);
        insert mjhList;
        
        List<aedCn7__Client_Bank_Transfer_Transactions__c> ManualJournalTransactionList = new List<aedCn7__Client_Bank_Transfer_Transactions__c>();
        aedCn7__Client_Bank_Transfer_Transactions__c ManualJournalTransaction = new aedCn7__Client_Bank_Transfer_Transactions__c();
        
        ManualJournalTransaction.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalTransaction.aedCn7__CL_Nominal_Code__c = objcoa.Id;
        ManualJournalTransaction.aedCn7__CL_Tax_Rate__c = 0;
        ManualJournalTransaction.aedCn7__Client_Bank_Transfer__c = ManualJournalHeader.Id;ManualJournalTransaction.aedCn7__CL_Tax_Payable__c = 30;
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
        objcoa2.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa2.aed0n7__Debit__c = 50;
        objcoa2.aed0n7__Credit__c  = null;
        objcoa2.aed0n7__Company__c=objComp.id;
        objcoa2.aed0n7__Description__c = 'test11';
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5006;
        objcoa3.Name = 'Test COA2';
        objcoa3.aed0n7__Nominal_Account_UID__c = '8110';
        objcoa3.aed0n7__Debit__c = null;
        objcoa3.aed0n7__Credit__c  = 50;
        objcoa3.aed0n7__Company__c=objComp.id;
        objcoa3.aed0n7__Description__c = 'test12';
        insert objcoa3;
        
        aed0n7__Chart_Of_Accounts__c objcoa4 = new aed0n7__Chart_Of_Accounts__c();
        objcoa4.aed0n7__Nominal_Code__c = 5008;
        objcoa4.Name = 'Test COA223';
        objcoa4.aed0n7__Nominal_Account_UID__c = '7601';
        objcoa4.aed0n7__Debit__c = null;
        objcoa4.aed0n7__Credit__c  = 50;
        objcoa4.aed0n7__Company__c=objComp.id;
        objcoa4.aed0n7__Description__c = 'test1sgf2';
        insert objcoa4;
        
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
        
        Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Tax_Treatment__c =objTaxTreatment.Id;
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Currency__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c = '123456';
        objAccount.recordtypeid=AccountRecordTypeInfo.get('Main Contractor').getRecordTypeId();
        insert objAccount;
        
        Account objAccount1 = new Account();
        objAccount1.Name = 'Test Account';
        objAccount1.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount1.aed0n7__Account_Type__c='Customer';
        objAccount1.aed0n7__VAT_Treatment__c ='UK';
        objAccount1.aed0n7__Tax_Treatment__c =objTaxTreatment.Id;
        objAccount1.aed0n7__Account_Type__c = 'Customer';
        objAccount1.AccountNumber = 'TA1234';
        objAccount1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount1.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount1.aed0n7__Currency__c = objCurrency.id;
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        //objAccount1.aedCn7__Client_VAT_Number__c = '123456';
        objAccount1.aedCn7__VAT_Registered__c = 'Not Registered';
        objAccount1.Bank_Account_No__c= '12353678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        objAccount1.recordtypeid=rt1[0].Id;
        insert objAccount1;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = true;
        insert objProduct;
        
        Product2 objProduct1 = new Product2();
        objProduct1.Name = 'VAT Liability';
        objProduct1.aed0n7__Company__c = objComp.Id;
        objProduct1.aed0n7__Product_Type__c = 'Purchases';
        objProduct1.ProductCode = 'TP01';
        objProduct1.aed0n7__Purchase_Account1__c = objcoa.Id;
        insert objProduct1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Generate_Product__c = objProduct.Id;
        paysheetObj.Generate_Product_Quantity__c = 1;
        paysheetObj.Generate_Product_Price__c = 100;
        paysheetObj.Income_1__c = objProduct.Id;
        paysheetObj.Income_1_Quantity__c = 1;
        paysheetObj.Income_1_Price__c = 100;
        paysheetObj.Income_1_VAT__c = 10;
        paysheetObj.Income_2__c = objProduct.Id;
        paysheetObj.Income_2_Quantity__c = 1;
        paysheetObj.Income_2_Price__c = 100;
        paysheetObj.Income_3__c = objProduct.Id;
        paysheetObj.Income_3_Quantity__c = 1;
        paysheetObj.Income_3_Price__c = 100;
        paysheetObj.Income_4__c = objProduct.Id;
        paysheetObj.Income_4_Quantity__c = 1;
        paysheetObj.Income_4_Price__c = 100;
        paysheetObj.Income_5__c = objProduct.Id;
        paysheetObj.Income_5_Quantity__c = 1;
        paysheetObj.Income_5_Price__c = 100;
        paysheetObj.Income_6__c = objProduct.Id;
        paysheetObj.Income_6_Quantity__c = 1;
        paysheetObj.Income_6_Price__c = 100;
        paysheetObj.Income_7__c = objProduct.Id;
        paysheetObj.Income_7_Quantity__c = 1;
        paysheetObj.Income_7_Price__c = 100;
        paysheetObj.Income_8__c = objProduct.Id;
        paysheetObj.Income_8_Quantity__c = 1;
        paysheetObj.Income_8_Price__c = 100;
        paysheetObj.Income_9__c = objProduct.Id;
        paysheetObj.Income_9_Quantity__c = 1;
        paysheetObj.Income_9_Price__c = 100;
        paysheetObj.Income_10__c = objProduct.Id;
        paysheetObj.Income_10_Quantity__c = 1;
        paysheetObj.Income_10_Price__c = 100;
        paysheetObj.Income_11__c = objProduct.Id;
        paysheetObj.Income_11_Quantity__c = 1;
        paysheetObj.Income_11_Price__c = 100;
        paysheetObj.Income_12__c = objProduct.Id;
        paysheetObj.Income_12_Quantity__c = 1;
        paysheetObj.Income_12_Price__c = 100;
        paysheetObj.Income_1_Net_Amount__c = 100;
        paysheetObj.Income_2_Net_Amount__c = 100;
        paysheetObj.Income_3_Net_Amount__c = 100;
        paysheetObj.Income_4_Net_Amount__c = 100;
        paysheetObj.Income_5_Net_Amount__c = 100;
        paysheetObj.Income_6_Net_Amount__c = 100;
        paysheetObj.Income_7_Net_Amount__c = 100;
        paysheetObj.Deduction_1_Net_Amount__c = 0; 
        paysheetObj.Deduction_2_Net_Amount__c = 0; 
        paysheetObj.Deduction_3_Net_Amount__c = 0;  
        paysheetObj.Deduction_4_Net_Amount__c = 0; 
        paysheetObj.Deduction_5_Net_Amount__c = 0;  
        paysheetObj.Deduction_6_Net_Amount__c = 0; 
        paysheetObj.Deduction_7_Net_Amount__c = 0; 
        paysheetObj.Deduction_8_Net_Amount__c = 0; 
        paysheetObj.Deduction_9_Net_Amount__c = 0; 
        paysheetObj.Deduction_10_Net_Amount__c = 0; 
        paysheetObj.Deduction_11_Net_Amount__c = 0; 
        paysheetObj.Deduction_12_Net_Amount__c = 0; 
        paysheetObj.Generate_Product_Gross_Amount__c = 1; 
        //paysheetObj.G_Number__c = acc.Generate_ID__c;
        paysheetObj.G_Number__c = objAccount.Generate_ID_Prod__c;
        //paysheetList.add(paysheetObj);
        insert paysheetObj;
        
        List<aedCn7__Client_Sales_Invoice_Header__c> objsiHeaderList= new List<aedCn7__Client_Sales_Invoice_Header__c>();
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objComp.Id; 
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        objsiHeader.aedCn7__CL_Amount_Due__c = 1000;
        objsiHeader.aedCn7__CL_Total_Net_Amount__c = 700;
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount1.Id;
        objsiHeader.Pay_Sheet__c = paysheetObj.ID;
        objsiHeaderList.add(objsiHeader);
        insert objsiHeaderList;
        
        Test.startTest();
        
  		ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(objsiHeaderList);
  		stdSetController.setSelected(objsiHeaderList);
        
        clientPSBankTransferFromKIBulkCreate ext1 = new clientPSBankTransferFromKIBulkCreate(stdSetController);
        ext1.siList = objsiHeaderList; 
        ext1.selectedDate = date.today(); 
        ext1.selectedPicklistValue = objcoa.Id;
        ext1.selectedJournalDescription = 'test';
        ext1.generateKT();
        
        
        clientPSDuplicateBankTransferFromKIBatch batchJob = new clientPSDuplicateBankTransferFromKIBatch(objsiHeaderList,date.today(),objcoa11.Id,'b');
        Database.executeBatch(batchJob, 1);
            
        Test.stopTest();
        System.assertEquals(  'Test Period', objPeriod.Name);
    }
    
     @isTest
    public static void bulkPostManualJournalTest5() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        
        List<aedCn7__Client_Bank_Transfer__c> mjhList = new List<aedCn7__Client_Bank_Transfer__c>();
        aedCn7__Client_Bank_Transfer__c ManualJournalHeader = new aedCn7__Client_Bank_Transfer__c();
        ManualJournalHeader.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalHeader.aedCn7__CL_Date__c = Date.today();
        ManualJournalHeader.aedCn7__CL_Posting_Status__c = 'Draft';
        ManualJournalHeader.aedCn7__Journal_Description__c = 'Test';
        mjhList.add(ManualJournalHeader);
        insert mjhList;
        
        List<aedCn7__Client_Bank_Transfer_Transactions__c> ManualJournalTransactionList = new List<aedCn7__Client_Bank_Transfer_Transactions__c>();
        aedCn7__Client_Bank_Transfer_Transactions__c ManualJournalTransaction = new aedCn7__Client_Bank_Transfer_Transactions__c();
        
        ManualJournalTransaction.aedCn7__CL_Company__c = objComp.Id;
        ManualJournalTransaction.aedCn7__CL_Nominal_Code__c = objcoa.Id;
        ManualJournalTransaction.aedCn7__CL_Tax_Rate__c = 0;
        ManualJournalTransaction.aedCn7__Client_Bank_Transfer__c = ManualJournalHeader.Id;ManualJournalTransaction.aedCn7__CL_Tax_Payable__c = 30;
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
        objcoa2.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa2.aed0n7__Debit__c = 50;
        objcoa2.aed0n7__Credit__c  = null;
        objcoa2.aed0n7__Company__c=objComp.id;
        objcoa2.aed0n7__Description__c = 'test11';
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5006;
        objcoa3.Name = 'Test COA2';
        objcoa3.aed0n7__Nominal_Account_UID__c = '8110';
        objcoa3.aed0n7__Debit__c = null;
        objcoa3.aed0n7__Credit__c  = 50;
        objcoa3.aed0n7__Company__c=objComp.id;
        objcoa3.aed0n7__Description__c = 'test12';
        insert objcoa3;
        
        aed0n7__Chart_Of_Accounts__c objcoa4 = new aed0n7__Chart_Of_Accounts__c();
        objcoa4.aed0n7__Nominal_Code__c = 5008;
        objcoa4.Name = 'Test COA223';
        objcoa4.aed0n7__Nominal_Account_UID__c = '7601';
        objcoa4.aed0n7__Debit__c = null;
        objcoa4.aed0n7__Credit__c  = 50;
        objcoa4.aed0n7__Company__c=objComp.id;
        objcoa4.aed0n7__Description__c = 'test1sgf2';
        insert objcoa4;
        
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
        
        Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Tax_Treatment__c =objTaxTreatment.Id;
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Currency__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c = '123456';
        objAccount.recordtypeid=AccountRecordTypeInfo.get('Main Contractor').getRecordTypeId();
        insert objAccount;
        
        Account objAccount1 = new Account();
        objAccount1.Name = 'Test Account';
        objAccount1.aed0n7__Nominal_Code__c = objcoa11.Id;
        objAccount1.aed0n7__Account_Type__c='Customer';
        objAccount1.aed0n7__VAT_Treatment__c ='UK';
        objAccount1.aed0n7__Tax_Treatment__c =objTaxTreatment.Id;
        objAccount1.aed0n7__Account_Type__c = 'Customer';
        objAccount1.AccountNumber = 'TA1234';
        objAccount1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount1.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount1.aed0n7__Currency__c = objCurrency.id;
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        //objAccount1.aedCn7__Client_VAT_Number__c = '123456';
        objAccount1.aedCn7__VAT_Registered__c = 'Not Registered';
        objAccount1.Bank_Account_No__c= '12435678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        objAccount1.recordtypeid=rt1[0].Id;
        insert objAccount1;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = true;
        insert objProduct;
        
        Product2 objProduct1 = new Product2();
        objProduct1.Name = 'VAT Liability';
        objProduct1.aed0n7__Company__c = objComp.Id;
        objProduct1.aed0n7__Product_Type__c = 'Purchases';
        objProduct1.ProductCode = 'TP01';
        objProduct1.aed0n7__Purchase_Account1__c = objcoa.Id;
        insert objProduct1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Generate_Product__c = objProduct.Id;
        paysheetObj.Generate_Product_Quantity__c = 1;
        paysheetObj.Generate_Product_Price__c = 100;
        paysheetObj.Income_1__c = objProduct.Id;
        paysheetObj.Income_1_Quantity__c = 1;
        paysheetObj.Income_1_Price__c = 100;
        paysheetObj.Income_1_VAT__c = 10;
        paysheetObj.Income_2__c = objProduct.Id;
        paysheetObj.Income_2_Quantity__c = 1;
        paysheetObj.Income_2_Price__c = 100;
        paysheetObj.Income_3__c = objProduct.Id;
        paysheetObj.Income_3_Quantity__c = 1;
        paysheetObj.Income_3_Price__c = 100;
        paysheetObj.Income_4__c = objProduct.Id;
        paysheetObj.Income_4_Quantity__c = 1;
        paysheetObj.Income_4_Price__c = 100;
        paysheetObj.Income_5__c = objProduct.Id;
        paysheetObj.Income_5_Quantity__c = 1;
        paysheetObj.Income_5_Price__c = 100;
        paysheetObj.Income_6__c = objProduct.Id;
        paysheetObj.Income_6_Quantity__c = 1;
        paysheetObj.Income_6_Price__c = 100;
        paysheetObj.Income_7__c = objProduct.Id;
        paysheetObj.Income_7_Quantity__c = 1;
        paysheetObj.Income_7_Price__c = 100;
        paysheetObj.Income_8__c = objProduct.Id;
        paysheetObj.Income_8_Quantity__c = 1;
        paysheetObj.Income_8_Price__c = 100;
        paysheetObj.Income_9__c = objProduct.Id;
        paysheetObj.Income_9_Quantity__c = 1;
        paysheetObj.Income_9_Price__c = 100;
        paysheetObj.Income_10__c = objProduct.Id;
        paysheetObj.Income_10_Quantity__c = 1;
        paysheetObj.Income_10_Price__c = 100;
        paysheetObj.Income_11__c = objProduct.Id;
        paysheetObj.Income_11_Quantity__c = 1;
        paysheetObj.Income_11_Price__c = 100;
        paysheetObj.Income_12__c = objProduct.Id;
        paysheetObj.Income_12_Quantity__c = 1;
        paysheetObj.Income_12_Price__c = 100;
        paysheetObj.Income_1_Net_Amount__c = 100;
        paysheetObj.Income_2_Net_Amount__c = 100;
        paysheetObj.Income_3_Net_Amount__c = 100;
        paysheetObj.Income_4_Net_Amount__c = 100;
        paysheetObj.Income_5_Net_Amount__c = 100;
        paysheetObj.Income_6_Net_Amount__c = 100;
        paysheetObj.Income_7_Net_Amount__c = 100;
        paysheetObj.Deduction_1_Net_Amount__c = 0; 
        paysheetObj.Deduction_2_Net_Amount__c = 0; 
        paysheetObj.Deduction_3_Net_Amount__c = 0;  
        paysheetObj.Deduction_4_Net_Amount__c = 0; 
        paysheetObj.Deduction_5_Net_Amount__c = 0;  
        paysheetObj.Deduction_6_Net_Amount__c = 0; 
        paysheetObj.Deduction_7_Net_Amount__c = 0; 
        paysheetObj.Deduction_8_Net_Amount__c = 0; 
        paysheetObj.Deduction_9_Net_Amount__c = 0; 
        paysheetObj.Deduction_10_Net_Amount__c = 0; 
        paysheetObj.Deduction_11_Net_Amount__c = 0; 
        paysheetObj.Deduction_12_Net_Amount__c = 0; 
        paysheetObj.Generate_Product_Gross_Amount__c = 1; 
        //paysheetObj.G_Number__c = acc.Generate_ID__c;
        paysheetObj.G_Number__c = objAccount.Generate_ID_Prod__c;
        //paysheetList.add(paysheetObj);
        insert paysheetObj;
        
        List<aedCn7__Client_Sales_Invoice_Header__c> objsiHeaderList= new List<aedCn7__Client_Sales_Invoice_Header__c>();
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objComp.Id; 
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        objsiHeader.aedCn7__CL_Amount_Due__c = 1000;
        objsiHeader.aedCn7__CL_Total_Net_Amount__c = 700;
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount1.Id;
        objsiHeader.Pay_Sheet__c = paysheetObj.ID;
        objsiHeaderList.add(objsiHeader);
        insert objsiHeaderList;
        
        Test.startTest();
        
  		clientPSDuplicateBankTransferFromKIBatch batchJob = new clientPSDuplicateBankTransferFromKIBatch(objsiHeaderList,date.today(),objcoa11.Id,'b');
        Database.executeBatch(batchJob, 1);
            
        Test.stopTest();
        System.assertEquals(  'Test Period', objPeriod.Name);
    }
}