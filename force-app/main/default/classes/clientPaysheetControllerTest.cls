@IsTest
public class clientPaysheetControllerTest{
	@isTest
	public static void clientPaysheetControllerTest1() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        
        system.debug('method 1: '+objUserCompany.aed0n7__Current_Logged_In_Company__c);
        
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
        objAccount1.aedCn7__VAT_Registered__c = 'VAT Registered';
        objAccount1.aedCn7__Client_VAT_Number__c = '123456';
        objAccount1.Bank_Account_No__c= '21345678';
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
        paysheetObj.Income_1__c = objProduct.Id;
        paysheetObj.Income_1_Quantity__c = 1;
        paysheetObj.Income_1_Price__c = 100;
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
        paysheetObj.Deduction_1__c = objProduct1.Id;
        paysheetObj.Deduction_1_Quantity__c = 1;
        paysheetObj.Deduction_1_Price__c = 100;
        paysheetObj.Deduction_2__c = objProduct1.Id;
        paysheetObj.Deduction_2_Quantity__c = 1;
        paysheetObj.Deduction_2_Price__c = 100;
        paysheetObj.Deduction_3__c = objProduct1.Id;
        paysheetObj.Deduction_3_Quantity__c = 1;
        paysheetObj.Deduction_3_Price__c = 100;
        paysheetObj.Deduction_4__c = objProduct1.Id;
        paysheetObj.Deduction_4_Quantity__c = 1;
        paysheetObj.Deduction_4_Price__c = 100;
        paysheetObj.Deduction_5__c = objProduct1.Id;
        paysheetObj.Deduction_5_Quantity__c = 1;
        paysheetObj.Deduction_5_Price__c = 100;
        paysheetObj.Deduction_6__c = objProduct1.Id;
        paysheetObj.Deduction_6_Quantity__c = 1;
        paysheetObj.Deduction_6_Price__c = 100;
        paysheetObj.Deduction_7__c = objProduct1.Id;
        paysheetObj.Deduction_7_Quantity__c = 1;
        paysheetObj.Deduction_7_Price__c = 100;
        paysheetObj.Deduction_8__c = objProduct1.Id;
        paysheetObj.Deduction_8_Quantity__c = 1;
        paysheetObj.Deduction_8_Price__c = 100;
        paysheetObj.Deduction_9__c = objProduct1.Id;
        paysheetObj.Deduction_9_Quantity__c = 1;
        paysheetObj.Deduction_9_Price__c = 100;
        paysheetObj.Deduction_10__c = objProduct1.Id;
        paysheetObj.Deduction_10_Quantity__c = 1;
        paysheetObj.Deduction_10_Price__c = 100;
        paysheetObj.Deduction_11__c = objProduct1.Id;
        paysheetObj.Deduction_11_Quantity__c = 1;
        paysheetObj.Deduction_11_Price__c = 100;
        paysheetObj.Deduction_12__c = objProduct1.Id;
        paysheetObj.Deduction_12_Quantity__c = 1;
        paysheetObj.Deduction_12_Price__c = 100;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        Invoicing_Configuration__c inc1a = new Invoicing_Configuration__c();
        inc1a.Name = 'Deduction 1';
        inc1a.Income_Deduction__c = 'Deduction_1__c';
        inc1a.Is_Income__c = true;
        inc1a.Is_Deduction__c = true;
        inc1a.Create_Purchase_Invoice__c = true;
        incList.add(inc1a);
        
        Invoicing_Configuration__c inc2a = new Invoicing_Configuration__c();
        inc2a.Name = 'Deduction 2';
        inc2a.Income_Deduction__c = 'Deduction_2__c';
        inc2a.Is_Income__c = true;
        inc2a.Is_Deduction__c = true;
        inc2a.Create_Purchase_Invoice__c = true;
        incList.add(inc2a);
        
        Invoicing_Configuration__c inc3a = new Invoicing_Configuration__c();
        inc3a.Name = 'Deduction 3';
        inc3a.Income_Deduction__c = 'Deduction_3__c';
        inc3a.Is_Income__c = true;
        inc3a.Is_Deduction__c = true;
        inc3a.Create_Purchase_Invoice__c = true;
        incList.add(inc3a);
        
        Invoicing_Configuration__c inc4a = new Invoicing_Configuration__c();
        inc4a.Name = 'Deduction 4';
        inc4a.Income_Deduction__c = 'Deduction_4__c';
        inc4a.Is_Income__c = true;
        inc4a.Is_Deduction__c = true;
        inc4a.Create_Purchase_Invoice__c = true;
        incList.add(inc4a);
        
        Invoicing_Configuration__c inc5a = new Invoicing_Configuration__c();
        inc5a.Name = 'Deduction 5';
        inc5a.Income_Deduction__c = 'Deduction_5__c';
        inc5a.Is_Income__c = true;
        inc5a.Is_Deduction__c = true;
        inc5a.Create_Purchase_Invoice__c = true;
        incList.add(inc5a);
        
        Invoicing_Configuration__c inc6a = new Invoicing_Configuration__c();
        inc6a.Name = 'Deduction 6';
        inc6a.Income_Deduction__c = 'Deduction_6__c';
        inc6a.Is_Income__c = true;
        inc6a.Is_Deduction__c = true;
        inc6a.Create_Purchase_Invoice__c = true;
        incList.add(inc6a);
        
        Invoicing_Configuration__c inc7a = new Invoicing_Configuration__c();
        inc7a.Name = 'Deduction 7';
        inc7a.Income_Deduction__c = 'Deduction_7__c';
        inc7a.Is_Income__c = true;
        inc7a.Is_Deduction__c = true;
        inc7a.Create_Purchase_Invoice__c = true;
        incList.add(inc7a);
        
        Invoicing_Configuration__c inc8a = new Invoicing_Configuration__c();
        inc8a.Name = 'Deduction 8';
        inc8a.Income_Deduction__c = 'Deduction_8__c';
        inc8a.Is_Income__c = true;
        inc8a.Is_Deduction__c = true;
        inc8a.Create_Purchase_Invoice__c = true;
        incList.add(inc8a);
        
        Invoicing_Configuration__c inc9a = new Invoicing_Configuration__c();
        inc9a.Name = 'Deduction 9';
        inc9a.Income_Deduction__c = 'Deduction_9__c';
        inc9a.Is_Income__c = true;
        inc9a.Is_Deduction__c = true;
        inc9a.Create_Purchase_Invoice__c = true;
        incList.add(inc9a);
        
        Invoicing_Configuration__c inc10a = new Invoicing_Configuration__c();
        inc10a.Name = 'Deduction 10';
        inc10a.Income_Deduction__c = 'Deduction_10__c';
        inc10a.Is_Income__c = true;
        inc10a.Is_Deduction__c = true;
        inc10a.Create_Purchase_Invoice__c = true;
        incList.add(inc10a);
        
        Invoicing_Configuration__c inc11a = new Invoicing_Configuration__c();
        inc11a.Name = 'Deduction 11';
        inc11a.Income_Deduction__c = 'Deduction_11__c';
        inc11a.Is_Income__c = true;
        inc11a.Is_Deduction__c = true;
        inc11a.Create_Purchase_Invoice__c = true;
        incList.add(inc11a);
        
        Invoicing_Configuration__c inc12a = new Invoicing_Configuration__c();
        inc12a.Name = 'Deduction 12';
        inc12a.Income_Deduction__c = 'Deduction_12__c';
        inc12a.Is_Income__c = true;
        inc12a.Is_Deduction__c = true;
        inc12a.Create_Purchase_Invoice__c = true;
        incList.add(inc12a); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__Client_Account_Lookup__c = paysheetObj.Client_Account__c;
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Sales_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        aed0n7__VAT__c objVat1 =  new aed0n7__VAT__c(Name = 'X',
                                    aed0n7__Rate__c = 10, aed0n7__Company__c = objUserCompany.aed0n7__Current_Logged_In_Company__c,
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat1;
                
        system.debug(objsiHeader.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c);
        
         aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objUserCompany.aed0n7__Current_Logged_In_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objTaxTreatment.Id,
                                                                            aed0n7__VAT_Code__c = objVat1.Id,
                                                                            aed0n7__Product__c = objProduct.Id,
                                                                            aed0n7__Product_Type__c = 'Sales');
        insert objPTTSales;
        
        List<aedCn7__Client_Sales_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Sales_Invoice_Transactions__c>();
        aedCn7__Client_Sales_Invoice_Transactions__c objSITrans = new aedCn7__Client_Sales_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Sales_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        objSITrans.aedCn7__CL_Sale_VAT__c = objVat1.Id;
        lstSITrans.add(objSITrans);
        
        aedCn7__Client_Sales_Invoice_Transactions__c objSITrans1 = new aedCn7__Client_Sales_Invoice_Transactions__c();
        objSITrans1.aedCn7__CL_Company__c = objComp.ID;
        objSITrans1.aedCn7__Client_Sales_Invoice_Header__c = objsiHeader.Id;
        objSITrans1.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans1.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans1.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans1.aedCn7__CL_Discount__c = 1;
        objSITrans1.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans1.aedCn7__CL_Unit_Price__c = paysheetObj.Deduction_1_Price__c;
        objSITrans1.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans1.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans1.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans1.aedCn7__CL_Quantity__c = paysheetObj.Deduction_1_Quantity__c;
        objSITrans1.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans1);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientSI();
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'KI'));    
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
   
	@isTest
	public static void clientPaysheetControllerTest2() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount.aedCn7__Client_VAT_Number__c = '123456';
        objAccount.aedCn7__VAT_Registered__c = 'VAT Registered';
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
        objAccount1.Bank_Account_No__c= '12335678';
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
        
        Account acc = [Select Id, Name, Generate_ID__c,Generate_ID_Prod__c from Account where Id =: objAccount1.Id WITH SECURITY_ENFORCED LIMIT 1];
        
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
        paysheetObj.G_Number__c = acc.Generate_ID_Prod__c;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        system.debug(objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Income_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
        aedCn7__Client_Fee_Invoice_Transactions__c objSITrans = new aedCn7__Client_Fee_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientFeeSI();
          
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'FI'));
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
    @isTest
	public static void clientPaysheetControllerTest3() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount.aedCn7__VAT_Registered__c = 'VAT Registered';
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
        objAccount1.Bank_Account_No__c= '12355678';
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
        
        Account acc = [Select Id, Name, Generate_ID__c,Generate_ID_Prod__c from Account where Id =: objAccount1.Id WITH SECURITY_ENFORCED LIMIT 1];
        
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
        paysheetObj.G_Number__c = acc.Generate_ID_Prod__c;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        system.debug(objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Income_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
        aedCn7__Client_Fee_Invoice_Transactions__c objSITrans = new aedCn7__Client_Fee_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientFeeSI();
          
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'FI'));
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
    @isTest
	public static void clientPaysheetControllerTest4() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount.aedCn7__VAT_Registered__c = 'Not Registered';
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
        objAccount1.Bank_Account_No__c= '12346678';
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
        
        Account acc = [Select Id, Name, Generate_ID__c,Generate_ID_Prod__c from Account where Id =: objAccount1.Id WITH SECURITY_ENFORCED LIMIT 1];
        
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
        paysheetObj.G_Number__c = acc.Generate_ID_Prod__c;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        system.debug(objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Income_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
        aedCn7__Client_Fee_Invoice_Transactions__c objSITrans = new aedCn7__Client_Fee_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientFeeSI();
          
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'FI'));
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
    @isTest
	public static void clientPaysheetControllerTest5() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount.aedCn7__VAT_Registered__c = 'Not Registered';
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
        objAccount1.Bank_Account_No__c= '12545678';
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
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
        objProduct.Is_Accountancy__c = false;
        insert objProduct;
        
        Product2 objProduct1 = new Product2();
        objProduct1.Name = 'VAT Liability';
        objProduct1.aed0n7__Company__c = objComp.Id;
        objProduct1.aed0n7__Product_Type__c = 'Purchases';
        objProduct1.ProductCode = 'TP01';
        objProduct1.aed0n7__Purchase_Account1__c = objcoa.Id;
        insert objProduct1;
        
        Account acc = [Select Id, Name, Generate_ID__c,Generate_ID_Prod__c from Account where Id =: objAccount1.Id WITH SECURITY_ENFORCED LIMIT 1];
        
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
        paysheetObj.G_Number__c = acc.Generate_ID_Prod__c;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        system.debug(objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Income_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
        aedCn7__Client_Fee_Invoice_Transactions__c objSITrans = new aedCn7__Client_Fee_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientFeeSI();
          
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'FI'));
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
    @isTest
	public static void clientPaysheetControllerTest6() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount.aedCn7__VAT_Registered__c = 'VAT Registered';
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
        objAccount1.Bank_Account_No__c= '12645678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        objAccount1.recordtypeid=rt1[0].Id;
        insert objAccount1;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = false;
        insert objProduct;
        
        Product2 objProduct1 = new Product2();
        objProduct1.Name = 'VAT Liability';
        objProduct1.aed0n7__Company__c = objComp.Id;
        objProduct1.aed0n7__Product_Type__c = 'Purchases';
        objProduct1.ProductCode = 'TP01';
        objProduct1.aed0n7__Purchase_Account1__c = objcoa.Id;
        insert objProduct1;
        
        Account acc = [Select Id, Name, Generate_ID__c,Generate_ID_Prod__c from Account where Id =: objAccount1.Id WITH SECURITY_ENFORCED LIMIT 1];
        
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
        paysheetObj.G_Number__c = acc.Generate_ID_Prod__c;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        system.debug(objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Income_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
        aedCn7__Client_Fee_Invoice_Transactions__c objSITrans = new aedCn7__Client_Fee_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientFeeSI();
          
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'FI'));
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
    @isTest
	public static void clientPaysheetControllerTriggerTest1() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount1.aedCn7__VAT_Registered__c = 'VAT Registered';
        objAccount1.aedCn7__Client_VAT_Number__c = '123456';
        objAccount1.Bank_Account_No__c= '12645678';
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
        insert objProduct;
       
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Income_1__c = objProduct.Id;
        paysheetObj.Income_1_Quantity__c = 1;
        paysheetObj.Income_1_Price__c = 100;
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
        /*paysheetObj.Deduction_1__c = objProduct1.Id;
        paysheetObj.Deduction_1_Quantity__c = 1;
        paysheetObj.Deduction_1_Price__c = 100;
        paysheetObj.Deduction_2__c = objProduct1.Id;
        paysheetObj.Deduction_2_Quantity__c = 1;
        paysheetObj.Deduction_2_Price__c = 100;
        paysheetObj.Deduction_3__c = objProduct1.Id;
        paysheetObj.Deduction_3_Quantity__c = 1;
        paysheetObj.Deduction_3_Price__c = 100;
        paysheetObj.Deduction_4__c = objProduct1.Id;
        paysheetObj.Deduction_4_Quantity__c = 1;
        paysheetObj.Deduction_4_Price__c = 100;
        paysheetObj.Deduction_5__c = objProduct1.Id;
        paysheetObj.Deduction_5_Quantity__c = 1;
        paysheetObj.Deduction_5_Price__c = 100;
        paysheetObj.Deduction_6__c = objProduct1.Id;
        paysheetObj.Deduction_6_Quantity__c = 1;
        paysheetObj.Deduction_6_Price__c = 100;
        paysheetObj.Deduction_7__c = objProduct1.Id;
        paysheetObj.Deduction_7_Quantity__c = 1;
        paysheetObj.Deduction_7_Price__c = 100;
        paysheetObj.Deduction_8__c = objProduct1.Id;
        paysheetObj.Deduction_8_Quantity__c = 1;
        paysheetObj.Deduction_8_Price__c = 100;
        paysheetObj.Deduction_9__c = objProduct1.Id;
        paysheetObj.Deduction_9_Quantity__c = 1;
        paysheetObj.Deduction_9_Price__c = 100;
        paysheetObj.Deduction_10__c = objProduct1.Id;
        paysheetObj.Deduction_10_Quantity__c = 1;
        paysheetObj.Deduction_10_Price__c = 100;
        paysheetObj.Deduction_11__c = objProduct1.Id;
        paysheetObj.Deduction_11_Quantity__c = 1;
        paysheetObj.Deduction_11_Price__c = 100;
        paysheetObj.Deduction_12__c = objProduct1.Id;
        paysheetObj.Deduction_12_Quantity__c = 1;
        paysheetObj.Deduction_12_Price__c = 100;*/
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        Invoicing_Configuration__c inc1a = new Invoicing_Configuration__c();
        inc1a.Name = 'Deduction 1';
        inc1a.Income_Deduction__c = 'Deduction_1__c';
        inc1a.Is_Income__c = true;
        inc1a.Is_Deduction__c = true;
        inc1a.Create_Purchase_Invoice__c = true;
        incList.add(inc1a);
        
        Invoicing_Configuration__c inc2a = new Invoicing_Configuration__c();
        inc2a.Name = 'Deduction 2';
        inc2a.Income_Deduction__c = 'Deduction_2__c';
        inc2a.Is_Income__c = true;
        inc2a.Is_Deduction__c = true;
        inc2a.Create_Purchase_Invoice__c = true;
        incList.add(inc2a);
        
        Invoicing_Configuration__c inc3a = new Invoicing_Configuration__c();
        inc3a.Name = 'Deduction 3';
        inc3a.Income_Deduction__c = 'Deduction_3__c';
        inc3a.Is_Income__c = true;
        inc3a.Is_Deduction__c = true;
        inc3a.Create_Purchase_Invoice__c = true;
        incList.add(inc3a);
        
        Invoicing_Configuration__c inc4a = new Invoicing_Configuration__c();
        inc4a.Name = 'Deduction 4';
        inc4a.Income_Deduction__c = 'Deduction_4__c';
        inc4a.Is_Income__c = true;
        inc4a.Is_Deduction__c = true;
        inc4a.Create_Purchase_Invoice__c = true;
        incList.add(inc4a);
        
        Invoicing_Configuration__c inc5a = new Invoicing_Configuration__c();
        inc5a.Name = 'Deduction 5';
        inc5a.Income_Deduction__c = 'Deduction_5__c';
        inc5a.Is_Income__c = true;
        inc5a.Is_Deduction__c = true;
        inc5a.Create_Purchase_Invoice__c = true;
        incList.add(inc5a);
        
        Invoicing_Configuration__c inc6a = new Invoicing_Configuration__c();
        inc6a.Name = 'Deduction 6';
        inc6a.Income_Deduction__c = 'Deduction_6__c';
        inc6a.Is_Income__c = true;
        inc6a.Is_Deduction__c = true;
        inc6a.Create_Purchase_Invoice__c = true;
        incList.add(inc6a);
        
        Invoicing_Configuration__c inc7a = new Invoicing_Configuration__c();
        inc7a.Name = 'Deduction 7';
        inc7a.Income_Deduction__c = 'Deduction_7__c';
        inc7a.Is_Income__c = true;
        inc7a.Is_Deduction__c = true;
        inc7a.Create_Purchase_Invoice__c = true;
        incList.add(inc7a);
        
        Invoicing_Configuration__c inc8a = new Invoicing_Configuration__c();
        inc8a.Name = 'Deduction 8';
        inc8a.Income_Deduction__c = 'Deduction_8__c';
        inc8a.Is_Income__c = true;
        inc8a.Is_Deduction__c = true;
        inc8a.Create_Purchase_Invoice__c = true;
        incList.add(inc8a);
        
        Invoicing_Configuration__c inc9a = new Invoicing_Configuration__c();
        inc9a.Name = 'Deduction 9';
        inc9a.Income_Deduction__c = 'Deduction_9__c';
        inc9a.Is_Income__c = true;
        inc9a.Is_Deduction__c = true;
        inc9a.Create_Purchase_Invoice__c = true;
        incList.add(inc9a);
        
        Invoicing_Configuration__c inc10a = new Invoicing_Configuration__c();
        inc10a.Name = 'Deduction 10';
        inc10a.Income_Deduction__c = 'Deduction_10__c';
        inc10a.Is_Income__c = true;
        inc10a.Is_Deduction__c = true;
        inc10a.Create_Purchase_Invoice__c = true;
        incList.add(inc10a);
        
        Invoicing_Configuration__c inc11a = new Invoicing_Configuration__c();
        inc11a.Name = 'Deduction 11';
        inc11a.Income_Deduction__c = 'Deduction_11__c';
        inc11a.Is_Income__c = true;
        inc11a.Is_Deduction__c = true;
        inc11a.Create_Purchase_Invoice__c = true;
        incList.add(inc11a);
        
        Invoicing_Configuration__c inc12a = new Invoicing_Configuration__c();
        inc12a.Name = 'Deduction 12';
        inc12a.Income_Deduction__c = 'Deduction_12__c';
        inc12a.Is_Income__c = true;
        inc12a.Is_Deduction__c = true;
        inc12a.Create_Purchase_Invoice__c = true;
        incList.add(inc12a); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__Client_Account_Lookup__c = paysheetObj.Client_Account__c;
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Sales_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        aed0n7__VAT__c objVat1 =  new aed0n7__VAT__c(Name = 'X',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat1;
        
        system.debug(objsiHeader.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c);
        
		List<aed0n7__Product_Tax_Treatment__c> prodTaxList = new List<aed0n7__Product_Tax_Treatment__c>();
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objUserCompany.aed0n7__Current_Logged_In_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = objProduct.Id,
                                                                            aed0n7__Product_Type__c = 'Purchases');
       
        prodTaxList.add(objPTTSales);
        insert prodTaxList;
            
        List<aedCn7__Client_Sales_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Sales_Invoice_Transactions__c>();
        aedCn7__Client_Sales_Invoice_Transactions__c objSITrans = new aedCn7__Client_Sales_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Sales_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        objSITrans.aedCn7__CL_Sale_VAT__c = objVat.Id;
        lstSITrans.add(objSITrans);
      
        insert lstSITrans;
        
    	Set<Id> expectedClientAccountIds = new Set<Id>{objAccount.Id, objAccount1.Id};
        Set<Id> expectedCompanyIds = new Set<Id>{ objAccount.aed0n7__Company__c};
        Set<Id> expectedProductIds = new Set<Id>{objProduct.Id};

        // 6. Map to hold Product Tax Treatments
        Map<Id, List<aed0n7__Product_Tax_Treatment__c>> productTaxTreatmentMapByProduct = new Map<Id, List<aed0n7__Product_Tax_Treatment__c>>();

        // 7. Query aed0n7__Product_Tax_Treatment__c records based on expectedProductIds
        List<aed0n7__Product_Tax_Treatment__c> taxTreatments = [
            SELECT aed0n7__Product__c, aed0n7__Tax_Treatment__c 
            FROM aed0n7__Product_Tax_Treatment__c
            WHERE aed0n7__Product__c IN :expectedProductIds
            and aed0n7__Company__c IN :expectedCompanyIds
        ];

        
        // 8. Populate the map with tax treatments
        for (aed0n7__Product_Tax_Treatment__c taxTreatment : taxTreatments) {
            Id productId = taxTreatment.aed0n7__Product__c;

            // If the product is already in the map, add this tax treatment to its list
            if (!productTaxTreatmentMapByProduct.containsKey(productId)) {
                productTaxTreatmentMapByProduct.put(productId, new List<aed0n7__Product_Tax_Treatment__c>());
            }

            // Add the current tax treatment to the list for this product
            productTaxTreatmentMapByProduct.get(productId).add(taxTreatment);
        }
    
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
    @isTest
	public static void clientPaysheetControllerTest2a() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount.aedCn7__Client_VAT_Number__c = '123456';
        objAccount.aedCn7__VAT_Registered__c = 'VAT Registered';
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
        objAccount1.Bank_Account_No__c= '12445678';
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
        
        Account acc = [Select Id, Name, Generate_ID__c,Generate_ID_Prod__c from Account where Id =: objAccount1.Id WITH SECURITY_ENFORCED LIMIT 1];
        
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
        paysheetObj.G_Number__c = acc.Generate_ID_Prod__c;
        paysheetObj.Fee_Invoice_created__c = false;
        paysheetObj.Sales_Invoice_created__c = true;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        system.debug(objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Income_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
        aedCn7__Client_Fee_Invoice_Transactions__c objSITrans = new aedCn7__Client_Fee_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientFeeSI();
          
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'FI'));
        
        clientPaysheetGenerateTransactions.calcNR(paysheetList);
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
     @isTest
	public static void clientPaysheetControllerTest2b() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount.aedCn7__Client_VAT_Number__c = '123456';
        objAccount.aedCn7__VAT_Registered__c = 'VAT Registered';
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
        objAccount1.Bank_Account_No__c= '12332678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        objAccount1.aedCn7__VAT_Registered__c = 'VAT Registered';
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
        
        Account acc = [Select Id, Name, Generate_ID__c,Generate_ID_Prod__c from Account where Id =: objAccount1.Id WITH SECURITY_ENFORCED LIMIT 1];
        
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
        paysheetObj.G_Number__c = acc.Generate_ID_Prod__c;
        paysheetObj.Fee_Invoice_created__c = false;
        paysheetObj.Sales_Invoice_created__c = true;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        system.debug(objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Income_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
        aedCn7__Client_Fee_Invoice_Transactions__c objSITrans = new aedCn7__Client_Fee_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientFeeSI();
          
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'FI'));
        
        clientPaysheetGenerateTransactions.calcNR(paysheetList);
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
     @isTest
	public static void clientPaysheetControllerTest2c() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount.aedCn7__Client_VAT_Number__c = '123456';
        objAccount.aedCn7__VAT_Registered__c = 'VAT Registered';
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
        objAccount1.aedCn7__VAT_Registered__c = 'VAT Registered';
        objAccount1.Bank_Account_No__c= '12342678';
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
        objProduct1.Is_Accountancy__c = true;
        insert objProduct1;
        
        Account acc = [Select Id, Name, Generate_ID__c,Generate_ID_Prod__c from Account where Id =: objAccount1.Id WITH SECURITY_ENFORCED LIMIT 1];
        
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
        paysheetObj.G_Number__c = acc.Generate_ID_Prod__c;
        paysheetObj.Fee_Invoice_created__c = false;
        paysheetObj.Sales_Invoice_created__c = true;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        system.debug(objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Income_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
        aedCn7__Client_Fee_Invoice_Transactions__c objSITrans = new aedCn7__Client_Fee_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientFeeSI();
          
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'FI'));
        
        clientPaysheetGenerateTransactions.calcNR(paysheetList);
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
     @isTest
	public static void clientPaysheetControllerTest2d() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount.aedCn7__Client_VAT_Number__c = '123456';
        objAccount.aedCn7__VAT_Registered__c = 'VAT Registered';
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
        objAccount1.aedCn7__VAT_Registered__c = 'VAT Registered';
        objAccount1.Bank_Account_No__c= '22345678';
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
        objProduct1.Is_Accountancy__c = false;
        insert objProduct1;
        
        Account acc = [Select Id, Name, Generate_ID__c,Generate_ID_Prod__c from Account where Id =: objAccount1.Id WITH SECURITY_ENFORCED LIMIT 1];
        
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
        paysheetObj.G_Number__c = acc.Generate_ID_Prod__c;
        paysheetObj.Fee_Invoice_created__c = false;
        paysheetObj.Sales_Invoice_created__c = true;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        system.debug(objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Income_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
        aedCn7__Client_Fee_Invoice_Transactions__c objSITrans = new aedCn7__Client_Fee_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientFeeSI();
          
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'FI'));
        
        clientPaysheetGenerateTransactions.calcNR(paysheetList);
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
     @isTest
	public static void clientPaysheetControllerTest2e() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount.aedCn7__Client_VAT_Number__c = '123456';
        objAccount.aedCn7__VAT_Registered__c = 'VAT Registered';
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
        objAccount1.aedCn7__VAT_Registered__c = 'Not Registered';
        objAccount1.Bank_Account_No__c= '13345678';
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
        objProduct1.Is_Accountancy__c = false;
        insert objProduct1;
        
        Account acc = [Select Id, Name, Generate_ID__c,Generate_ID_Prod__c from Account where Id =: objAccount1.Id WITH SECURITY_ENFORCED LIMIT 1];
        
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
        paysheetObj.G_Number__c = acc.Generate_ID_Prod__c;
        paysheetObj.Fee_Invoice_created__c = false;
        paysheetObj.Sales_Invoice_created__c = true;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Fee_Invoice_Header__c objsiHeader = new aedCn7__Client_Fee_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        system.debug(objsiHeader.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objUserCompany.aed0n7__Current_Logged_In_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objTaxTreatment.Id,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = objProduct.Id,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
        aedCn7__Client_Fee_Invoice_Transactions__c objSITrans = new aedCn7__Client_Fee_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Fee_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientFeeSI();
          
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'FI'));
        
        clientPaysheetGenerateTransactions.calcNR(paysheetList);
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
    @isTest
	public static void clientPaysheetControllerTest1a() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount1.aedCn7__VAT_Registered__c = 'VAT Registered';
        //objAccount1.aedCn7__Client_VAT_Number__c = '123456';
        objAccount1.Bank_Account_No__c= '21345678';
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
        paysheetObj.Income_1__c = objProduct.Id;
        paysheetObj.Income_1_Quantity__c = 1;
        paysheetObj.Income_1_Price__c = 100;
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
        paysheetObj.Deduction_1__c = objProduct1.Id;
        paysheetObj.Deduction_1_Quantity__c = 1;
        paysheetObj.Deduction_1_Price__c = 100;
        paysheetObj.Deduction_2__c = objProduct1.Id;
        paysheetObj.Deduction_2_Quantity__c = 1;
        paysheetObj.Deduction_2_Price__c = 100;
        paysheetObj.Deduction_3__c = objProduct1.Id;
        paysheetObj.Deduction_3_Quantity__c = 1;
        paysheetObj.Deduction_3_Price__c = 100;
        paysheetObj.Deduction_4__c = objProduct1.Id;
        paysheetObj.Deduction_4_Quantity__c = 1;
        paysheetObj.Deduction_4_Price__c = 100;
        paysheetObj.Deduction_5__c = objProduct1.Id;
        paysheetObj.Deduction_5_Quantity__c = 1;
        paysheetObj.Deduction_5_Price__c = 100;
        paysheetObj.Deduction_6__c = objProduct1.Id;
        paysheetObj.Deduction_6_Quantity__c = 1;
        paysheetObj.Deduction_6_Price__c = 100;
        paysheetObj.Deduction_7__c = objProduct1.Id;
        paysheetObj.Deduction_7_Quantity__c = 1;
        paysheetObj.Deduction_7_Price__c = 100;
        paysheetObj.Deduction_8__c = objProduct1.Id;
        paysheetObj.Deduction_8_Quantity__c = 1;
        paysheetObj.Deduction_8_Price__c = 100;
        paysheetObj.Deduction_9__c = objProduct1.Id;
        paysheetObj.Deduction_9_Quantity__c = 1;
        paysheetObj.Deduction_9_Price__c = 100;
        paysheetObj.Deduction_10__c = objProduct1.Id;
        paysheetObj.Deduction_10_Quantity__c = 1;
        paysheetObj.Deduction_10_Price__c = 100;
        paysheetObj.Deduction_11__c = objProduct1.Id;
        paysheetObj.Deduction_11_Quantity__c = 1;
        paysheetObj.Deduction_11_Price__c = 100;
        paysheetObj.Deduction_12__c = objProduct1.Id;
        paysheetObj.Deduction_12_Quantity__c = 1;
        paysheetObj.Deduction_12_Price__c = 100;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        Invoicing_Configuration__c inc1a = new Invoicing_Configuration__c();
        inc1a.Name = 'Deduction 1';
        inc1a.Income_Deduction__c = 'Deduction_1__c';
        inc1a.Is_Income__c = true;
        inc1a.Is_Deduction__c = true;
        inc1a.Create_Purchase_Invoice__c = true;
        incList.add(inc1a);
        
        Invoicing_Configuration__c inc2a = new Invoicing_Configuration__c();
        inc2a.Name = 'Deduction 2';
        inc2a.Income_Deduction__c = 'Deduction_2__c';
        inc2a.Is_Income__c = true;
        inc2a.Is_Deduction__c = true;
        inc2a.Create_Purchase_Invoice__c = true;
        incList.add(inc2a);
        
        Invoicing_Configuration__c inc3a = new Invoicing_Configuration__c();
        inc3a.Name = 'Deduction 3';
        inc3a.Income_Deduction__c = 'Deduction_3__c';
        inc3a.Is_Income__c = true;
        inc3a.Is_Deduction__c = true;
        inc3a.Create_Purchase_Invoice__c = true;
        incList.add(inc3a);
        
        Invoicing_Configuration__c inc4a = new Invoicing_Configuration__c();
        inc4a.Name = 'Deduction 4';
        inc4a.Income_Deduction__c = 'Deduction_4__c';
        inc4a.Is_Income__c = true;
        inc4a.Is_Deduction__c = true;
        inc4a.Create_Purchase_Invoice__c = true;
        incList.add(inc4a);
        
        Invoicing_Configuration__c inc5a = new Invoicing_Configuration__c();
        inc5a.Name = 'Deduction 5';
        inc5a.Income_Deduction__c = 'Deduction_5__c';
        inc5a.Is_Income__c = true;
        inc5a.Is_Deduction__c = true;
        inc5a.Create_Purchase_Invoice__c = true;
        incList.add(inc5a);
        
        Invoicing_Configuration__c inc6a = new Invoicing_Configuration__c();
        inc6a.Name = 'Deduction 6';
        inc6a.Income_Deduction__c = 'Deduction_6__c';
        inc6a.Is_Income__c = true;
        inc6a.Is_Deduction__c = true;
        inc6a.Create_Purchase_Invoice__c = true;
        incList.add(inc6a);
        
        Invoicing_Configuration__c inc7a = new Invoicing_Configuration__c();
        inc7a.Name = 'Deduction 7';
        inc7a.Income_Deduction__c = 'Deduction_7__c';
        inc7a.Is_Income__c = true;
        inc7a.Is_Deduction__c = true;
        inc7a.Create_Purchase_Invoice__c = true;
        incList.add(inc7a);
        
        Invoicing_Configuration__c inc8a = new Invoicing_Configuration__c();
        inc8a.Name = 'Deduction 8';
        inc8a.Income_Deduction__c = 'Deduction_8__c';
        inc8a.Is_Income__c = true;
        inc8a.Is_Deduction__c = true;
        inc8a.Create_Purchase_Invoice__c = true;
        incList.add(inc8a);
        
        Invoicing_Configuration__c inc9a = new Invoicing_Configuration__c();
        inc9a.Name = 'Deduction 9';
        inc9a.Income_Deduction__c = 'Deduction_9__c';
        inc9a.Is_Income__c = true;
        inc9a.Is_Deduction__c = true;
        inc9a.Create_Purchase_Invoice__c = true;
        incList.add(inc9a);
        
        Invoicing_Configuration__c inc10a = new Invoicing_Configuration__c();
        inc10a.Name = 'Deduction 10';
        inc10a.Income_Deduction__c = 'Deduction_10__c';
        inc10a.Is_Income__c = true;
        inc10a.Is_Deduction__c = true;
        inc10a.Create_Purchase_Invoice__c = true;
        incList.add(inc10a);
        
        Invoicing_Configuration__c inc11a = new Invoicing_Configuration__c();
        inc11a.Name = 'Deduction 11';
        inc11a.Income_Deduction__c = 'Deduction_11__c';
        inc11a.Is_Income__c = true;
        inc11a.Is_Deduction__c = true;
        inc11a.Create_Purchase_Invoice__c = true;
        incList.add(inc11a);
        
        Invoicing_Configuration__c inc12a = new Invoicing_Configuration__c();
        inc12a.Name = 'Deduction 12';
        inc12a.Income_Deduction__c = 'Deduction_12__c';
        inc12a.Is_Income__c = true;
        inc12a.Is_Deduction__c = true;
        inc12a.Create_Purchase_Invoice__c = true;
        incList.add(inc12a); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__Client_Account_Lookup__c = paysheetObj.Client_Account__c;
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Sales_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
      
        aed0n7__VAT__c objVat1 =  new aed0n7__VAT__c(Name = 'X',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objUserCompany.aed0n7__Current_Logged_In_Company__c,
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat1;
                
        system.debug('Company: '+objUserCompany.aed0n7__Current_Logged_In_Company__c);
        system.debug('objVat1: '+objVat1.Id + ' ' + objVat1.Name);
       
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objUserCompany.aed0n7__Current_Logged_In_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objTaxTreatment.Id,
                                                                            aed0n7__VAT_Code__c = objVat1.Id,
                                                                            aed0n7__Product__c = objProduct.Id,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        
        List<aedCn7__Client_Sales_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Sales_Invoice_Transactions__c>();
        aedCn7__Client_Sales_Invoice_Transactions__c objSITrans = new aedCn7__Client_Sales_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Sales_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        objSITrans.aedCn7__CL_Sale_VAT__c = objVat1.Id;
        lstSITrans.add(objSITrans);
        
        aedCn7__Client_Sales_Invoice_Transactions__c objSITrans1 = new aedCn7__Client_Sales_Invoice_Transactions__c();
        objSITrans1.aedCn7__CL_Company__c = objComp.ID;
        objSITrans1.aedCn7__Client_Sales_Invoice_Header__c = objsiHeader.Id;
        objSITrans1.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans1.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans1.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans1.aedCn7__CL_Discount__c = 1;
        objSITrans1.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans1.aedCn7__CL_Unit_Price__c = paysheetObj.Deduction_1_Price__c;
        objSITrans1.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans1.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans1.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans1.aedCn7__CL_Quantity__c = paysheetObj.Deduction_1_Quantity__c;
        objSITrans1.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans1);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientSI();
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'KI'));    
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
    @isTest
	public static void clientPaysheetControllerTest1b() {
    	Test.startTest();
        
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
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
        objAccount1.Bank_Account_No__c= '32345678';
        objAccount1.aedCn7__VAT_Registered__c = 'Not Registered';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        //objAccount1.aedCn7__Client_VAT_Number__c = '123456';
        objAccount1.recordtypeid=rt1[0].Id;
        insert objAccount1;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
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
        paysheetObj.Income_1__c = objProduct.Id;
        paysheetObj.Income_1_Quantity__c = 1;
        paysheetObj.Income_1_Price__c = 100;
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
        paysheetObj.Deduction_1__c = objProduct1.Id;
        paysheetObj.Deduction_1_Quantity__c = 1;
        paysheetObj.Deduction_1_Price__c = 100;
        paysheetObj.Deduction_2__c = objProduct1.Id;
        paysheetObj.Deduction_2_Quantity__c = 1;
        paysheetObj.Deduction_2_Price__c = 100;
        paysheetObj.Deduction_3__c = objProduct1.Id;
        paysheetObj.Deduction_3_Quantity__c = 1;
        paysheetObj.Deduction_3_Price__c = 100;
        paysheetObj.Deduction_4__c = objProduct1.Id;
        paysheetObj.Deduction_4_Quantity__c = 1;
        paysheetObj.Deduction_4_Price__c = 100;
        paysheetObj.Deduction_5__c = objProduct1.Id;
        paysheetObj.Deduction_5_Quantity__c = 1;
        paysheetObj.Deduction_5_Price__c = 100;
        paysheetObj.Deduction_6__c = objProduct1.Id;
        paysheetObj.Deduction_6_Quantity__c = 1;
        paysheetObj.Deduction_6_Price__c = 100;
        paysheetObj.Deduction_7__c = objProduct1.Id;
        paysheetObj.Deduction_7_Quantity__c = 1;
        paysheetObj.Deduction_7_Price__c = 100;
        paysheetObj.Deduction_8__c = objProduct1.Id;
        paysheetObj.Deduction_8_Quantity__c = 1;
        paysheetObj.Deduction_8_Price__c = 100;
        paysheetObj.Deduction_9__c = objProduct1.Id;
        paysheetObj.Deduction_9_Quantity__c = 1;
        paysheetObj.Deduction_9_Price__c = 100;
        paysheetObj.Deduction_10__c = objProduct1.Id;
        paysheetObj.Deduction_10_Quantity__c = 1;
        paysheetObj.Deduction_10_Price__c = 100;
        paysheetObj.Deduction_11__c = objProduct1.Id;
        paysheetObj.Deduction_11_Quantity__c = 1;
        paysheetObj.Deduction_11_Price__c = 100;
        paysheetObj.Deduction_12__c = objProduct1.Id;
        paysheetObj.Deduction_12_Quantity__c = 1;
        paysheetObj.Deduction_12_Price__c = 100;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<Invoicing_Configuration__c> incList = new List<Invoicing_Configuration__c>();
        Invoicing_Configuration__c inc1 = new Invoicing_Configuration__c();
        inc1.Name = 'Income 1';
        inc1.Income_Deduction__c = 'Income_1__c';
        inc1.Is_Income__c = true;
        inc1.Is_Deduction__c = true;
        inc1.Create_Purchase_Invoice__c = true;
        incList.add(inc1);
        
        Invoicing_Configuration__c inc2 = new Invoicing_Configuration__c();
        inc2.Name = 'Income 2';
        inc2.Income_Deduction__c = 'Income_2__c';
        inc2.Is_Income__c = true;
        inc2.Is_Deduction__c = true;
        inc2.Create_Purchase_Invoice__c = true;
        incList.add(inc2);
        
        Invoicing_Configuration__c inc3 = new Invoicing_Configuration__c();
        inc3.Name = 'Income 3';
        inc3.Income_Deduction__c = 'Income_3__c';
        inc3.Is_Income__c = true;
        inc3.Is_Deduction__c = true;
        inc3.Create_Purchase_Invoice__c = true;
        incList.add(inc3);
        
        Invoicing_Configuration__c inc4 = new Invoicing_Configuration__c();
        inc4.Name = 'Income 4';
        inc4.Income_Deduction__c = 'Income_4__c';
        inc4.Is_Income__c = true;
        inc4.Is_Deduction__c = true;
        inc4.Create_Purchase_Invoice__c = true;
        incList.add(inc4);
        
        Invoicing_Configuration__c inc5 = new Invoicing_Configuration__c();
        inc5.Name = 'Income 5';
        inc5.Income_Deduction__c = 'Income_5__c';
        inc5.Is_Income__c = true;
        inc5.Is_Deduction__c = true;
        inc5.Create_Purchase_Invoice__c = true;
        incList.add(inc5);
        
        Invoicing_Configuration__c inc6 = new Invoicing_Configuration__c();
        inc6.Name = 'Income 6';
        inc6.Income_Deduction__c = 'Income_6__c';
        inc6.Is_Income__c = true;
        inc6.Is_Deduction__c = true;
        inc6.Create_Purchase_Invoice__c = true;
        incList.add(inc6);
        
        Invoicing_Configuration__c inc7 = new Invoicing_Configuration__c();
        inc7.Name = 'Income 7';
        inc7.Income_Deduction__c = 'Income_7__c';
        inc7.Is_Income__c = true;
        inc7.Is_Deduction__c = true;
        inc7.Create_Purchase_Invoice__c = true;
        incList.add(inc7);
        
        Invoicing_Configuration__c inc8 = new Invoicing_Configuration__c();
        inc8.Name = 'Income 8';
        inc8.Income_Deduction__c = 'Income_8__c';
        inc8.Is_Income__c = true;
        inc8.Is_Deduction__c = true;
        inc8.Create_Purchase_Invoice__c = true;
        incList.add(inc8);
        
        Invoicing_Configuration__c inc9 = new Invoicing_Configuration__c();
        inc9.Name = 'Income 9';
        inc9.Income_Deduction__c = 'Income_9__c';
        inc9.Is_Income__c = true;
        inc9.Is_Deduction__c = true;
        inc9.Create_Purchase_Invoice__c = true;
        incList.add(inc9);
        
        Invoicing_Configuration__c inc10 = new Invoicing_Configuration__c();
        inc10.Name = 'Income 10';
        inc10.Income_Deduction__c = 'Income_10__c';
        inc10.Is_Income__c = true;
        inc10.Is_Deduction__c = true;
        inc10.Create_Purchase_Invoice__c = true;
        incList.add(inc10);
        
        Invoicing_Configuration__c inc11 = new Invoicing_Configuration__c();
        inc11.Name = 'Income 11';
        inc11.Income_Deduction__c = 'Income_11__c';
        inc11.Is_Income__c = true;
        inc11.Is_Deduction__c = true;
        inc11.Create_Purchase_Invoice__c = true;
        incList.add(inc11);
        
        Invoicing_Configuration__c inc12 = new Invoicing_Configuration__c();
        inc12.Name = 'Income 12';
        inc12.Income_Deduction__c = 'Income_12__c';
        inc12.Is_Income__c = true;
        inc12.Is_Deduction__c = true;
        inc12.Create_Purchase_Invoice__c = true;
        incList.add(inc12); 
        
        Invoicing_Configuration__c inc1a = new Invoicing_Configuration__c();
        inc1a.Name = 'Deduction 1';
        inc1a.Income_Deduction__c = 'Deduction_1__c';
        inc1a.Is_Income__c = true;
        inc1a.Is_Deduction__c = true;
        inc1a.Create_Purchase_Invoice__c = true;
        incList.add(inc1a);
        
        Invoicing_Configuration__c inc2a = new Invoicing_Configuration__c();
        inc2a.Name = 'Deduction 2';
        inc2a.Income_Deduction__c = 'Deduction_2__c';
        inc2a.Is_Income__c = true;
        inc2a.Is_Deduction__c = true;
        inc2a.Create_Purchase_Invoice__c = true;
        incList.add(inc2a);
        
        Invoicing_Configuration__c inc3a = new Invoicing_Configuration__c();
        inc3a.Name = 'Deduction 3';
        inc3a.Income_Deduction__c = 'Deduction_3__c';
        inc3a.Is_Income__c = true;
        inc3a.Is_Deduction__c = true;
        inc3a.Create_Purchase_Invoice__c = true;
        incList.add(inc3a);
        
        Invoicing_Configuration__c inc4a = new Invoicing_Configuration__c();
        inc4a.Name = 'Deduction 4';
        inc4a.Income_Deduction__c = 'Deduction_4__c';
        inc4a.Is_Income__c = true;
        inc4a.Is_Deduction__c = true;
        inc4a.Create_Purchase_Invoice__c = true;
        incList.add(inc4a);
        
        Invoicing_Configuration__c inc5a = new Invoicing_Configuration__c();
        inc5a.Name = 'Deduction 5';
        inc5a.Income_Deduction__c = 'Deduction_5__c';
        inc5a.Is_Income__c = true;
        inc5a.Is_Deduction__c = true;
        inc5a.Create_Purchase_Invoice__c = true;
        incList.add(inc5a);
        
        Invoicing_Configuration__c inc6a = new Invoicing_Configuration__c();
        inc6a.Name = 'Deduction 6';
        inc6a.Income_Deduction__c = 'Deduction_6__c';
        inc6a.Is_Income__c = true;
        inc6a.Is_Deduction__c = true;
        inc6a.Create_Purchase_Invoice__c = true;
        incList.add(inc6a);
        
        Invoicing_Configuration__c inc7a = new Invoicing_Configuration__c();
        inc7a.Name = 'Deduction 7';
        inc7a.Income_Deduction__c = 'Deduction_7__c';
        inc7a.Is_Income__c = true;
        inc7a.Is_Deduction__c = true;
        inc7a.Create_Purchase_Invoice__c = true;
        incList.add(inc7a);
        
        Invoicing_Configuration__c inc8a = new Invoicing_Configuration__c();
        inc8a.Name = 'Deduction 8';
        inc8a.Income_Deduction__c = 'Deduction_8__c';
        inc8a.Is_Income__c = true;
        inc8a.Is_Deduction__c = true;
        inc8a.Create_Purchase_Invoice__c = true;
        incList.add(inc8a);
        
        Invoicing_Configuration__c inc9a = new Invoicing_Configuration__c();
        inc9a.Name = 'Deduction 9';
        inc9a.Income_Deduction__c = 'Deduction_9__c';
        inc9a.Is_Income__c = true;
        inc9a.Is_Deduction__c = true;
        inc9a.Create_Purchase_Invoice__c = true;
        incList.add(inc9a);
        
        Invoicing_Configuration__c inc10a = new Invoicing_Configuration__c();
        inc10a.Name = 'Deduction 10';
        inc10a.Income_Deduction__c = 'Deduction_10__c';
        inc10a.Is_Income__c = true;
        inc10a.Is_Deduction__c = true;
        inc10a.Create_Purchase_Invoice__c = true;
        incList.add(inc10a);
        
        Invoicing_Configuration__c inc11a = new Invoicing_Configuration__c();
        inc11a.Name = 'Deduction 11';
        inc11a.Income_Deduction__c = 'Deduction_11__c';
        inc11a.Is_Income__c = true;
        inc11a.Is_Deduction__c = true;
        inc11a.Create_Purchase_Invoice__c = true;
        incList.add(inc11a);
        
        Invoicing_Configuration__c inc12a = new Invoicing_Configuration__c();
        inc12a.Name = 'Deduction 12';
        inc12a.Income_Deduction__c = 'Deduction_12__c';
        inc12a.Is_Income__c = true;
        inc12a.Is_Deduction__c = true;
        inc12a.Create_Purchase_Invoice__c = true;
        incList.add(inc12a); 
        
        insert incList;
        paysheetObj = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Pay_Date__c,Status__c,Time_Period__c,
                                        Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Sales_Account1__c, Income_2__r.aed0n7__Sales_Account1__c, Income_3__r.aed0n7__Sales_Account1__c, Income_4__r.aed0n7__Sales_Account1__c, Income_5__r.aed0n7__Sales_Account1__c,
                                        Income_6__r.aed0n7__Sales_Account1__c, Income_7__r.aed0n7__Sales_Account1__c, Income_8__r.aed0n7__Sales_Account1__c, Income_9__r.aed0n7__Sales_Account1__c, Income_10__r.aed0n7__Sales_Account1__c,
                                        Income_11__r.aed0n7__Sales_Account1__c, Income_12__r.aed0n7__Sales_Account1__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,
                                        Deduction_1__r.aed0n7__Product_Type__c,Deduction_2__r.aed0n7__Product_Type__c,Deduction_3__r.aed0n7__Product_Type__c,Deduction_4__r.aed0n7__Product_Type__c,
                                        Deduction_5__r.aed0n7__Product_Type__c,Deduction_6__r.aed0n7__Product_Type__c,Deduction_7__r.aed0n7__Product_Type__c,Deduction_8__r.aed0n7__Product_Type__c,
                                        Deduction_9__r.aed0n7__Product_Type__c,Deduction_10__r.aed0n7__Product_Type__c,Deduction_11__r.aed0n7__Product_Type__c,Deduction_12__r.aed0n7__Product_Type__c
            from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED LIMIT 1];
        
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__Client_Account_Lookup__c = paysheetObj.Client_Account__c;
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        insert objsiHeader;
        
        system.debug(objAccount1.aed0n7__Tax_Treatment__c);
        objsiHeader = [select Id, Name, aedCn7__CL_Company__c,aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c from aedCn7__Client_Sales_Invoice_Header__c where Id =: objsiHeader.ID WITH SECURITY_ENFORCED];
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        aed0n7__VAT__c objVat1 =  new aed0n7__VAT__c(Name = 'X',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat1;
        
        system.debug(objsiHeader.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c);
        
        aed0n7__Product_Tax_Treatment__c objPTTSales = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Income_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales;
        
        aed0n7__Product_Tax_Treatment__c objPTTSales1 = new aed0n7__Product_Tax_Treatment__c(aed0n7__Company__c = objsiHeader.aedCn7__CL_Company__c,
                                                                            aed0n7__Tax_Legislation__c = objTaxLegislation.Id,
                                                                            aed0n7__Tax_Treatment__c = objsiHeader.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c,
                                                                            aed0n7__VAT_Code__c = objVat.Id,
                                                                            aed0n7__Product__c = paysheetObj.Deduction_1__c,
                                                                            aed0n7__Product_Type__c = 'Purchases');
        insert objPTTSales1;
        
        
        List<aedCn7__Client_Sales_Invoice_Transactions__c> lstSITrans = new List<aedCn7__Client_Sales_Invoice_Transactions__c>();
        aedCn7__Client_Sales_Invoice_Transactions__c objSITrans = new aedCn7__Client_Sales_Invoice_Transactions__c();
        objSITrans.aedCn7__CL_Company__c = objComp.ID;
        objSITrans.aedCn7__Client_Sales_Invoice_Header__c = objsiHeader.Id;
        objSITrans.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans.aedCn7__CL_Discount__c = 1;
        objSITrans.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans.aedCn7__CL_Unit_Price__c = paysheetObj.Income_1_Price__c;
        objSITrans.aedCn7__CL_Sale_VAT__c = objPTTSales.aed0n7__VAT_Code__c;
        objSITrans.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans.aedCn7__CL_Quantity__c = paysheetObj.Income_1_Quantity__c;
        objSITrans.aedCn7__CL_Paid_Amount__c = 20;
        objSITrans.aedCn7__CL_Sale_VAT__c = objVat.Id;
        lstSITrans.add(objSITrans);
        
        aedCn7__Client_Sales_Invoice_Transactions__c objSITrans1 = new aedCn7__Client_Sales_Invoice_Transactions__c();
        objSITrans1.aedCn7__CL_Company__c = objComp.ID;
        objSITrans1.aedCn7__Client_Sales_Invoice_Header__c = objsiHeader.Id;
        objSITrans1.aedCn7__CL_Nominal_Code__c = objcoa2.Id;
        objSITrans1.aedCn7__CL_Currency_Exchange_Rate__c = 1.22;
        objSITrans1.aedCn7__CL_Currency__c = objCurrency.Id;
        objSITrans1.aedCn7__CL_Discount__c = 1;
        objSITrans1.aedCn7__CL_Tax_Rate__c = 5;
        objSITrans1.aedCn7__CL_Unit_Price__c = paysheetObj.Deduction_1_Price__c;
        objSITrans1.aedCn7__CL_Sale_VAT__c = objPTTSales1.aed0n7__VAT_Code__c;
        objSITrans1.aedCn7__CL_Product__c = paysheetObj.Income_1__c;
        objSITrans1.aedCn7__CL_Customer_Reference__c = 'OPT01';
        objSITrans1.aedCn7__CL_Quantity__c = paysheetObj.Deduction_1_Quantity__c;
        objSITrans1.aedCn7__CL_Paid_Amount__c = 20;
        lstSITrans.add(objSITrans1);
        insert lstSITrans;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
        stdSetController.setSelected(paysheetList);
        clientPaysheetController ext = new clientPaysheetController(stdSetController);
        ext.postClientSI();
        Database.executeBatch(new clientPaysheetTransactionsBatch(paysheetList, 'KI'));    
        Test.stopTest();
        System.assertEquals(date.today(),paysheetObj.Pay_Date__c );
	}
    
    // Helper method to create a Company record
    public static Account createClientAccount(String vatRegistered, String vatNumber, Id companyId) {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom', 
                                                                      aed0n7__Short_Code__c = '1');
        insert objTaxLegislation;
        aed0n7__Company__c objComp = new aed0n7__Company__c();
        objComp.Name = 'Test Comp';
        objComp.aed0n7__VAT_Period_covered_by_the_return__c = 'Quarterly';
        //objComp.Financial_Year__c = '2019';
        objComp.aed0n7__Tax_Legislation__c = objTaxLegislation.id;
        insert objComp;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
        Account clientAccount = new Account(
            Name = 'Test Client Account',
            aedCn7__VAT_Registered__c = vatRegistered,
            aedCn7__Client_VAT_Number__c = vatNumber,
            aed0n7__Company__c = objComp.Id,
            //aed0n7__Nominal_Code__c = objcoa11.Id,
            aed0n7__VAT_Treatment__c ='UK',
            aed0n7__Tax_Treatment__c =objTaxTreatment.Id,
            aed0n7__Account_Type__c = 'Customer',
            AccountNumber = 'TA1234',
            //aed0n7__Preferred_Currency1__c = objCurrency.id,
            //aed0n7__Currency__c = objCurrency.id,
            aed0n7__Email__c = 'test@companyname.com',
            Bank_Account_No__c= '12345678',
            Emergency_Contract_Telephone_Number__c= '01234567891',
        	Sort_Code__c = '123456'
        );
        insert clientAccount;
        return clientAccount;
    }

    // Helper method to create a Product Tax Treatment record
    public static aed0n7__Product_Tax_Treatment__c createProductTaxTreatment(Id companyId, Id productId, Id vatCodeId) {
         aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United King2dom', 
                                                                      aed0n7__Short_Code__c = '2');
        insert objTaxLegislation;
       
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
        
        aed0n7__Product_Tax_Treatment__c taxTreatment = new aed0n7__Product_Tax_Treatment__c(
            aed0n7__Company__c = companyId,
            aed0n7__Product__c = productId,
            aed0n7__VAT_Code__c = vatCodeId,
            aed0n7__Tax_Treatment__c = objTaxTreatment.Id,
            aed0n7__Tax_Legislation__c = objTaxLegislation.Id
        );
        insert taxTreatment;
        return taxTreatment;
    }

    // Helper method to create a VAT record
    public static aed0n7__VAT__c createVATRecord(Decimal vatRate) {
        aed0n7__VAT__c vatRecord = new aed0n7__VAT__c(
            aed0n7__Rate__c = vatRate,
            aed0n7__Description__c = 'Sales VAT',
            aed0n7__Additional_Category__c = 'Not Applicable',
            aed0n7__Category__c = 'Lower Rate'
        );
        insert vatRecord;
        return vatRecord;
    }

    @isTest
    public static void testPaySheetTrigger() {
        // Step 1: Create a Company record (since Company is a reference field)
        Account company = new Account(
            Name = 'Test Company',Bank_Account_No__c= '12345678',
            Emergency_Contract_Telephone_Number__c= '01234567891',
        	Sort_Code__c = '123456'
        );
        insert company;

        // Step 2: Create test data for Client Account (Account) referencing the created Company record
        Account clientAccount = createClientAccount('VAT Registered', 'VAT123', company.Id);

        // Step 3: Create a Product (for the paysheet to reference)
        Product2 product = new Product2(
            Name = 'Test Product', 
            IsActive = true
        );
        insert product;

        // Step 4: Create a VAT record
        aed0n7__VAT__c vatRecord = createVATRecord(15.0);

        // Step 5: Create Product Tax Treatment record
        aed0n7__Product_Tax_Treatment__c taxTreatment = createProductTaxTreatment(clientAccount.aed0n7__Company__c, product.Id, vatRecord.Id);

        // Step 6: Create Pay_Sheet__c record (with income and deduction fields)
        Pay_Sheet__c paySheet = new Pay_Sheet__c(
            Client_Account__c = clientAccount.Id,
            Income_1__c = product.Id, // linking income field to product
            Income_1_Net_Amount__c = 1000,
            Deduction_1__c = product.Id, // linking deduction field to product
            Deduction_1_Net_Amount__c = 500
        );

        // Insert Pay_Sheet__c record (this will trigger the trigger)
        insert paySheet;

        // Step 7: Retrieve the inserted paySheet record and verify VAT calculations
        paySheet = [SELECT Id, Income_1_VAT__c, Deduction_1_VAT__c, Income_2_VAT__c, Deduction_2_VAT__c, 
                    Income_3_VAT__c, Deduction_3_VAT__c, Income_4_VAT__c, Deduction_4_VAT__c, 
                    Income_5_VAT__c, Deduction_5_VAT__c, Income_6_VAT__c, Deduction_6_VAT__c, 
                    Income_7_VAT__c, Deduction_7_VAT__c, Income_8_VAT__c, Deduction_8_VAT__c, 
                    Income_9_VAT__c, Deduction_9_VAT__c, Income_10_VAT__c, Deduction_10_VAT__c,
                    Income_11_VAT__c, Deduction_11_VAT__c, Income_12_VAT__c, Deduction_12_VAT__c
                    FROM Pay_Sheet__c 
                    WHERE Id = :paySheet.Id];

        // Assert the VAT values are calculated correctly for all Income and Deduction fields
        Decimal expectedIncomeVat = (1000 * 15.0) / 100; // VAT rate of 15%
        Decimal expectedDeductionVat = (500 * 15.0) / 100; // VAT rate of 15%

        // Assert for income and deduction VAT values
        System.assertEquals(expectedIncomeVat, paySheet.Income_1_VAT__c, 'Income VAT should be calculated correctly for Income_1');
        System.assertEquals(expectedDeductionVat, paySheet.Deduction_1_VAT__c, 'Deduction VAT should be calculated correctly for Deduction_1');
    }

    // Test case where the Client Account is not VAT registered
    @isTest
    public static void testNonVATRegisteredClient() {
        // Step 1: Create a Company record (since Company is a reference field)
        Account company = new Account(
            Name = 'Test Company',
            Bank_Account_No__c= '12345678',
            Emergency_Contract_Telephone_Number__c= '01234567891',
        	Sort_Code__c = '123456'
        );
        insert company;

        // Step 2: Create test data for Client Account (Account) - Non VAT Registered
        Account clientAccount = createClientAccount('Not Registered', null, company.Id);

        // Step 3: Create a Product
        Product2 product = new Product2(
            Name = 'Test Product', 
            IsActive = true
        );
        insert product;

        // Step 4: Create Pay_Sheet__c record (with income and deduction fields)
        Pay_Sheet__c paySheet = new Pay_Sheet__c(
            Client_Account__c = clientAccount.Id,
            Income_1__c = product.Id,
            Income_1_Net_Amount__c = 1000,
            Deduction_1__c = product.Id,
            Deduction_1_Net_Amount__c = 500
        );

        // Insert Pay_Sheet__c record
        insert paySheet;

        // Step 5: Retrieve the inserted paySheet record and verify VAT fields
        paySheet = [SELECT Id, Income_1_VAT__c, Deduction_1_VAT__c FROM Pay_Sheet__c WHERE Id = :paySheet.Id];

        // Assert that VAT is 0 for both income and deduction
        System.assertEquals(0, paySheet.Income_1_VAT__c, 'Income VAT should be 0 for Non-VAT registered client');
        System.assertEquals(0, paySheet.Deduction_1_VAT__c, 'Deduction VAT should be 0 for Non-VAT registered client');
    }
    
}