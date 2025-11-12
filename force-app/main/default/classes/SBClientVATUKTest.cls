@isTest
public class SBClientVATUKTest {
    @isTest
    public static void fillAccrualBoxesTest() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                   	aed0n7__Product_Type__c = 'Goods & Services',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        aed0n7__VAT__c objVat2 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Product_Type__c = 'Goods',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat2;
        
        aed0n7__VAT__c objVat3 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Product_Type__c = 'Services',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat3;
        
        aed0n7__VAT__c objVat4 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Reverse Charge',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat4;
        
        aed0n7__VAT__c objVat5 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Domestic Reverse Charge',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat5;
        
        aed0n7__VAT__c objVat6 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'PIVA Reverse Charge',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat6;
        
        aed0n7__VAT__c objVat7 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Acquisition Tax',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat7;
        
        aed0n7__VAT__c objVat8 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Product_Type__c = 'Services',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat8;
        
        aed0n7__VAT__c objVat9 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Product_Type__c = 'Goods',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat9;
        
        
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount.Id;
        insert objsiHeader;
        

        objsiHeader = [SELECT Id,Name,aedCn7__CL_Account_Code__c,aedCn7__CL_Account__r.Id, aedCn7__CL_Account__r.Name,aedCn7__CL_Account__c,aedCn7__CL_Address__c,aedCn7__CL_Balance_Outstanding_In_Base_Currency__c,
                       aedCn7__CL_Bank_Feed__c,aedCn7__CL_Company__c,aedCn7__CL_Currency_Exchange_Rate__c,aedCn7__CL_Currency__c,aedCn7__CL_Customer_Reference__c,aedCn7__CL_Due_On__c,aedCn7__CL_Email_Sent_Text__c,
                       aedCn7__CL_Email_Sent__c,aedCn7__CL_Gross_Amount_In_Base_Currency__c,aedCn7__CL_Invoice_Date__c,aedCn7__CL_Invoice_Method__c,aedCn7__CL_Last_Paid_Exchange_Rate__c,aedCn7__CL_On_Hold__c,
                       aedCn7__CL_Order_ID__c,aedCn7__CL_Order_Name__c,aedCn7__CL_Order_Number__c,aedCn7__CL_Order__c,aedCn7__CL_Paid_Amount__c,aedCn7__CL_Payment_Method__c,aedCn7__CL_Payment_Status__c,
                       aedCn7__CL_Period__c,aedCn7__CL_Planned_Pay_Date__c,aedCn7__CL_Posting_Date__c,aedCn7__CL_Posting_Status__c,aedCn7__CL_Prefix__c,aedCn7__CL_Reconciled_Amount__c,aedCn7__CL_Reconciled_On__c,
                       aedCn7__CL_Reconciled_Status__c,aedCn7__CL_Source__c,aedCn7__CL_Tax_Treatment__c,aedCn7__CL_Total_Discount__c,aedCn7__CL_Total_Tax_Payable__c,aedCn7__CL_Transaction_Type__c,
                       aedCn7__CL_VAT_Only__c,aedCn7__CL_VAT_Treatment__c FROM aedCn7__Client_Sales_Invoice_Header__c where id!=null];
        
       
        List<aedCn7__Client_Accrual_Transactions__c> accTransList =  new List<aedCn7__Client_Accrual_Transactions__c>();
        
        aedCn7__Client_Accrual_Transactions__c accrualTrans1 = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'Sales',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = True,
                                                                          aedCn7__CL_Product_Type__c = objVat3.aed0n7__Product_Type__c,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10);
        insert accrualTrans1;
        accTransList.add(accrualTrans1);
       
        
        
        aedCn7__Client_Accrual_Transactions__c accrualTrans2a = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'KI',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = False,
                                                                          aedCn7__CL_Product_Type__c = objVat3.aed0n7__Product_Type__c,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10);
        insert accrualTrans2a;
        accTransList.add(accrualTrans2a);
        
        aedCn7__Client_Accrual_Transactions__c accrualTrans2a1 = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat7.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat7.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat7.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat7.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat7.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'KI',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = True,
                                                                          aedCn7__CL_Product_Type__c = objVat3.aed0n7__Product_Type__c,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10);
        insert accrualTrans2a1;
        accTransList.add(accrualTrans2a1);
        

        
        aedCn7__Client_Accrual_Transactions__c accrualTrans2a7b = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat8.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat8.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat8.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat8.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat8.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'KI',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = True,
                                                                          aedCn7__CL_Product_Type__c = objVat3.aed0n7__Product_Type__c,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10);
        insert accrualTrans2a7b;
        accTransList.add(accrualTrans2a7b);
        
       
        
        aedCn7__Client_Accrual_Transactions__c accrualTrans2a13 = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat9.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat9.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c ='Purchases',
                                                                           aedCn7__CL_Tax_Category__c = 'Outside Scope',
                                                                           aedCn7__CL_Tax_Additional_Category__c = 'OSS/IOSS',
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'KI',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = True,
                                                                          aedCn7__CL_Product_Type__c = 'Goods',
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10);
        insert accrualTrans2a13;
        accTransList.add(accrualTrans2a13);
        
        
        
        aedCn7__Client_Accrual_Transactions__c accrualTrans5a = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'KI',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = False,
                                                                          aedCn7__CL_Product_Type__c = 'Goods',
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00);
        insert accrualTrans5a;
        accTransList.add(accrualTrans5a);
        
        
         aedCn7__Client_Accrual_Transactions__c accrualTrans9a = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat3.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat3.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'KI',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = True,
                                                                          aedCn7__CL_Product_Type__c = 'Goods',
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00);
        insert accrualTrans9a;
        accTransList.add(accrualTrans9a);
        
         
        
         aedCn7__Client_Accrual_Transactions__c accrualTrans22a = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'KI',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = True,
                                                                          aedCn7__CL_Product_Type__c = 'Goods',
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00);
        insert accrualTrans22a;
        accTransList.add(accrualTrans22a);  
         
        
        aedCn7__Client_Accrual_Transactions__c accrualTrans26a = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat5.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat5.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat5.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat5.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat5.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'KI',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = False,
                                                                          aedCn7__CL_Product_Type__c = 'Goods',
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00);
        insert accrualTrans26a;
        accTransList.add(accrualTrans26a); 
        
      
     
        aedCn7__Client_Accrual_Transactions__c accrualTrans30a = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat6.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat6.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat6.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat6.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat6.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'KI',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = False,
                                                                          aedCn7__CL_Product_Type__c = 'Goods',
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00);
        insert accrualTrans30a;
        accTransList.add(accrualTrans30a);  
        
       

        Test.startTest();
        SBClientVATUK.fillAccrualBoxes(accTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat2.Name);
    }
    
    @isTest
    public static void fillAccrualBoxesAedonTest() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                   	aed0n7__Product_Type__c = 'Goods & Services',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        aed0n7__VAT__c objVat2 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Product_Type__c = 'Goods',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat2;
        
        aed0n7__VAT__c objVat3 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Product_Type__c = 'Services',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat3;
        
        aed0n7__VAT__c objVat4 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Reverse Charge',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat4;
        
        aed0n7__VAT__c objVat5 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Domestic Reverse Charge',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat5;
        
        aed0n7__VAT__c objVat6 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'PIVA Reverse Charge',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat6;
        
        aed0n7__VAT__c objVat7 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Acquisition Tax',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat7;
        
        aed0n7__VAT__c objVat8 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Product_Type__c = 'Services',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat8;
        
        aed0n7__VAT__c objVat9 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Product_Type__c = 'Goods',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat9;
        
        
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount.Id;
        insert objsiHeader;
        

        objsiHeader = [SELECT Id,Name,aedCn7__CL_Account_Code__c,aedCn7__CL_Account__r.Id, aedCn7__CL_Account__r.Name,aedCn7__CL_Account__c,aedCn7__CL_Address__c,aedCn7__CL_Balance_Outstanding_In_Base_Currency__c,aedCn7__CL_Bank_Feed__c,aedCn7__CL_Company__c,aedCn7__CL_Currency_Exchange_Rate__c,aedCn7__CL_Currency__c,aedCn7__CL_Customer_Reference__c,aedCn7__CL_Due_On__c,aedCn7__CL_Email_Sent_Text__c,aedCn7__CL_Email_Sent__c,aedCn7__CL_Gross_Amount_In_Base_Currency__c,aedCn7__CL_Invoice_Date__c,aedCn7__CL_Invoice_Method__c,aedCn7__CL_Last_Paid_Exchange_Rate__c,aedCn7__CL_On_Hold__c,aedCn7__CL_Order_ID__c,aedCn7__CL_Order_Name__c,aedCn7__CL_Order_Number__c,aedCn7__CL_Order__c,aedCn7__CL_Paid_Amount__c,aedCn7__CL_Payment_Method__c,aedCn7__CL_Payment_Status__c,aedCn7__CL_Period__c,aedCn7__CL_Planned_Pay_Date__c,aedCn7__CL_Posting_Date__c,aedCn7__CL_Posting_Status__c,aedCn7__CL_Prefix__c,aedCn7__CL_Reconciled_Amount__c,aedCn7__CL_Reconciled_On__c,aedCn7__CL_Reconciled_Status__c,aedCn7__CL_Source__c,aedCn7__CL_Tax_Treatment__c,aedCn7__CL_Total_Discount__c,aedCn7__CL_Total_Tax_Payable__c,aedCn7__CL_Transaction_Type__c,aedCn7__CL_VAT_Only__c,aedCn7__CL_VAT_Treatment__c FROM aedCn7__Client_Sales_Invoice_Header__c where id!=null];
        
        List<aed0n7__Accrual_Transactions__c> accTransList =  new List<aed0n7__Accrual_Transactions__c>();
        
        aed0n7__Accrual_Transactions__c accrualTrans1 = new aed0n7__Accrual_Transactions__c( aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aed0n7__Reference_Name__c = objsiHeader.Name,
                                                                           aed0n7__VAT_Code__c = objVat.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aed0n7__ReferenceId__c = 'Test',
                                                                          aed0n7__TransactionId__c = 'Test',
                                                                          aed0n7__Transaction_Name__c = 'Test',
                                                                          aed0n7__Transaction_Type__c = 'Sales',
                                                                          aed0n7__Posting_Date__c = Date.today(),
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__Box_1__c = 0.00,
                                                                          aed0n7__Box_2__c = 0.00,
                                                                          aed0n7__Box_3__c = 0.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 5.00,
                                                                          aed0n7__Box_8__c = 0.00,
                                                                          aed0n7__Box_9__c = 0.00,
                                                                          aed0n7__IS_Tax_EC__c = True,
                                                                          aed0n7__Product_Type__c = objVat3.aed0n7__Product_Type__c,
                                                                          aed0n7__FX_Tax_Amount__c = 10);
        insert accrualTrans1;
        accTransList.add(accrualTrans1);
       
        
        objsiHeader = [SELECT Id,Name,aedCn7__CL_Account_Code__c,aedCn7__CL_Account__r.Id, aedCn7__CL_Account__r.Name,aedCn7__CL_Account__c,aedCn7__CL_Address__c,aedCn7__CL_Balance_Outstanding_In_Base_Currency__c,aedCn7__CL_Bank_Feed__c,aedCn7__CL_Company__c,aedCn7__CL_Currency_Exchange_Rate__c,aedCn7__CL_Currency__c,aedCn7__CL_Customer_Reference__c,aedCn7__CL_Due_On__c,aedCn7__CL_Email_Sent_Text__c,aedCn7__CL_Email_Sent__c,aedCn7__CL_Gross_Amount_In_Base_Currency__c,aedCn7__CL_Invoice_Date__c,aedCn7__CL_Invoice_Method__c,aedCn7__CL_Last_Paid_Exchange_Rate__c,aedCn7__CL_On_Hold__c,aedCn7__CL_Order_ID__c,aedCn7__CL_Order_Name__c,aedCn7__CL_Order_Number__c,aedCn7__CL_Order__c,aedCn7__CL_Paid_Amount__c,aedCn7__CL_Payment_Method__c,aedCn7__CL_Payment_Status__c,aedCn7__CL_Period__c,aedCn7__CL_Planned_Pay_Date__c,aedCn7__CL_Posting_Date__c,aedCn7__CL_Posting_Status__c,aedCn7__CL_Prefix__c,aedCn7__CL_Reconciled_Amount__c,aedCn7__CL_Reconciled_On__c,aedCn7__CL_Reconciled_Status__c,aedCn7__CL_Source__c,aedCn7__CL_Tax_Treatment__c,aedCn7__CL_Total_Discount__c,aedCn7__CL_Total_Tax_Payable__c,aedCn7__CL_Transaction_Type__c,aedCn7__CL_VAT_Only__c,aedCn7__CL_VAT_Treatment__c FROM aedCn7__Client_Sales_Invoice_Header__c where id!=null];
        
        
        
        
        aed0n7__Accrual_Transactions__c accrualTrans2ab = new aed0n7__Accrual_Transactions__c( aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aed0n7__Reference_Name__c = objsiHeader.Name,
                                                                           aed0n7__VAT_Code__c = objVat2.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat2.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aed0n7__ReferenceId__c = 'Test',
                                                                          aed0n7__TransactionId__c = 'Test',
                                                                          aed0n7__Transaction_Name__c = 'Test',
                                                                          aed0n7__Transaction_Type__c = 'FI',
                                                                          aed0n7__Posting_Date__c = Date.today(),
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__Box_1__c = 0.00,
                                                                          aed0n7__Box_2__c = 0.00,
                                                                          aed0n7__Box_3__c = 0.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 5.00,
                                                                          aed0n7__Box_8__c = 0.00,
                                                                          aed0n7__Box_9__c = 0.00,
                                                                          aed0n7__IS_Tax_EC__c = False,
                                                                          aed0n7__Product_Type__c = objVat3.aed0n7__Product_Type__c,
                                                                          aed0n7__FX_Net_Amount__c = 20,
                                                                          aed0n7__FX_Tax_Amount__c = 10);
        insert accrualTrans2ab;
        accTransList.add(accrualTrans2ab);
        
        
        aed0n7__Accrual_Transactions__c accrualTrans5ab = new aed0n7__Accrual_Transactions__c( aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aed0n7__Reference_Name__c = objsiHeader.Name,
                                                                           aed0n7__VAT_Code__c = objVat.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aed0n7__ReferenceId__c = 'Test',
                                                                          aed0n7__TransactionId__c = 'Test',
                                                                          aed0n7__Transaction_Name__c = 'Test',
                                                                          aed0n7__Transaction_Type__c = 'FI',
                                                                          aed0n7__Posting_Date__c = Date.today(),
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__Box_1__c = 0.00,
                                                                          aed0n7__Box_2__c = 0.00,
                                                                          aed0n7__Box_3__c = 0.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 5.00,
                                                                          aed0n7__Box_8__c = 0.00,
                                                                          aed0n7__Box_9__c = 0.00,
                                                                          aed0n7__IS_Tax_EC__c = False,
                                                                          aed0n7__Product_Type__c = 'Goods',
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00);
        insert accrualTrans5ab;
        accTransList.add(accrualTrans5ab);
        
        
         
         aed0n7__Accrual_Transactions__c accrualTrans9ab = new aed0n7__Accrual_Transactions__c( aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aed0n7__Reference_Name__c = objsiHeader.Name,
                                                                           aed0n7__VAT_Code__c = objVat3.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat3.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aed0n7__ReferenceId__c = 'Test',
                                                                          aed0n7__TransactionId__c = 'Test',
                                                                          aed0n7__Transaction_Name__c = 'Test',
                                                                          aed0n7__Transaction_Type__c = 'FI',
                                                                          aed0n7__Posting_Date__c = Date.today(),
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__Box_1__c = 0.00,
                                                                          aed0n7__Box_2__c = 0.00,
                                                                          aed0n7__Box_3__c = 0.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 5.00,
                                                                          aed0n7__Box_8__c = 0.00,
                                                                          aed0n7__Box_9__c = 0.00,
                                                                          aed0n7__IS_Tax_EC__c = True,
                                                                          aed0n7__Product_Type__c = 'Goods',
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00);
        insert accrualTrans9ab;
        accTransList.add(accrualTrans9ab);
        
       
        
         aed0n7__Accrual_Transactions__c accrualTrans22ab = new aed0n7__Accrual_Transactions__c( aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aed0n7__Reference_Name__c = objsiHeader.Name,
                                                                           aed0n7__VAT_Code__c = objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__ReferenceId__c = 'Test',
                                                                          aed0n7__TransactionId__c = 'Test',
                                                                          aed0n7__Transaction_Name__c = 'Test',
                                                                          aed0n7__Transaction_Type__c = 'FI',
                                                                          aed0n7__Posting_Date__c = Date.today(),
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__Box_1__c = 0.00,
                                                                          aed0n7__Box_2__c = 0.00,
                                                                          aed0n7__Box_3__c = 0.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 5.00,
                                                                          aed0n7__Box_8__c = 0.00,
                                                                          aed0n7__Box_9__c = 0.00,
                                                                          aed0n7__IS_Tax_EC__c = True,
                                                                          aed0n7__Product_Type__c = 'Goods',
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00);
        insert accrualTrans22ab;
        accTransList.add(accrualTrans22ab);  
		
        
        
        aed0n7__Accrual_Transactions__c accrualTrans26ab = new aed0n7__Accrual_Transactions__c( aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aed0n7__Reference_Name__c = objsiHeader.Name,
                                                                           aed0n7__VAT_Code__c = objVat5.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat5.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat5.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat5.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat5.aed0n7__Additional_Category__c,
                                                                           aed0n7__ReferenceId__c = 'Test',
                                                                          aed0n7__TransactionId__c = 'Test',
                                                                          aed0n7__Transaction_Name__c = 'Test',
                                                                          aed0n7__Transaction_Type__c = 'FI',
                                                                          aed0n7__Posting_Date__c = Date.today(),
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__Box_1__c = 0.00,
                                                                          aed0n7__Box_2__c = 0.00,
                                                                          aed0n7__Box_3__c = 0.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 5.00,
                                                                          aed0n7__Box_8__c = 0.00,
                                                                          aed0n7__Box_9__c = 0.00,
                                                                          aed0n7__IS_Tax_EC__c = False,
                                                                          aed0n7__Product_Type__c = 'Goods',
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00);
        insert accrualTrans26ab;
        accTransList.add(accrualTrans26ab); 
        
        
        aed0n7__Accrual_Transactions__c accrualTrans30ab = new aed0n7__Accrual_Transactions__c( aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aed0n7__Reference_Name__c = objsiHeader.Name,
                                                                           aed0n7__VAT_Code__c = objVat6.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat6.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat6.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat6.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat6.aed0n7__Additional_Category__c,
                                                                           aed0n7__ReferenceId__c = 'Test',
                                                                          aed0n7__TransactionId__c = 'Test',
                                                                          aed0n7__Transaction_Name__c = 'Test',
                                                                          aed0n7__Transaction_Type__c = 'FI',
                                                                          aed0n7__Posting_Date__c = Date.today(),
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__Box_1__c = 0.00,
                                                                          aed0n7__Box_2__c = 0.00,
                                                                          aed0n7__Box_3__c = 0.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 5.00,
                                                                          aed0n7__Box_8__c = 0.00,
                                                                          aed0n7__Box_9__c = 0.00,
                                                                          aed0n7__IS_Tax_EC__c = False,
                                                                          aed0n7__Product_Type__c = 'Goods',
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00);
        insert accrualTrans30ab;
        accTransList.add(accrualTrans30ab);  

        Test.startTest();
        SBClientVATUK.fillAccrualBoxesAedon(accTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat2.Name);
    }
    
    @isTest
    public static void fillAccrualBoxesTest1() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
        Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
        aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                   	aed0n7__Product_Type__c = 'Goods & Services',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        aed0n7__VAT__c objVat2 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Product_Type__c = 'Goods',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat2;
        
        aed0n7__VAT__c objVat3 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Product_Type__c = 'Services',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat3;
        
        
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount.Id;
        insert objsiHeader;
        
        objsiHeader = [SELECT Id,Name,aedCn7__CL_Account_Code__c,aedCn7__CL_Account__r.Id, aedCn7__CL_Account__r.Name,aedCn7__CL_Account__c,aedCn7__CL_Address__c,aedCn7__CL_Balance_Outstanding_In_Base_Currency__c,aedCn7__CL_Bank_Feed__c,aedCn7__CL_Company__c,aedCn7__CL_Currency_Exchange_Rate__c,aedCn7__CL_Currency__c,aedCn7__CL_Customer_Reference__c,aedCn7__CL_Due_On__c,aedCn7__CL_Email_Sent_Text__c,aedCn7__CL_Email_Sent__c,aedCn7__CL_Gross_Amount_In_Base_Currency__c,aedCn7__CL_Invoice_Date__c,aedCn7__CL_Invoice_Method__c,aedCn7__CL_Last_Paid_Exchange_Rate__c,aedCn7__CL_On_Hold__c,aedCn7__CL_Order_ID__c,aedCn7__CL_Order_Name__c,aedCn7__CL_Order_Number__c,aedCn7__CL_Order__c,aedCn7__CL_Paid_Amount__c,aedCn7__CL_Payment_Method__c,aedCn7__CL_Payment_Status__c,aedCn7__CL_Period__c,aedCn7__CL_Planned_Pay_Date__c,aedCn7__CL_Posting_Date__c,aedCn7__CL_Posting_Status__c,aedCn7__CL_Prefix__c,aedCn7__CL_Reconciled_Amount__c,aedCn7__CL_Reconciled_On__c,aedCn7__CL_Reconciled_Status__c,aedCn7__CL_Source__c,aedCn7__CL_Tax_Treatment__c,aedCn7__CL_Total_Discount__c,aedCn7__CL_Total_Tax_Payable__c,aedCn7__CL_Transaction_Type__c,aedCn7__CL_VAT_Only__c,aedCn7__CL_VAT_Treatment__c FROM aedCn7__Client_Sales_Invoice_Header__c where id!=null];

        List<aedCn7__Client_Accrual_Transactions__c> accTransList =  new List<aedCn7__Client_Accrual_Transactions__c>();
        
        aedCn7__Client_Accrual_Transactions__c accrualTrans1 = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'Sales',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = True,
                                                                          aedCn7__CL_Product_Type__c = 'Goods',
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10);
        insert accrualTrans1;
        accTransList.add(accrualTrans1);
        
       
        
        aedCn7__Client_Accrual_Transactions__c accrualTrans2 = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'Sales',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00,
                                                                          aedCn7__CL_IS_Tax_EC__c = False,
                                                                          aedCn7__CL_Product_Type__c = 'Goods',
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10);
        insert accrualTrans2;
        accTransList.add(accrualTrans2);
        
         
		
       
        Test.startTest();
        SBClientVATUK.fillAccrualBoxes(accTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat2.Name);
    }
    

   
@isTest
    public static void fillAccrualBoxes4Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',
                                    aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat;
        
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount.Id;
        insert objsiHeader;
        
      
        
        objsiHeader = [SELECT Id,Name,aedCn7__CL_Account_Code__c,aedCn7__CL_Account__r.Id, aedCn7__CL_Account__r.Name,aedCn7__CL_Account__c,aedCn7__CL_Address__c,aedCn7__CL_Balance_Outstanding_In_Base_Currency__c,aedCn7__CL_Bank_Feed__c,aedCn7__CL_Company__c,aedCn7__CL_Currency_Exchange_Rate__c,aedCn7__CL_Currency__c,aedCn7__CL_Customer_Reference__c,aedCn7__CL_Due_On__c,aedCn7__CL_Email_Sent_Text__c,aedCn7__CL_Email_Sent__c,aedCn7__CL_Gross_Amount_In_Base_Currency__c,aedCn7__CL_Invoice_Date__c,aedCn7__CL_Invoice_Method__c,aedCn7__CL_Last_Paid_Exchange_Rate__c,aedCn7__CL_On_Hold__c,aedCn7__CL_Order_ID__c,aedCn7__CL_Order_Name__c,aedCn7__CL_Order_Number__c,aedCn7__CL_Order__c,aedCn7__CL_Paid_Amount__c,aedCn7__CL_Payment_Method__c,aedCn7__CL_Payment_Status__c,aedCn7__CL_Period__c,aedCn7__CL_Planned_Pay_Date__c,aedCn7__CL_Posting_Date__c,aedCn7__CL_Posting_Status__c,aedCn7__CL_Prefix__c,aedCn7__CL_Reconciled_Amount__c,aedCn7__CL_Reconciled_On__c,aedCn7__CL_Reconciled_Status__c,aedCn7__CL_Source__c,aedCn7__CL_Tax_Treatment__c,aedCn7__CL_Total_Discount__c,aedCn7__CL_Total_Tax_Payable__c,aedCn7__CL_Transaction_Type__c,aedCn7__CL_VAT_Only__c,aedCn7__CL_VAT_Treatment__c FROM aedCn7__Client_Sales_Invoice_Header__c where id!=null];
        List<aedCn7__Client_Accrual_Transactions__c> accTransList =  new List<aedCn7__Client_Accrual_Transactions__c>();
        aedCn7__Client_Accrual_Transactions__c accrualTrans = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objsiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_IS_Tax_EC__c = true,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'Sales',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00);
        insert accrualTrans;
        accTransList.add(accrualTrans);
        Test.startTest();
        SBClientVATUK.fillAccrualBoxes(accTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    
}

    @isTest
    public static void fillAccrualBoxes6Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat;
        
        aedCn7__Client_Sales_Invoice_Header__c objsiHeader = new aedCn7__Client_Sales_Invoice_Header__c();
        objsiHeader.aedCn7__CL_Account__c = objAccount.Id;
        objsiHeader.aedCn7__CL_Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aedCn7__CL_Invoice_Date__c = Date.today();
        objsiHeader.aedCn7__CL_Due_On__c = Date.today();
        objsiHeader.aedCn7__CL_Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aedCn7__CL_Currency__c = objCurrency.Id;
        objsiHeader.aedCn7__Client_Account_Lookup__c = objAccount.Id;
        insert objsiHeader;
        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
        aed0n7__Purchase_Credit_Header__c objpcHeader = new aed0n7__Purchase_Credit_Header__c();
        objpcHeader.aed0n7__Account__c = objAccount.Id;
        objpcHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objpcHeader.aed0n7__Invoice_Date__c = Date.today();
        objpcHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objpcHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objpcHeader;
        
         aed0n7__Purchase_Invoice_Header__c objpiHeader = new aed0n7__Purchase_Invoice_Header__c();
        objpiHeader.aed0n7__Account__c = objAccount.Id;
        objpiHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objpiHeader.aed0n7__Invoice_Date__c = Date.today();
        objpiHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objpiHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objpiHeader;
        
        objpiHeader = [SELECT Id,Name,aed0n7__Account_Code__c,aed0n7__Account__r.Id, aed0n7__Account__r.Name,aed0n7__Account__c,aed0n7__Address__c,aed0n7__Balance_Outstanding_In_Base_Currency__c,aed0n7__Balance_Outstanding__c,aed0n7__Bank_Feed__c,aed0n7__Company__c,aed0n7__Currency_Exchange_Rate__c,aed0n7__Currency__c,aed0n7__Customer_Reference__c,aed0n7__Due_On__c,aed0n7__Email_Sent_Text__c,aed0n7__Email_Sent__c,aed0n7__Gross_Amount_In_Base_Currency__c,aed0n7__Gross_Amount__c,aed0n7__Invoice_Date__c,aed0n7__Invoice_Method__c,aed0n7__Last_Paid_Exchange_Rate__c,aed0n7__Net_Amount__c,aed0n7__On_Hold__c,aed0n7__Order_ID__c,aed0n7__Order_Name__c,aed0n7__Order_Number__c,aed0n7__Order__c,aed0n7__Paid_Amount__c,aed0n7__Payment_Method__c,aed0n7__Payment_Status__c,aed0n7__Period__c,aed0n7__Planned_Pay_Date__c,aed0n7__Posting_Date__c,aed0n7__Posting_Status__c,aed0n7__Prefix__c,aed0n7__Reconciled_Amount__c,aed0n7__Reconciled_On__c,aed0n7__Reconciled_Status__c,aed0n7__Source__c,aed0n7__Tax_Treatment__c,aed0n7__Total_Discount__c,aed0n7__Total_Tax_Payable__c,aed0n7__Total_VAT_Amount_at_0_Percent__c,aed0n7__Total_VAT_Amount_at_5_Percent__c,aed0n7__Total_VAT_Amount_at_20_Percent__c,aed0n7__Transaction_Type__c,aed0n7__VAT_Only__c,aed0n7__VAT_Treatment__c FROM aed0n7__Purchase_Invoice_Header__c where id!=null];
        List<aedCn7__Client_Accrual_Transactions__c> accTransList =  new List<aedCn7__Client_Accrual_Transactions__c>();
        aedCn7__Client_Accrual_Transactions__c accrualTrans = new aedCn7__Client_Accrual_Transactions__c( aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                          aedCn7__CL_Reference_Name__c = objpiHeader.Name,
                                                                           aedCn7__CL_VAT_Code__c = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_IS_Tax_EC__c = false,
                                                                           aedCn7__CL_ReferenceId__c = 'Test',
                                                                          aedCn7__CL_TransactionId__c = 'Test',
                                                                          aedCn7__CL_Transaction_Name__c = 'Test',
                                                                          aedCn7__CL_Transaction_Type__c = 'Purchases',
                                                                          aedCn7__CL_Posting_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_Box_1__c = 0.00,
                                                                          aedCn7__CL_Box_2__c = 0.00,
                                                                          aedCn7__CL_Box_3__c = 0.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 5.00,
                                                                          aedCn7__CL_Box_8__c = 0.00,
                                                                          aedCn7__CL_Box_9__c = 0.00);
        insert accrualTrans;
        accTransList.add(accrualTrans);
        Test.startTest();
        SBClientVATUK.fillAccrualBoxes(accTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    
	}
    
     @isTest
    public static void fillCashBoxesTest() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales', aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        
        aed0n7__Sales_Invoice_Header__c objsiHeader = new aed0n7__Sales_Invoice_Header__c();
        objsiHeader.aed0n7__Account__c = objAccount.Id;
        objsiHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aed0n7__Invoice_Date__c = Date.today();
        objsiHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objsiHeader;
        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
		
        aedCn7__Client_Sales_Payment_Header__c objsalesPayment = new aedCn7__Client_Sales_Payment_Header__c();
        objsalesPayment.aedCn7__CL_Account__c = objAccount.Id;
        objsalesPayment.aedCn7__CL_Company__c = objComp.Id;
        objsalesPayment.aedCn7__CL_Reference_ID__c = 'Test';
        //objsalesPOA.Refund_Date__c = Date.today();
        objsalesPayment.aedCn7__CL_Customer_Reference__c = 'SR01';
        objsalesPayment.aedCn7__CL_Currency_Exchange_Rate__c = 2.4;
        objsalesPayment.aedCn7__CL_Currency__c = objFromCurrency.Id;
        objsalesPayment.aedCn7__CL_Invoice_Reference_ID__c=objsiHeader.Id;
        objsalesPayment.aedCn7__CL_Invoice_Reference_Name__c=objsiHeader.Name;
        objsalesPayment.aedCn7__CL_Amount__c = 50;
        objsalesPayment.aedCn7__CL_Nominal_Code__c = objcoa.Id;
        objsalesPayment.aedCn7__CL_Payment_Date__c = date.today();
        
        insert objsalesPayment;
        
        objsalesPayment = [SELECT Id,Name,aedCn7__CL_Account__r.Id, aedCn7__CL_Account__r.Name,aedCn7__CL_Account__c  FROM aedCn7__Client_Sales_Payment_Header__c where id!=null];
		
        List<aedCn7__Client_Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aedCn7__Client_Prorated_Cash_Transaction__c>();
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objsalesPayment.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,
                                                                           aedCn7__CL_VAT_Code__c = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Sales',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objsalesPayment.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Sales',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Sales',          
                                                                          aedCn7__CL_Type__c = 'SP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00);
        
        insert proCashTrans;
        proratedCashTransList.add(proCashTrans);
        Test.startTest();
        SBClientVATUK.fillCashBoxes(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
    
    @isTest
    public static void fillCashBoxes1Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Reverse Charge',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        

        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
        aed0n7__Purchase_Invoice_Header__c headerDetails = new aed0n7__Purchase_Invoice_Header__c();
        headerDetails.aed0n7__Account__c = objAccount.Id;
        headerDetails.aed0n7__Company__c = objComp.id;
        headerDetails.aed0n7__Currency_Exchange_Rate__c = 1;
        headerDetails.aed0n7__Currency__c = objFromCurrency.Id;
        headerDetails.aed0n7__Customer_Reference__c ='Test';
        insert headerDetails;
		
        headerDetails = [select Id,Name,aed0n7__Account__c,aed0n7__Company__c,aed0n7__Customer_Reference__c,aed0n7__Currency_Exchange_Rate__c,aed0n7__Currency__c,aed0n7__VAT_Treatment__c from aed0n7__Purchase_Invoice_Header__c where Id =: headerDetails.Id];
       
        
        aed0n7__Purchase_Payment_Header__c objpurPayHeader = new aed0n7__Purchase_Payment_Header__c();
        objpurPayHeader.aed0n7__Account__c = objAccount.Id;
        objpurPayHeader.aed0n7__Company__c = objComp.id;
        objpurPayHeader.aed0n7__Currency__c = objFromCurrency.Id;
        objpurPayHeader.aed0n7__Invoice_Reference_ID__c=headerDetails.Id;
        objpurPayHeader.aed0n7__Invoice_Reference_Name__c=headerDetails.Name;
        insert objpurPayHeader;
        
        objpurPayHeader = [SELECT Id,Name,aed0n7__Account__r.Id, aed0n7__Account__r.Name,aed0n7__Account__c  FROM aed0n7__Purchase_Payment_Header__c where id!=null];
        List<aedCn7__Client_Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aedCn7__Client_Prorated_Cash_Transaction__c>();
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,  aedCn7__CL_VAT_Code__c       = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00);
        
        insert proCashTrans;
        proratedCashTransList.add(proCashTrans);
        Test.startTest();
        SBClientVATUK.fillCashBoxes(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
    
    @isTest
    public static void fillCashBoxes2Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Acquisition Tax',
                                    aed0n7__Category__c = 'Others');
        insert objVat;
        

        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
        aed0n7__Purchase_Invoice_Header__c headerDetails = new aed0n7__Purchase_Invoice_Header__c();
        headerDetails.aed0n7__Account__c = objAccount.Id;
        headerDetails.aed0n7__Company__c = objComp.id;
        headerDetails.aed0n7__Currency_Exchange_Rate__c = 1;
        headerDetails.aed0n7__Currency__c = objFromCurrency.Id;
        headerDetails.aed0n7__Customer_Reference__c ='Test';
        insert headerDetails;
        headerDetails = [select Id,Name,aed0n7__Account__c,aed0n7__Company__c,aed0n7__Customer_Reference__c,aed0n7__Currency_Exchange_Rate__c,aed0n7__Currency__c,aed0n7__VAT_Treatment__c from aed0n7__Purchase_Invoice_Header__c where Id =: headerDetails.Id];
       
        
        aed0n7__Purchase_Payment_Header__c objpurPayHeader = new aed0n7__Purchase_Payment_Header__c();
        objpurPayHeader.aed0n7__Account__c = objAccount.Id;
        objpurPayHeader.aed0n7__Company__c = objComp.id;
        objpurPayHeader.aed0n7__Currency__c = objFromCurrency.Id;
        objpurPayHeader.aed0n7__Invoice_Reference_ID__c=headerDetails.Id;
        objpurPayHeader.aed0n7__Invoice_Reference_Name__c=headerDetails.Name;
        insert objpurPayHeader;
        
        objpurPayHeader = [SELECT Id,Name,aed0n7__Account__r.Id, aed0n7__Account__r.Name,aed0n7__Account__c  FROM aed0n7__Purchase_Payment_Header__c where id!=null];
        List<aedCn7__Client_Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aedCn7__Client_Prorated_Cash_Transaction__c>();
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,  aedCn7__CL_VAT_Code__c       = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_IS_Tax_EC__c = true,          
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00);
        
        insert proCashTrans;
        proratedCashTransList.add(proCashTrans);
        Test.startTest();
        SBClientVATUK.fillCashBoxes(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
   
    @isTest
    public static void fillCashBoxes3Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Acquisition Tax',
                                    aed0n7__Category__c = 'Others');
        insert objVat;
        

        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
         aed0n7__Purchase_Credit_Header__c objPurchasecreditheader = new aed0n7__Purchase_Credit_Header__c();
        objPurchasecreditheader.aed0n7__Account__c = objAccount.Id;
        objPurchasecreditheader.aed0n7__Company__c = objComp.Id;
        objPurchasecreditheader.aed0n7__Currency_Exchange_Rate__c = 1;
        objPurchasecreditheader.aed0n7__Currency__c = objFromCurrency.Id;
        insert objPurchasecreditheader;
		
        objPurchasecreditheader = [select Id,Name,aed0n7__Account__c,aed0n7__Company__c,aed0n7__Currency_Exchange_Rate__c,aed0n7__Currency__c,aed0n7__VAT_Treatment__c from aed0n7__Purchase_Credit_Header__c where Id =: objPurchasecreditheader.Id];
       
        
        aed0n7__Purchase_Refund_Header__c objPurchaserefundheader = new aed0n7__Purchase_Refund_Header__c();
        objPurchaserefundheader.aed0n7__Account__c = objAccount.Id;
        objPurchaserefundheader.aed0n7__Company__c = objComp.Id;
        objPurchaserefundheader.aed0n7__Refund_Source__c = 'PC';
        objPurchaserefundheader.aed0n7__Reference_ID__c=objPurchasecreditheader.Id;
        objPurchaserefundheader.aed0n7__Reference_Name__c=objPurchasecreditheader.Name;
        insert objPurchaserefundheader;
        
        objPurchaserefundheader = [SELECT Id,Name,aed0n7__Account__r.Id, aed0n7__Account__r.Name,aed0n7__Account__c  FROM aed0n7__Purchase_Refund_Header__c where id!=null];
        List<aedCn7__Client_Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aedCn7__Client_Prorated_Cash_Transaction__c>();
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objPurchaserefundheader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,  aedCn7__CL_VAT_Code__c       = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objPurchaserefundheader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_IS_Tax_EC__c = true,          
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00);
        
        insert proCashTrans;
        proratedCashTransList.add(proCashTrans);
        Test.startTest();
        SBClientVATUK.fillCashBoxes(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
    
    @isTest
    public static void fillCashBoxes4Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Reverse Charge',
                                    aed0n7__Category__c = 'Lower Rate');
        insert objVat;
        

        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
         aed0n7__Purchase_Credit_Header__c objPurchasecreditheader = new aed0n7__Purchase_Credit_Header__c();
        objPurchasecreditheader.aed0n7__Account__c = objAccount.Id;
        objPurchasecreditheader.aed0n7__Company__c = objComp.Id;
        objPurchasecreditheader.aed0n7__Currency_Exchange_Rate__c = 1;
        objPurchasecreditheader.aed0n7__Currency__c = objFromCurrency.Id;
        insert objPurchasecreditheader;
        objPurchasecreditheader = [select Id,Name,aed0n7__Account__c,aed0n7__Company__c,aed0n7__Currency_Exchange_Rate__c,aed0n7__Currency__c,aed0n7__VAT_Treatment__c from aed0n7__Purchase_Credit_Header__c where Id =: objPurchasecreditheader.Id];
       
        
        aed0n7__Purchase_Refund_Header__c objPurchaserefundheader = new aed0n7__Purchase_Refund_Header__c();
        objPurchaserefundheader.aed0n7__Account__c = objAccount.Id;
        objPurchaserefundheader.aed0n7__Company__c = objComp.Id;
        objPurchaserefundheader.aed0n7__Refund_Source__c = 'PC';
        objPurchaserefundheader.aed0n7__Reference_ID__c=objPurchasecreditheader.Id;
        objPurchaserefundheader.aed0n7__Reference_Name__c=objPurchasecreditheader.Name;
        insert objPurchaserefundheader;
        
        objPurchaserefundheader = [SELECT Id,Name,aed0n7__Account__r.Id, aed0n7__Account__r.Name,aed0n7__Account__c  FROM aed0n7__Purchase_Refund_Header__c where id!=null];
        List<aedCn7__Client_Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aedCn7__Client_Prorated_Cash_Transaction__c>();
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objPurchaserefundheader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,  aedCn7__CL_VAT_Code__c       = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objPurchaserefundheader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00);
        
        insert proCashTrans;
        proratedCashTransList.add(proCashTrans);
        Test.startTest();
        SBClientVATUK.fillCashBoxes(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
    
    @isTest
    public static void fillCashBoxes5Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
		objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat;
        

        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
        aed0n7__Sales_Invoice_Header__c objsiHeader = new aed0n7__Sales_Invoice_Header__c();
        objsiHeader.aed0n7__Account__c = objAccount.Id;
        objsiHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objsiHeader.aed0n7__Invoice_Date__c = Date.today();
        objsiHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objsiHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objsiHeader;
       
        aedCn7__Client_Sales_Payment_Header__c objsalesPayment = new aedCn7__Client_Sales_Payment_Header__c();
        objsalesPayment.aedCn7__CL_Account__c = objAccount.Id;
        objsalesPayment.aedCn7__CL_Company__c = objComp.Id;
        objsalesPayment.aedCn7__CL_Reference_ID__c = 'Test';
        //objsalesPOA.Refund_Date__c = Date.today();
        objsalesPayment.aedCn7__CL_Customer_Reference__c = 'SR01';
        objsalesPayment.aedCn7__CL_Currency_Exchange_Rate__c = 2.4;
        objsalesPayment.aedCn7__CL_Currency__c = objFromCurrency.Id;
        objsalesPayment.aedCn7__CL_Invoice_Reference_ID__c=objsiHeader.Id;
        objsalesPayment.aedCn7__CL_Invoice_Reference_Name__c=objsiHeader.Name;
        objsalesPayment.aedCn7__CL_Amount__c = 50;
        objsalesPayment.aedCn7__CL_Nominal_Code__c = objcoa.Id;
        objsalesPayment.aedCn7__CL_Payment_Date__c = date.today();
        insert objsalesPayment;
        
        objsalesPayment = [SELECT Id,Name,aedCn7__CL_Account__r.Id, aedCn7__CL_Account__r.Name,aedCn7__CL_Account__c  FROM aedCn7__Client_Sales_Payment_Header__c where id!=null];
 
        List<aedCn7__Client_Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aedCn7__Client_Prorated_Cash_Transaction__c>();
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objsalesPayment.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,  aedCn7__CL_VAT_Code__c       = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Sales',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objsalesPayment.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Sales',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Sales',          
                                                                          aedCn7__CL_Type__c = 'PP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_IS_Tax_EC__c = true,          
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00);
        
        insert proCashTrans;
        proratedCashTransList.add(proCashTrans);
        Test.startTest();
        SBClientVATUK.fillCashBoxes(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
    
    @isTest
    public static void fillCashBoxes6Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat;
        

        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
       aed0n7__Sales_Credit_Header__c objscHeader = new aed0n7__Sales_Credit_Header__c();
        objscHeader.aed0n7__Account__c = objAccount.Id;
        objscHeader.aed0n7__Company__c = objComp.Id;
        objscHeader.aed0n7__Currency_Exchange_Rate__c = 1;
        objscHeader.aed0n7__Invoice_Date__c =  Date.today();
        objscHeader.aed0n7__Currency__c = objFromCurrency.id;
        insert objscHeader;
        objscHeader = [select Id,Name,aed0n7__Account__c,aed0n7__Company__c,aed0n7__Currency_Exchange_Rate__c,aed0n7__Currency__c,aed0n7__VAT_Treatment__c from aed0n7__Sales_Credit_Header__c where Id =: objscHeader.Id];
       		

        
        aed0n7__Sales_Refund_Header__c objsalerefundheader = new aed0n7__Sales_Refund_Header__c();
        objsalerefundheader.aed0n7__Account__c = objAccount.Id;
        objsalerefundheader.aed0n7__Company__c = objComp.Id;
        objsalerefundheader.aed0n7__Refund_Source__c = 'SC';
        objsalerefundheader.aed0n7__Reference_ID__c = objscHeader.id;
        objsalerefundheader.aed0n7__Reference_Name__c = objscHeader.Name;
        insert objsalerefundheader;
        
        objsalerefundheader = [SELECT Id,Name,aed0n7__Account__r.Id, aed0n7__Account__r.Name,aed0n7__Account__c  FROM aed0n7__Sales_Refund_Header__c where id!=null];
 
        List<aedCn7__Client_Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aedCn7__Client_Prorated_Cash_Transaction__c>();
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objsalerefundheader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,  aedCn7__CL_VAT_Code__c       = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Sales',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objsalerefundheader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Sales',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Sales',          
                                                                          aedCn7__CL_Type__c = 'SR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00);
        
        insert proCashTrans;
        proratedCashTransList.add(proCashTrans);
        Test.startTest();
        SBClientVATUK.fillCashBoxes(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
    
    @isTest
    public static void fillCashBoxes7Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales', aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat;
        

        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
       aed0n7__Sales_Credit_Header__c objscHeader = new aed0n7__Sales_Credit_Header__c();
        objscHeader.aed0n7__Account__c = objAccount.Id;
        objscHeader.aed0n7__Company__c = objComp.Id;
        objscHeader.aed0n7__Currency_Exchange_Rate__c = 1;
        objscHeader.aed0n7__Invoice_Date__c =  Date.today();
        objscHeader.aed0n7__Currency__c = objFromCurrency.id;
        insert objscHeader;
        objscHeader = [select Id,Name,aed0n7__Account__c,aed0n7__Company__c,aed0n7__Currency_Exchange_Rate__c,aed0n7__Currency__c,aed0n7__VAT_Treatment__c from aed0n7__Sales_Credit_Header__c where Id =: objscHeader.Id];
       		

        
        aed0n7__Sales_Refund_Header__c objsalerefundheader = new aed0n7__Sales_Refund_Header__c();
        objsalerefundheader.aed0n7__Account__c = objAccount.Id;
        objsalerefundheader.aed0n7__Company__c = objComp.Id;
        objsalerefundheader.aed0n7__Refund_Source__c = 'SC';
        objsalerefundheader.aed0n7__Reference_ID__c = objscHeader.id;
        objsalerefundheader.aed0n7__Reference_Name__c = objscHeader.Name;
        insert objsalerefundheader;
        
        objsalerefundheader = [SELECT Id,Name,aed0n7__Account__r.Id, aed0n7__Account__r.Name,aed0n7__Account__c  FROM aed0n7__Sales_Refund_Header__c where id!=null];
 
        List<aedCn7__Client_Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aedCn7__Client_Prorated_Cash_Transaction__c>();
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objsalerefundheader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,  aedCn7__CL_VAT_Code__c       = objVat.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Sales',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objsalerefundheader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Sales',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Sales',          
                                                                          aedCn7__CL_Type__c = 'SR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = true,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00);
        
        insert proCashTrans;
        proratedCashTransList.add(proCashTrans);
        Test.startTest();
        SBClientVATUK.fillCashBoxes(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
    
    @isTest
    public static void fillCashBoxes8Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat;
        
         aed0n7__VAT__c objVat1 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat1;
        
        aed0n7__VAT__c objVat2 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat2;
        

        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
         aed0n7__Purchase_Invoice_Header__c objpiHeader = new aed0n7__Purchase_Invoice_Header__c();
        objpiHeader.aed0n7__Account__c = objAccount.Id;
        objpiHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objpiHeader.aed0n7__Invoice_Date__c = Date.today();
        objpiHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objpiHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objpiHeader;
        
       aed0n7__Purchase_Payment_Header__c objpurPayHeader = new aed0n7__Purchase_Payment_Header__c();
        objpurPayHeader.aed0n7__Account__c = objAccount.Id;
        objpurPayHeader.aed0n7__Company__c = objComp.id;
        objpurPayHeader.aed0n7__Currency__c = objFromCurrency.Id;
        objpurPayHeader.aed0n7__Invoice_Reference_ID__c=objpiHeader.Id;
        objpurPayHeader.aed0n7__Invoice_Reference_Name__c=objpiHeader.Name;
        insert objpurPayHeader;
        
         aed0n7__Purchase_Credit_Header__c objPurchasecreditheader = new aed0n7__Purchase_Credit_Header__c();
        objPurchasecreditheader.aed0n7__Account__c = objAccount.Id;
        objPurchasecreditheader.aed0n7__Company__c = objComp.Id;
        objPurchasecreditheader.aed0n7__Currency_Exchange_Rate__c = 1;
        objPurchasecreditheader.aed0n7__Currency__c = objFromCurrency.Id;
        insert objPurchasecreditheader;
        aed0n7__Purchase_Refund_Header__c objPurchaserefundheader = new aed0n7__Purchase_Refund_Header__c();
        objPurchaserefundheader.aed0n7__Account__c = objAccount.Id;
        objPurchaserefundheader.aed0n7__Company__c = objComp.Id;
        objPurchaserefundheader.aed0n7__Refund_Source__c = 'PC';
        objPurchaserefundheader.aed0n7__Reference_ID__c=objPurchasecreditheader.Id;
        objPurchaserefundheader.aed0n7__Reference_Name__c=objPurchasecreditheader.Name;
        insert objPurchaserefundheader;

        objpurPayHeader = [SELECT Id,Name,aed0n7__Account__r.Id, aed0n7__Account__r.Name,aed0n7__Account__c  FROM aed0n7__Purchase_Payment_Header__c where id!=null];
 
        List<aedCn7__Client_Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aedCn7__Client_Prorated_Cash_Transaction__c>();
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans0= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,   aedCn7__CL_VAT_Code__c = objVat1.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat1.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat1.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat1.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans0;
        proratedCashTransList.add(proCashTrans0);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans1= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,  aedCn7__CL_VAT_Code__c = objVat1.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat1.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat1.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat1.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans1;
        proratedCashTransList.add(proCashTrans1);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans2= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id, aedCn7__CL_VAT_Code__c = objVat1.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat1.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat1.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat1.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans2;
        proratedCashTransList.add(proCashTrans2);
        
           aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans3= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id, aedCn7__CL_VAT_Code__c = objVat1.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat1.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat1.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat1.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans3;
        proratedCashTransList.add(proCashTrans3);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans4= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id, aedCn7__CL_VAT_Code__c  = objVat1.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat1.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat1.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat1.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans4;
        proratedCashTransList.add(proCashTrans4);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans5= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id, aedCn7__CL_VAT_Code__c = objVat1.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat1.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat1.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat1.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans5;
        proratedCashTransList.add(proCashTrans5);
        
         aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans6= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id, aedCn7__CL_VAT_Code__c  = objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans6;
        proratedCashTransList.add(proCashTrans6);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans7= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans7;
        proratedCashTransList.add(proCashTrans7);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans8= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans8;
        proratedCashTransList.add(proCashTrans8);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans9= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans9;
        proratedCashTransList.add(proCashTrans9);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans10= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans10;
        proratedCashTransList.add(proCashTrans10);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans11= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans11;
        proratedCashTransList.add(proCashTrans11);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans12= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans12;
        proratedCashTransList.add(proCashTrans12);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans13= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans13;
        proratedCashTransList.add(proCashTrans13);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans14= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans14;
        proratedCashTransList.add(proCashTrans14);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans15= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans15;
        proratedCashTransList.add(proCashTrans15);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans16= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans16;
        proratedCashTransList.add(proCashTrans16);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans17= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans17;
        proratedCashTransList.add(proCashTrans17);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans18= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat1.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat1.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat1.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat1.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans18;
        proratedCashTransList.add(proCashTrans18);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans19= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat1.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat1.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat1.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat1.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans19;
        proratedCashTransList.add(proCashTrans19);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans20= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans20;
        proratedCashTransList.add(proCashTrans20);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans21= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans21;
        proratedCashTransList.add(proCashTrans21);
        
         aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans22= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans22;
        proratedCashTransList.add(proCashTrans22);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans23= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c = objVat2.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat2.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat2.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat2.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat2.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans23;
        proratedCashTransList.add(proCashTrans23);
        
        
           
        Test.startTest();
        SBClientVATUK.fillCashBoxes(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
    
    @isTest
    public static void fillCashBoxes9Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat;
        
         aed0n7__VAT__c objVat1 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat1;
        
        aed0n7__VAT__c objVat2 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat2;
        
        aed0n7__VAT__c objVat3 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Acquisition Tax',
                                    aed0n7__Category__c = 'Others');
        insert objVat3;
        
        aed0n7__VAT__c objVat4 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat4;
        
        
        

        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
         aed0n7__Purchase_Invoice_Header__c objpiHeader = new aed0n7__Purchase_Invoice_Header__c();
        objpiHeader.aed0n7__Account__c = objAccount.Id;
        objpiHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objpiHeader.aed0n7__Invoice_Date__c = Date.today();
        objpiHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objpiHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objpiHeader;
        
       aed0n7__Purchase_Payment_Header__c objpurPayHeader = new aed0n7__Purchase_Payment_Header__c();
        objpurPayHeader.aed0n7__Account__c = objAccount.Id;
        objpurPayHeader.aed0n7__Company__c = objComp.id;
        objpurPayHeader.aed0n7__Currency__c = objFromCurrency.Id;
        objpurPayHeader.aed0n7__Invoice_Reference_ID__c=objpiHeader.Id;
        objpurPayHeader.aed0n7__Invoice_Reference_Name__c=objpiHeader.Name;
        insert objpurPayHeader;
        
         aed0n7__Purchase_Credit_Header__c objPurchasecreditheader = new aed0n7__Purchase_Credit_Header__c();
        objPurchasecreditheader.aed0n7__Account__c = objAccount.Id;
        objPurchasecreditheader.aed0n7__Company__c = objComp.Id;
        objPurchasecreditheader.aed0n7__Currency_Exchange_Rate__c = 1;
        objPurchasecreditheader.aed0n7__Currency__c = objFromCurrency.Id;
        insert objPurchasecreditheader;
        aed0n7__Purchase_Refund_Header__c objPurchaserefundheader = new aed0n7__Purchase_Refund_Header__c();
        objPurchaserefundheader.aed0n7__Account__c = objAccount.Id;
        objPurchaserefundheader.aed0n7__Company__c = objComp.Id;
        objPurchaserefundheader.aed0n7__Refund_Source__c = 'PC';
        objPurchaserefundheader.aed0n7__Reference_ID__c=objPurchasecreditheader.Id;
        objPurchaserefundheader.aed0n7__Reference_Name__c=objPurchasecreditheader.Name;
        insert objPurchaserefundheader;

        objpurPayHeader = [SELECT Id,Name,aed0n7__Account__r.Id, aed0n7__Account__r.Name,aed0n7__Account__c  FROM aed0n7__Purchase_Payment_Header__c where id!=null];
 
        List<aedCn7__Client_Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aedCn7__Client_Prorated_Cash_Transaction__c>();
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans0= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat3.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat3.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans0;
        proratedCashTransList.add(proCashTrans0);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans1= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat3.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat3.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans1;
        proratedCashTransList.add(proCashTrans1);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans2= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat3.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat3.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans2;
        proratedCashTransList.add(proCashTrans2);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans3= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat3.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat3.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans3;
        proratedCashTransList.add(proCashTrans3);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans4= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat3.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat3.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans4;
        proratedCashTransList.add(proCashTrans4);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans5= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat3.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat3.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans5;
        proratedCashTransList.add(proCashTrans5);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans6= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans6;
        proratedCashTransList.add(proCashTrans6);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans7= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans7;
        proratedCashTransList.add(proCashTrans7);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans8= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans8;
        proratedCashTransList.add(proCashTrans8);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans9= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans9;
        proratedCashTransList.add(proCashTrans9);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans10= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans10;
        proratedCashTransList.add(proCashTrans10);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans11= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans11;
        proratedCashTransList.add(proCashTrans11);
        
         aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans12= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans12;
        proratedCashTransList.add(proCashTrans12);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans13= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans13;
        proratedCashTransList.add(proCashTrans13);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans14= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans14;
        proratedCashTransList.add(proCashTrans14);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans15= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'BP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans15;
        proratedCashTransList.add(proCashTrans15);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans16= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SP',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans16;
        proratedCashTransList.add(proCashTrans16);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans17= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SA',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans17;
        proratedCashTransList.add(proCashTrans17);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans18= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat3.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat3.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans18;
        proratedCashTransList.add(proCashTrans18);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans19= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat3.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat3.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans19;
        proratedCashTransList.add(proCashTrans19);
                
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans20= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans20;
        proratedCashTransList.add(proCashTrans20);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans21= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Goods');
        
        insert proCashTrans21;
        proratedCashTransList.add(proCashTrans21);
        
         aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans22= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'PR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans22;
        proratedCashTransList.add(proCashTrans22);
        
        aedCn7__Client_Prorated_Cash_Transaction__c proCashTrans23= new aedCn7__Client_Prorated_Cash_Transaction__c(aedCn7__CL_Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aedCn7__CL_Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aedCn7__CL_Account__c= objAccount.Id,aedCn7__CL_VAT_Code__c= objVat4.id,
                                                                           aedCn7__CL_Tax_Code_Name__c = objVat4.Name,
                                                                           aedCn7__CL_Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aedCn7__CL_Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aedCn7__CL_Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aedCn7__CL_Invoice_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aedCn7__CL_Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aedCn7__CL_Payment_Reference_ID__c='Test Purchases',
                                                                          aedCn7__CL_Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aedCn7__CL_Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aedCn7__CL_Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aedCn7__CL_Type__c = 'SR',
                                                                          aedCn7__CL_Date__c = Date.today(),
                                                                          aedCn7__CL_IS_Tax_EC__c = True,          
                                                                          aedCn7__CL_Nominal_Code__c = objcoa.id,
                                                                          aedCn7__CL_Currency__c = objCurrency.id,
                                                                          aedCn7__CL_FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_RC_Tax_Amount__c = 20.00,
                                                                          aedCn7__CL_FX_Tax_Amount__c = 10.00,
                                                                          aedCn7__CL_FX_Net_Amount__c = 20.00,          
                                                                          aedCn7__CL_Box_1__c = 10.00,
                                                                          aedCn7__CL_Box_2__c = 10.00,
                                                                          aedCn7__CL_Box_3__c = 10.00,
                                                                          aedCn7__CL_Box_4__c = 10.00,
                                                                          aedCn7__CL_Box_5__c = 20.00,
                                                                          aedCn7__CL_Box_6__c = 30.00,
                                                                          aedCn7__CL_Box_7__c = 50.00,
                                                                          aedCn7__CL_Box_8__c = 10.00,
                                                                          aedCn7__CL_Box_9__c = 10.00,
                                                                          aedCn7__CL_Product_Type__c= 'Services');
        
        insert proCashTrans23;
        proratedCashTransList.add(proCashTrans23);
                
        
           
        Test.startTest();
        SBClientVATUK.fillCashBoxes(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
   
    @isTest
    public static void fillCashBoxes10Test() {
        aed0n7__Tax_Legislation__c objTaxLegislation = new aed0n7__Tax_Legislation__c(Name = 'United Kingdom',aed0n7__Short_Code__c = '1');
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
        aed0n7__User_Company__c objusrcmp = new aed0n7__User_Company__c();
        objusrcmp.aed0n7__User__c = tuser.Id;
        objusrcmp.aed0n7__Current_Logged_In_Company__c = objComp.ID;
        insert objusrcmp;
        
         aed0n7__Chart_Of_Accounts__c objcoa = new aed0n7__Chart_Of_Accounts__c();
        objcoa.aed0n7__Nominal_Code__c = 5000;
        objcoa.Name = 'Test COA';
        objcoa.aed0n7__Nominal_Account_UID__c = 'AR7101';
        objcoa.aed0n7__Company__c=objusrcmp.aed0n7__Current_Logged_In_Company__c;
        objcoa.aed0n7__Reporting_Class__c='Cash and Bank';
        objcoa.aed0n7__Reverse_Sign_in_Management_Reports__c = false;
        insert objcoa;
        
         aed0n7__Currency__c objCurrency = new aed0n7__Currency__c();
        objCurrency.Name = 'Pound Sterling';
        objCurrency.aed0n7__Company__c =  objComp.ID;
        objCurrency.aed0n7__ISO_Code__c = 'GBP';
        insert objCurrency;
        
        aed0n7__Currency__c objFromCurrency = new aed0n7__Currency__c();
        objFromCurrency.Name = 'US Dollar';
		objFromCurrency.aed0n7__Company__c =  objComp.ID;
        objFromCurrency.aed0n7__ISO_Code__c = 'USD';
        insert objFromCurrency;
        
         Product2 objProduct = new Product2();
        objProduct.Name = 'Test Product';
        objProduct.aed0n7__Product_Type__c = 'Sales';
        objProduct.aed0n7__Company__c = objComp.Id;
        objProduct.aed0n7__Purchase_Account1__c = objcoa.Id;
        objProduct.Description = ' testing Product';
        insert objProduct;
        
        aed0n7__Tax_Treatment__c objTaxTreatment = new aed0n7__Tax_Treatment__c(Name = 'UK',
                                                                aed0n7__Tax_Legislation__c = objTaxLegislation.id,
                                                                aed0n7__Sort_Order__c = 1);
        insert objTaxTreatment;
         Account objAccount = new Account();
        objAccount.Name = 'Test Account';
        objAccount.aed0n7__Account_Type__c='Customer';
        objAccount.aed0n7__Nominal_Code__c = objcoa.Id;
        objAccount.aed0n7__VAT_Treatment__c ='UK';
        objAccount.aed0n7__Account_Type__c = 'Customer';
        objAccount.AccountNumber = 'TA1234';
        objAccount.aed0n7__Preferred_Currency1__c = objCurrency.id;
        objAccount.aed0n7__Email__c = 'test@companyname.com';
        objAccount.aed0n7__Company__c=  objComp.Id;   
        objAccount.aed0n7__Tax_Treatment__c=objTaxTreatment.Id;
        objAccount.Bank_Account_No__c= '12345678';
        objAccount.Emergency_Contract_Telephone_Number__c= '01234567891';
        objAccount.Sort_Code__c= '123456';
        insert objAccount;
        
        aed0n7__Account_Product_Default__c objAccountProduct = new aed0n7__Account_Product_Default__c();
        objAccountProduct.aed0n7__Account__c = objAccount.Id;
        objAccountProduct.aed0n7__Product__c=objProduct.Id ;
        objAccountProduct.aed0n7__Company__c=  objComp.Id;
        insert objAccountProduct;
        
       aed0n7__VAT__c objVat =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat;
        
         aed0n7__VAT__c objVat1 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'Not Applicable',
                                    aed0n7__Category__c = 'Others');
        insert objVat1;
        
        aed0n7__VAT__c objVat2 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Sales',aed0n7__Description__c = 'Sales VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat2;
        
        aed0n7__VAT__c objVat3 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'Acquisition Tax',
                                    aed0n7__Category__c = 'Others');
        insert objVat3;
        
        aed0n7__VAT__c objVat4 =  new aed0n7__VAT__c(Name = 'Test VAT',
                                    aed0n7__Rate__c = 10,aed0n7__Company__c = objComp.Id, 
                                    aed0n7__Type__c='Purchases',
                                    aed0n7__Description__c = 'Purchases VAT',
                                    aed0n7__Additional_Category__c = 'OSS/IOSS',
                                    aed0n7__Category__c = 'Outside Scope');
        insert objVat4;
        
        
        

        
        aed0n7__Bank_Payment_Header__c objbpHeader = new aed0n7__Bank_Payment_Header__c();
        objbpHeader.aed0n7__Account__c = objAccount.Id;
        objbpHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbpHeader.aed0n7__Date__c = Date.today();
        objbpHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbpHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbpHeader;
        
        aed0n7__Bank_Receipt_Header__c objbrHeader = new aed0n7__Bank_Receipt_Header__c();
        objbrHeader.aed0n7__Account__c = objAccount.Id;
        objbrHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objbrHeader.aed0n7__Date__c = Date.today();
        objbrHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objbrHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objbrHeader;
        
         aed0n7__Purchase_Invoice_Header__c objpiHeader = new aed0n7__Purchase_Invoice_Header__c();
        objpiHeader.aed0n7__Account__c = objAccount.Id;
        objpiHeader.aed0n7__Company__c =  objusrcmp.aed0n7__Current_Logged_In_Company__c;   
        objpiHeader.aed0n7__Invoice_Date__c = Date.today();
        objpiHeader.aed0n7__Currency_Exchange_Rate__c = 1.2;
        objpiHeader.aed0n7__Currency__c = objCurrency.Id;
        insert objpiHeader;
        
       aed0n7__Purchase_Payment_Header__c objpurPayHeader = new aed0n7__Purchase_Payment_Header__c();
        objpurPayHeader.aed0n7__Account__c = objAccount.Id;
        objpurPayHeader.aed0n7__Company__c = objComp.id;
        objpurPayHeader.aed0n7__Currency__c = objFromCurrency.Id;
        objpurPayHeader.aed0n7__Invoice_Reference_ID__c=objpiHeader.Id;
        objpurPayHeader.aed0n7__Invoice_Reference_Name__c=objpiHeader.Name;
        insert objpurPayHeader;
        
         aed0n7__Purchase_Credit_Header__c objPurchasecreditheader = new aed0n7__Purchase_Credit_Header__c();
        objPurchasecreditheader.aed0n7__Account__c = objAccount.Id;
        objPurchasecreditheader.aed0n7__Company__c = objComp.Id;
        objPurchasecreditheader.aed0n7__Currency_Exchange_Rate__c = 1;
        objPurchasecreditheader.aed0n7__Currency__c = objFromCurrency.Id;
        insert objPurchasecreditheader;
        aed0n7__Purchase_Refund_Header__c objPurchaserefundheader = new aed0n7__Purchase_Refund_Header__c();
        objPurchaserefundheader.aed0n7__Account__c = objAccount.Id;
        objPurchaserefundheader.aed0n7__Company__c = objComp.Id;
        objPurchaserefundheader.aed0n7__Refund_Source__c = 'PC';
        objPurchaserefundheader.aed0n7__Reference_ID__c=objPurchasecreditheader.Id;
        objPurchaserefundheader.aed0n7__Reference_Name__c=objPurchasecreditheader.Name;
        insert objPurchaserefundheader;

        objpurPayHeader = [SELECT Id,Name,aed0n7__Account__r.Id, aed0n7__Account__r.Name,aed0n7__Account__c  FROM aed0n7__Purchase_Payment_Header__c where id!=null];
 
        List<aed0n7__Prorated_Cash_Transaction__c> proratedCashTransList =  new List<aed0n7__Prorated_Cash_Transaction__c>();
        aed0n7__Prorated_Cash_Transaction__c proCashTrans0= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat3.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat3.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'PP',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans0;
        proratedCashTransList.add(proCashTrans0);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans1= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat3.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat3.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'PA',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans1;
        proratedCashTransList.add(proCashTrans1);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans2= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat3.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat3.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'BR',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans2;
        proratedCashTransList.add(proCashTrans2);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans3= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat3.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat3.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'BP',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans3;
        proratedCashTransList.add(proCashTrans3);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans4= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat3.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat3.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'SP',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans4;
        proratedCashTransList.add(proCashTrans4);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans5= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat3.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat3.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'SA',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans5;
        proratedCashTransList.add(proCashTrans5);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans6= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'PP',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Services');
        
        insert proCashTrans6;
        proratedCashTransList.add(proCashTrans6);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans7= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'PA',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Services');
        
        insert proCashTrans7;
        proratedCashTransList.add(proCashTrans7);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans8= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'BR',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Services');
        
        insert proCashTrans8;
        proratedCashTransList.add(proCashTrans8);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans9= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'BP',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Services');
        
        insert proCashTrans9;
        proratedCashTransList.add(proCashTrans9);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans10= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'SP',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Services');
        
        insert proCashTrans10;
        proratedCashTransList.add(proCashTrans10);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans11= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'SA',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Services');
        
        insert proCashTrans11;
        proratedCashTransList.add(proCashTrans11);
        
         aed0n7__Prorated_Cash_Transaction__c proCashTrans12= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'PP',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans12;
        proratedCashTransList.add(proCashTrans12);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans13= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'PA',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans13;
        proratedCashTransList.add(proCashTrans13);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans14= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'BR',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans14;
        proratedCashTransList.add(proCashTrans14);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans15= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'BP',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans15;
        proratedCashTransList.add(proCashTrans15);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans16= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'SP',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans16;
        proratedCashTransList.add(proCashTrans16);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans17= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'SA',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans17;
        proratedCashTransList.add(proCashTrans17);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans18= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat3.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat3.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'PR',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans18;
        proratedCashTransList.add(proCashTrans18);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans19= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat3.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat3.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat3.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat3.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat3.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'SR',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans19;
        proratedCashTransList.add(proCashTrans19);
                
        aed0n7__Prorated_Cash_Transaction__c proCashTrans20= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'PR',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans20;
        proratedCashTransList.add(proCashTrans20);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans21= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'SR',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Goods');
        
        insert proCashTrans21;
        proratedCashTransList.add(proCashTrans21);
        
         aed0n7__Prorated_Cash_Transaction__c proCashTrans22= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'PR',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Services');
        
        insert proCashTrans22;
        proratedCashTransList.add(proCashTrans22);
        
        aed0n7__Prorated_Cash_Transaction__c proCashTrans23= new aed0n7__Prorated_Cash_Transaction__c(aed0n7__Company__c = objusrcmp.aed0n7__Current_Logged_In_Company__c,
                                                                         	aed0n7__Invoice_Reference_Name__c = objpurPayHeader.Name,
                                                                           aed0n7__Account__c= objAccount.Id,aed0n7__VAT_Code__c= objVat4.id,
                                                                           aed0n7__Tax_Code_Name__c = objVat4.Name,
                                                                           aed0n7__Tax_Code_Type__c = objVat4.aed0n7__Type__c,
                                                                           aed0n7__Tax_Category__c = objVat4.aed0n7__Category__c,
                                                                           aed0n7__Tax_Additional_Category__c = objVat4.aed0n7__Additional_Category__c,
                                                                           aed0n7__Invoice_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_ID__c = 'Test',
                                                                          aed0n7__Invoice_Transaction_Reference_Name__c = 'Test',
                                                                          aed0n7__Payment_Reference_ID__c='Test Purchases',
                                                                          aed0n7__Payment_Reference_Name__c= objpurPayHeader.Name,
                                                                          aed0n7__Payment_Transaction_Reference_ID__c= 'Test Purchases',
                                                                          aed0n7__Payment_Transaction_Reference_Name__c='Test Purchases',          
                                                                          aed0n7__Type__c = 'SR',
                                                                          aed0n7__Date__c = Date.today(),
                                                                          aed0n7__IS_Tax_EC__c = True,          
                                                                          aed0n7__Nominal_Code__c = objcoa.id,
                                                                          aed0n7__Currency__c = objCurrency.id,
                                                                          aed0n7__FX_ACQ_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_RC_Tax_Amount__c = 20.00,
                                                                          aed0n7__FX_Tax_Amount__c = 10.00,
                                                                          aed0n7__FX_Net_Amount__c = 20.00,          
                                                                          aed0n7__Box_1__c = 10.00,
                                                                          aed0n7__Box_2__c = 10.00,
                                                                          aed0n7__Box_3__c = 10.00,
                                                                          aed0n7__Box_4__c = 10.00,
                                                                          aed0n7__Box_5__c = 20.00,
                                                                          aed0n7__Box_6__c = 30.00,
                                                                          aed0n7__Box_7__c = 50.00,
                                                                          aed0n7__Box_8__c = 10.00,
                                                                          aed0n7__Box_9__c = 10.00,
                                                                          aed0n7__Product_Type__c= 'Services');
        
        insert proCashTrans23;
        proratedCashTransList.add(proCashTrans23);
                
        
           
        Test.startTest();
        SBClientVATUK.fillCashBoxesAedon(proratedCashTransList);
        Test.stopTest();
        System.assertEquals('Test VAT',objVat.Name);
    }
    
}