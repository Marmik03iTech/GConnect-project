@isTest
public class clientRemittanceCreateTest {
@isTest
	public static void unpostSalesInvoiceTest() {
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
        objcoa.Name = 'Test CzfOA';
        objcoa.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa;
        
        aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Chart_Of_Accounts__c objcoa1 = new aed0n7__Chart_Of_Accounts__c();
        objcoa1.aed0n7__Nominal_Code__c = 5001;
        objcoa1.Name = 'Test COhgA';
        objcoa1.aed0n7__Nominal_Account_UID__c = '7600';
        objcoa1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa1;
        
        aed0n7__Chart_Of_Accounts__c objcoa2 = new aed0n7__Chart_Of_Accounts__c();
        objcoa2.aed0n7__Nominal_Code__c = 5002;
        objcoa2.Name = 'Test adCOA';
        objcoa2.aed0n7__Nominal_Account_UID__c = '9880';
        objcoa2.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5003;
        objcoa3.Name = 'Test COAfd';
        objcoa3.aed0n7__Nominal_Account_UID__c = '9800';
        objcoa3.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa3;
        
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

        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = true;
        insert objProduct;
        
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
        objAccount1.aed0n7__Account_Type__c = 'Customer';
        objAccount1.AccountNumber = 'TA1234';
        objAccount1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount1.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount1.aed0n7__Currency__c = objCurrency.id;
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        objAccount1.recordtypeid=rt1[0].Id;
        objAccount1.aedCn7__Client_VAT_Number__c= '123456';
        objAccount1.aedCn7__VAT_Registered__c= 'VAT Registered';
        objAccount1.Bank_Account_No__c= '32345678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        insert objAccount1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Generate_Product__c = objProduct.Id;
        paysheetObj.Generate_Product_Quantity__c = 1;
        paysheetObj.Generate_Product_Price__c = 100;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
  		stdSetController.setSelected(paysheetList);
        clientRemittanceBulkCreate ext = new clientRemittanceBulkCreate(stdSetController);
        ext.selectedDate = date.today();
        ext.selectedJournalDescription = 'test';
        ext.generateKM();
    }
    
   
    @isTest
	public static void unpostSalesInvoiceTest1() {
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
        objcoa.Name = 'Test CzfOA';
        objcoa.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa;
        
        aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Chart_Of_Accounts__c objcoa1 = new aed0n7__Chart_Of_Accounts__c();
        objcoa1.aed0n7__Nominal_Code__c = 5001;
        objcoa1.Name = 'Test COhgA';
        objcoa1.aed0n7__Nominal_Account_UID__c = '7600';
        objcoa1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa1;
        
        aed0n7__Chart_Of_Accounts__c objcoa2 = new aed0n7__Chart_Of_Accounts__c();
        objcoa2.aed0n7__Nominal_Code__c = 5002;
        objcoa2.Name = 'Test adCOA';
        objcoa2.aed0n7__Nominal_Account_UID__c = '9880';
        objcoa2.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5003;
        objcoa3.Name = 'Test COAfd';
        objcoa3.aed0n7__Nominal_Account_UID__c = '9800';
        objcoa3.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa3;
        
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

        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = true;
        insert objProduct;
        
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
        objAccount1.aed0n7__Account_Type__c = 'Customer';
        objAccount1.AccountNumber = 'TA1234';
        objAccount1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount1.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount1.aed0n7__Currency__c = objCurrency.id;
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        objAccount1.recordtypeid=rt1[0].Id;
        objAccount1.aedCn7__VAT_Registered__c= 'VAT Registered';
        objAccount1.Bank_Account_No__c= '42345678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        insert objAccount1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Generate_Product__c = objProduct.Id;
        paysheetObj.Generate_Product_Quantity__c = 1;
        paysheetObj.Generate_Product_Price__c = 100;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
  		stdSetController.setSelected(paysheetList);
        clientRemittanceBulkCreate ext = new clientRemittanceBulkCreate(stdSetController);
        ext.selectedDate = date.today();
        ext.selectedJournalDescription = 'test';
        ext.generateKM();
    }
    
    @isTest
	public static void unpostSalesInvoiceTest2() {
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
        objcoa.Name = 'Test CzfOA';
        objcoa.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa;
        
        aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Chart_Of_Accounts__c objcoa1 = new aed0n7__Chart_Of_Accounts__c();
        objcoa1.aed0n7__Nominal_Code__c = 5001;
        objcoa1.Name = 'Test COhgA';
        objcoa1.aed0n7__Nominal_Account_UID__c = '7600';
        objcoa1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa1;
        
        aed0n7__Chart_Of_Accounts__c objcoa2 = new aed0n7__Chart_Of_Accounts__c();
        objcoa2.aed0n7__Nominal_Code__c = 5002;
        objcoa2.Name = 'Test adCOA';
        objcoa2.aed0n7__Nominal_Account_UID__c = '9880';
        objcoa2.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5003;
        objcoa3.Name = 'Test COAfd';
        objcoa3.aed0n7__Nominal_Account_UID__c = '9800';
        objcoa3.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa3;
        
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

        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = true;
        insert objProduct;
        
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
        objAccount1.aed0n7__Account_Type__c = 'Customer';
        objAccount1.AccountNumber = 'TA1234';
        objAccount1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount1.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount1.aed0n7__Currency__c = objCurrency.id;
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        objAccount1.recordtypeid=rt1[0].Id;
        objAccount1.aedCn7__VAT_Registered__c= 'Not Registered';
        objAccount1.Bank_Account_No__c= '12445678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        insert objAccount1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Generate_Product__c = objProduct.Id;
        paysheetObj.Generate_Product_Quantity__c = 1;
        paysheetObj.Generate_Product_Price__c = 100;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
  		stdSetController.setSelected(paysheetList);
        clientRemittanceBulkCreate ext = new clientRemittanceBulkCreate(stdSetController);
        ext.selectedDate = date.today();
        ext.selectedJournalDescription = 'test';
        ext.generateKM();
    }
    
    @isTest
	public static void unpostSalesInvoiceTest3() {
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
        objcoa.Name = 'Test CzfOA';
        objcoa.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa;
        
        aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Chart_Of_Accounts__c objcoa1 = new aed0n7__Chart_Of_Accounts__c();
        objcoa1.aed0n7__Nominal_Code__c = 5001;
        objcoa1.Name = 'Test COhgA';
        objcoa1.aed0n7__Nominal_Account_UID__c = '7600';
        objcoa1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa1;
        
        aed0n7__Chart_Of_Accounts__c objcoa2 = new aed0n7__Chart_Of_Accounts__c();
        objcoa2.aed0n7__Nominal_Code__c = 5002;
        objcoa2.Name = 'Test adCOA';
        objcoa2.aed0n7__Nominal_Account_UID__c = '9880';
        objcoa2.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5003;
        objcoa3.Name = 'Test COAfd';
        objcoa3.aed0n7__Nominal_Account_UID__c = '9800';
        objcoa3.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa3;
        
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

        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = false;
        insert objProduct;
        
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
        objAccount.recordtypeid=AccountRecordTypeInfo.get('Main Contractor').getRecordTypeId();
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c = '123456';
        insert objAccount;
        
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
        objAccount1.recordtypeid=rt1[0].Id;
        objAccount1.aedCn7__VAT_Registered__c= 'VAT Registered';
        objAccount1.Bank_Account_No__c= '12445678';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        insert objAccount1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Generate_Product__c = objProduct.Id;
        paysheetObj.Generate_Product_Quantity__c = 1;
        paysheetObj.Generate_Product_Price__c = 100;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
  		stdSetController.setSelected(paysheetList);
        clientRemittanceBulkCreate ext = new clientRemittanceBulkCreate(stdSetController);
        ext.selectedDate = date.today();
        ext.selectedJournalDescription = 'test';
        ext.generateKM();
    }
    
    @isTest
	public static void unpostSalesInvoiceTest4() {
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
        objcoa.Name = 'Test CzfOA';
        objcoa.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa;
        
        aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Chart_Of_Accounts__c objcoa1 = new aed0n7__Chart_Of_Accounts__c();
        objcoa1.aed0n7__Nominal_Code__c = 5001;
        objcoa1.Name = 'Test COhgA';
        objcoa1.aed0n7__Nominal_Account_UID__c = '7600';
        objcoa1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa1;
        
        aed0n7__Chart_Of_Accounts__c objcoa2 = new aed0n7__Chart_Of_Accounts__c();
        objcoa2.aed0n7__Nominal_Code__c = 5002;
        objcoa2.Name = 'Test adCOA';
        objcoa2.aed0n7__Nominal_Account_UID__c = '9880';
        objcoa2.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5003;
        objcoa3.Name = 'Test COAfd';
        objcoa3.aed0n7__Nominal_Account_UID__c = '9800';
        objcoa3.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa3;
        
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

        Product2 objProduct = new Product2();
        objProduct.Name = 'VAT Liability';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Product_Type__c = 'Purchases';
        objProduct.ProductCode = 'TP01';
        objProduct.aed0n7__Sales_Account1__c = objcoa.Id;
        objProduct.Is_Accountancy__c = false;
        insert objProduct;
        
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
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.recordtypeid=AccountRecordTypeInfo.get('Main Contractor').getRecordTypeId();
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c = '123456';
        insert objAccount;
        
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
        objAccount1.recordtypeid=rt1[0].Id;
        objAccount1.aedCn7__VAT_Registered__c= 'Not Registered';
        objAccount1.Bank_Account_No__c= '12345628';
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        insert objAccount1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetObj.Generate_Product__c = objProduct.Id;
        paysheetObj.Generate_Product_Quantity__c = 1;
        paysheetObj.Generate_Product_Price__c = 100;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
  		stdSetController.setSelected(paysheetList);
        clientRemittanceBulkCreate ext = new clientRemittanceBulkCreate(stdSetController);
        ext.selectedDate = date.today();
        ext.selectedJournalDescription = 'test';
        ext.generateKM();
    }
    
    @isTest
	public static void bulkPostKMFRSTest() {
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
        objcoa.Name = 'Test CzfOA';
        objcoa.aed0n7__Nominal_Account_UID__c = '8100';
        objcoa.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa;
        
        aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Chart_Of_Accounts__c objcoa1 = new aed0n7__Chart_Of_Accounts__c();
        objcoa1.aed0n7__Nominal_Code__c = 5001;
        objcoa1.Name = 'Test COhgA';
        objcoa1.aed0n7__Nominal_Account_UID__c = '9670';
        objcoa1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa1;
        
        aed0n7__Chart_Of_Accounts__c objcoa2 = new aed0n7__Chart_Of_Accounts__c();
        objcoa2.aed0n7__Nominal_Code__c = 5002;
        objcoa2.Name = 'Test adCOA';
        objcoa2.aed0n7__Nominal_Account_UID__c = '9800';
        objcoa2.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa2;
        
        aed0n7__Chart_Of_Accounts__c objcoa3 = new aed0n7__Chart_Of_Accounts__c();
        objcoa3.aed0n7__Nominal_Code__c = 5003;
        objcoa3.Name = 'Test COAfd';
        objcoa3.aed0n7__Nominal_Account_UID__c = '8130';
        objcoa3.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa3;
        
        aed0n7__Chart_Of_Accounts__c objcoa4 = new aed0n7__Chart_Of_Accounts__c();
        objcoa4.aed0n7__Nominal_Code__c = 5023;
        objcoa4.Name = 'Test COAdfnfd';
        objcoa4.aed0n7__Nominal_Account_UID__c = '9840';
        objcoa4.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c;
        insert objcoa4;
        
        aed0n7__Chart_Of_Accounts__c objcoa11 = new aed0n7__Chart_Of_Accounts__c();
        objcoa11.aed0n7__Nominal_Code__c = 4444;
        objcoa11.Name = 'Testing COA';
        objcoa11.aed0n7__Nominal_Account_UID__c = '8100';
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
        objAccount1.aed0n7__Account_Type__c = 'Customer';
        objAccount1.AccountNumber = 'TA1234';
        objAccount1.aed0n7__Company__c=objUserCompany.aed0n7__Current_Logged_In_Company__c; 
        objAccount1.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount1.aed0n7__Currency__c = objCurrency.id;
        objAccount1.aed0n7__Email__c = 'test@companyname.com';
        objAccount1.Pay_back_FRS_Income__c = true;
        objAccount1.Pay_back_VAT_Liability__c = true;
        objAccount1.Bank_Account_No__c= '12345478';
        objAccount1.recordtypeid=rt1[0].Id;
        objAccount1.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount1.Sort_Code__c = '123456';
        insert objAccount1;
        
        List<Pay_Sheet__c> paysheetList = new List<Pay_Sheet__c>();
        Pay_Sheet__c paysheetObj = new Pay_Sheet__c();
        paysheetObj.Pay_Date__c = date.today();
        paysheetObj.Main_Contractor__c = objAccount.Id;
        paysheetObj.Client_Account__c = objAccount1.Id;
        paysheetList.add(paysheetObj);
        insert paysheetList;
        
        List<aedCn7__Client_Sales_Invoice_Header__c> objsiList = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objUserCompany.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__CL_Posting_Status__c = 'Posted';
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Total_Gross__c = 1000;
        objsiHeader.Pay_Sheet__c = paysheetList[0].Id;
        objsiList.add(objsiHeader);
        insert objsiList;
        
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(paysheetList);
  		stdSetController.setSelected(paysheetList);
        clientKMHoldFRSICreate ext = new clientKMHoldFRSICreate(stdSetController);
        ext.selectedDate = date.today();
        ext.selectedJournalDescription = 'test';
        ext.generateKM();
        
        clientKMHoldVATLiabilityCreate ext1 = new clientKMHoldVATLiabilityCreate(stdSetController);
        ext1.selectedDate = date.today();
        ext1.selectedJournalDescription = 'test';
        ext1.generateKM();
    }
}