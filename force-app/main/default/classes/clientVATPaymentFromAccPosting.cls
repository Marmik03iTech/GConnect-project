global with sharing class clientVATPaymentFromAccPosting {
    
    global static Boolean isErrorReturn{get;set;}
    global static String errorMessageReturn{get;set;}
    global Date fromDate { get; set; }
    global Date toDate { get; set; }
    global String bankAccount { get; set; }
    global String journalDescription { get; set; }
    
    global string createKV(List<Account> accList, Date selectedFromDate, Date selectedToDate){
        fromDate = selectedFromDate; 
        toDate = selectedToDate; 
        
        String userId;
        if(!Test.isRunningTest()) {
            userId = String.valueOf(UserInfo.getUserId()); 
        } else {
            User u = [select Id,Name,Email from User where Email='testuser@gmail.com' WITH SECURITY_ENFORCED];
            userId = u.Id;
        }
        
        aed0n7__User_Company__c userCompany=[Select Id,aed0n7__Current_Logged_In_Company__c,aed0n7__User__c from aed0n7__User_Company__c where aed0n7__User__c=:userId WITH SECURITY_ENFORCED limit 1];
        String compnayId = userCompany.aed0n7__Current_Logged_In_Company__c;
        
        if(accList.size() > 0){ 
            List<aedCn7__Client_Sales_Invoice_Header__c> csihList = [Select id,Name,aedCn7__End_User__c,aedCn7__CL_Amount_Due__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__r.Name,aedCn7__CL_Account__r.aed0n7__Tax_Country__c,aedCn7__Client_Account_Lookup__r.Id,
                                                                     aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c,aedCn7__Client_Account_Lookup__r.aedCn7__Post_FRS_Income__c,
                                                                     aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Effective_Date__c,aedCn7__CL_Invoice_Date__c,aedCn7__Client_Account_Lookup__r.aedCn7__Flat_Rate_VAT_First_Year_Discount__c,
                                                                     aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Flat_Rate__c,aedCn7__CL_VAT_Liability__c,aedCn7__CL_Total_Tax_Payable__c,aedCn7__CL_Analysis_1__c,aedCn7__CL_Analysis_2__c,aedCn7__CL_Account__c,
                                                                     aedCn7__Client_Account_Lookup__c from aedCn7__Client_Sales_Invoice_Header__c where aedCn7__Client_Account_Lookup__c =: accList[0].Id and aedCn7__CL_Company__c =: compnayId and aedCn7__CL_Invoice_Date__c <=: toDate and aedCn7__CL_Invoice_Date__c >=: fromDate
                                                                     and aedCn7__CL_Posting_Status__c =: 'Posted' WITH SECURITY_ENFORCED ];
            
            system.debug('csihList: '+csihList);
            
            //KP -> ID --> KI --> all details
            String taxLeglisation = '';
            aed0n7__Chart_Of_Accounts__c chartAccountDebit1 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='9840' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
            aed0n7__Chart_Of_Accounts__c chartAccountCredit1 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Debit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='9830' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
            aed0n7__Chart_Of_Accounts__c chartAccountCredit2 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Debit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='9670' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
            List <aedCn7__Client_Accrual_Transactions__c> accrualTrnObjList = new List<aedCn7__Client_Accrual_Transactions__c>();
            
            if(csihList.size() > 0){ 
                //Condition1: Check if VAT number is present for Client Account
                //Condition2: If VAT Number present, check VAT Effective date is present and (set FRSI adjusted to discount - already done)
                //Condition3: If VAT Number absent, don't check VAT Effective date, don't adjust the discount. Use FRSI as it is.
                
                for(aedCn7__Client_Sales_Invoice_Header__c csih : csihList){            
                    if(accList[0].aedCn7__Client_VAT_Number__c != null && accList[0].aedCn7__Client_VAT_Number__c != '' && accList[0].aedCn7__VAT_Registered__c == 'VAT Registered'){
                        string dateInString = accList[0].aedCn7__VAT_Effective_Date__c.format();
                        Integer daysBetween = accList[0].aedCn7__VAT_Effective_Date__c.daysBetween(csih.aedCn7__CL_Invoice_Date__c);
                        if(daysBetween <= 365 && daysBetween > 0){
                            Decimal flatRateFirstYearDiscount =  accList[0].aedCn7__Flat_Rate_VAT_First_Year_Discount__c != null ?  accList[0].aedCn7__Flat_Rate_VAT_First_Year_Discount__c : 0.00;
                            Decimal netVATFlatRate =  accList[0].aedCn7__VAT_Flat_Rate__c - flatRateFirstYearDiscount;
                            
                            csih.aedCn7__CL_VAT_Liability__c = csih.aedCn7__CL_Total_Tax_Payable__c * 6  * (netVATFlatRate / 100);
                            csih.aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c = csih.aedCn7__CL_Total_Tax_Payable__c - csih.aedCn7__CL_VAT_Liability__c;   
                        }else{
                            csih.aedCn7__CL_VAT_Liability__c  = csih.aedCn7__CL_Total_Tax_Payable__c * 6  * ((accList[0].aedCn7__VAT_Flat_Rate__c) /100);
                            csih.aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c  = csih.aedCn7__CL_Total_Tax_Payable__c - csih.aedCn7__CL_VAT_Liability__c;                       
                        }
                    }else{
                        csih.aedCn7__CL_VAT_Liability__c  = csih.aedCn7__CL_Total_Tax_Payable__c * 6  * ((accList[0].aedCn7__VAT_Flat_Rate__c) /100);
                        csih.aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c  = csih.aedCn7__CL_Total_Tax_Payable__c - csih.aedCn7__CL_VAT_Liability__c; 
                    }
                }
                csihList =  aed0n7.aedonAppExUtils.aedonUpdate(csihList);
                
                csihList = [Select id,Name,aedCn7__CL_Amount_Due__c,aedCn7__CL_Company__r.aed0n7__Tax_Legislation__r.aed0n7__Short_Code__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__r.Name,aedCn7__CL_Account__r.aed0n7__Tax_Country__c,aedCn7__Client_Account_Lookup__r.Id,
                            aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c,aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c,aedCn7__Client_Account_Lookup__r.aedCn7__Post_FRS_Income__c,aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Effective_Date__c,aedCn7__CL_Invoice_Date__c,
                            aedCn7__Client_Account_Lookup__r.aedCn7__Flat_Rate_VAT_First_Year_Discount__c,aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Flat_Rate__c,aedCn7__CL_VAT_Liability__c,aedCn7__CL_Total_Tax_Payable__c,aedCn7__CL_Analysis_1__c,
                            aedCn7__CL_Analysis_2__c,aedCn7__CL_Account__c,aedCn7__Client_Account_Lookup__c from aedCn7__Client_Sales_Invoice_Header__c where Id IN: csihList WITH SECURITY_ENFORCED];
                
                List<aedCn7__Client_Sales_Invoice_Transactions__c> csitList = [SELECT Id,Name,aedCn7__CL_Acquisition_Tax_Amount__c,aedCn7__CL_Currency_Exchange_Rate__c,aedCn7__CL_Product__c,aedCn7__CL_Product__r.Name,aedCn7__CL_Product__r.aed0n7__Display_Label_Product_UI__c,aedCn7__CL_Product_Code__c,aedCn7__CL_Product_Description__c,aedCn7__CL_Quantity__c,aedCn7__CL_Tax_Rate__c,aedCn7__CL_External_Product_Description__c ,
                                                                               aedCn7__CL_Sale_VAT__r.Name,aedCn7__CL_Nominal_Code__r.Name,aedCn7__CL_Fx_Tax_Payable__c,aedCn7__CL_Customer_Reference__c,aedCn7__CL_Allocated_Credit__c,aedCn7__CL_Paid_Amount__c,aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c,
                                                                               aedCn7__CL_Currency__c,aedCn7__CL_Description__c,aedCn7__Client_Net_Transaction_Amount__c,aedCn7__CL_Amount__c,aedCn7__CL_Company__c,aedCn7__CL_Company__r.Name,aedCn7__CL_Discount__c,aedCn7__CL_Discount_Value__c,aedCn7__CL_Unit_Price__c,
                                                                               aedCn7__CL_Tax_Payable__c,aedCn7__Client_Sales_Invoice_Header__c,aedCn7__CL_Payment_Status__c,aedCn7__CL_Posting_Status__c,aedCn7__CL_Sale_VAT__c,aedCn7__CL_Sale_VAT__r.aed0n7__Display_Label_UI1__c,aedCn7__CL_Nominal_Code__c,
                                                                               aedCn7__CL_Analysis_1__c,aedCn7__CL_Analysis_2__c,aedCn7__CL_Analysis_3__c,aedCn7__CL_Analysis_4__c,aedCn7__CL_Analysis_5__c,aedCn7__CL_Analysis_6__c,aedCn7__CL_Analysis_7__c,aedCn7__CL_Analysis_8__c,aedCn7__CL_Analysis_9__c,aedCn7__CL_Analysis_10__c,
                                                                               aedCn7__CL_Sale_VAT__r.aed0n7__Type__c,aedCn7__CL_Sale_VAT__r.aed0n7__Category__c,aedCn7__CL_Sale_VAT__r.aed0n7__Additional_Category__c,aedCn7__CL_Sale_VAT__r.aed0n7__Is_EC__c,aedCn7__CL_Nominal_Code__r.aed0n7__Nominal_Account_UID__c,
                                                                               aedCn7__CL_RC_Tax_Amount__c, aedCn7__CL_Nominal_Code__r.aed0n7__Nominal_Account__c,aedCn7__CL_Fx_Amount__c,aedCn7__CL_Fx_Net_Transaction_Amount__c,aedCn7__CL_Outstanding_Amount__c,aedCn7__CL_VAT_Return__c,
                                                                               aedCn7__CL_Product__r.aed0n7__Product_Category__c,aedCn7__CL_Sale_VAT__r.aed0n7__Product_Type__c,aedCn7__CL_VAT_Return__r.Name,
                                                                               aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Invoice_Date__c,aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Account__r.aed0n7__Tax_Country__c, aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__r.Name,
                                                                               aedCn7__Client_Sales_Invoice_Header__r.Id,aedCn7__Client_Sales_Invoice_Header__r.Name, aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Company__r.aed0n7__Tax_Legislation__r.aed0n7__Short_Code__c
                                                                               from aedCn7__Client_Sales_Invoice_Transactions__c where aedCn7__Client_Sales_Invoice_Header__c IN :csihList WITH SECURITY_ENFORCED];
                
                List<Id> coaId=new List<Id>();
                
                for(aedCn7__Client_Sales_Invoice_Transactions__c siTransIterate : csitList){
                    coaId.add(siTransIterate.aedCn7__CL_Nominal_Code__c);
                }
                
                Set<String> coaUniqueKeys = new Set<String>();
                coaUniqueKeys.add('9810'); //K-Accounts Receivable - Dr 
                coaUniqueKeys.add('9840'); //K-Output VAT on Sales - Cr
                coaUniqueKeys.add('9670'); //K-Flat Rate Scheme Income - Cr
                coaUniqueKeys.add('9600'); //K-Courier Income - Cr
                coaUniqueKeys.add('9700'); //K-Allowable Expenses - Dr
                coaUniqueKeys.add('9750'); //K-Disallowable Expenses - Dr
                
                List<aed0n7__Chart_Of_Accounts__c> coaList = [Select Id, aed0n7__Nominal_Account_UID__c, aed0n7__Nominal_Account__c, aed0n7__Debit__c, aed0n7__Credit__c,aed0n7__Ledger_Balance__c, aed0n7__Balance__c,aed0n7__Nominal_Code__c
                                                              FROM aed0n7__Chart_Of_Accounts__c
                                                              WHERE aed0n7__Nominal_Account_UID__c IN : coaUniqueKeys AND aed0n7__Company__c = :userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED  ];
                
                List<aed0n7__Chart_Of_Accounts__c> coaTransList = [Select Id, aed0n7__Nominal_Account_UID__c, aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c, aed0n7__Debit__c, aed0n7__Credit__c, aed0n7__Balance__c,aed0n7__Nominal_Code__c
                                                                   FROM aed0n7__Chart_Of_Accounts__c
                                                                   WHERE Id IN : coaId AND aed0n7__Company__c = :userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED  ];		  
                
                
                Map<String,aed0n7__Chart_Of_Accounts__c> coaMap = new Map<String,aed0n7__Chart_Of_Accounts__c>();
                Map<String,Decimal> coaLedgerBalance = new Map<String,Decimal>();
                Map<Id,Decimal> coaTransLedgerBalance = new Map<Id,Decimal>();
                
                for(aed0n7__Chart_Of_Accounts__c coa : coaList){
                    coaMap.put(coa.aed0n7__Nominal_Account_UID__c, coa);
                    coaLedgerBalance.put(coa.aed0n7__Nominal_Account_UID__c, coa.aed0n7__Ledger_Balance__c);
                }
                
                for(aed0n7__Chart_Of_Accounts__c coaTrans : coaTransList){
                    coaMap.put(coaTrans.Id, coaTrans);
                    coaTransLedgerBalance.put(coaTrans.Id, coaTrans.aed0n7__Ledger_Balance__c);
                }
                
                for(aedCn7__Client_Sales_Invoice_Transactions__c sit : csitList){
                    taxLeglisation = sit.aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Company__r.aed0n7__Tax_Legislation__r.aed0n7__Short_Code__c;
                    Decimal vatLiability = 0;
                    if(accList[0].aedCn7__Client_VAT_Number__c != null && accList[0].aedCn7__Client_VAT_Number__c != '' && accList[0].aedCn7__VAT_Registered__c == 'VAT Registered'){
                        string dateInString = accList[0].aedCn7__VAT_Effective_Date__c.format();
                        Integer daysBetween = accList[0].aedCn7__VAT_Effective_Date__c.daysBetween(sit.aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Invoice_Date__c);
                        if(daysBetween <= 365 && daysBetween > 0){
                            Decimal flatRateFirstYearDiscount = accList[0].aedCn7__Flat_Rate_VAT_First_Year_Discount__c != null ? accList[0].aedCn7__Flat_Rate_VAT_First_Year_Discount__c : 0.00;
                            Decimal netVATFlatRate = accList[0].aedCn7__VAT_Flat_Rate__c - flatRateFirstYearDiscount;
                            
                            vatLiability = (sit.aedCn7__CL_Tax_Payable__c/sit.aedCn7__CL_Currency_Exchange_Rate__c) * 6  * (netVATFlatRate / 100).setScale(2);
                            
                        }else{
                            vatLiability  = (sit.aedCn7__CL_Tax_Payable__c/sit.aedCn7__CL_Currency_Exchange_Rate__c) * 6  *  ((accList[0].aedCn7__VAT_Flat_Rate__c) /100);
                        }
                    }else{
                        vatLiability  = (sit.aedCn7__CL_Tax_Payable__c/sit.aedCn7__CL_Currency_Exchange_Rate__c) * 6  *  ((accList[0].aedCn7__VAT_Flat_Rate__c) /100);
                    }
                    
                    //Insert to Accrual Transaction
                    aedCn7__Client_Accrual_Transactions__c accrualTrnObj = new aedCn7__Client_Accrual_Transactions__c();
                    accrualTrnObj.aedCn7__CL_Company__c = userCompany.aed0n7__Current_Logged_In_Company__c;
                    accrualTrnObj.aedCn7__CL_Account__c = accList[0].Id;
                    if(String.isNotBlank(sit.aedCn7__CL_Product__c)) {
                        accrualTrnObj.aedCn7__CL_Product__c = sit.aedCn7__CL_Product__c;
                    }
                    accrualTrnObj.aedCn7__CL_Currency__c=sit.aedCn7__CL_Currency__c;
                    accrualTrnObj.aedCn7__CL_Description__c=sit.aedCn7__CL_External_Product_Description__c;
                    if(String.isNotBlank(sit.aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Account__r.aed0n7__Tax_Country__c)) {
                        accrualTrnObj.aedCn7__CL_Country__c=sit.aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Account__r.aed0n7__Tax_Country__c;
                    }
                    if(String.isNotBlank(sit.aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__r.Name)) {
                        accrualTrnObj.aedCn7__CL_Tax_Treatment__c=sit.aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__r.Name;
                    }
                    accrualTrnObj.aedCn7__CL_Nominal_Code__c=coaMap.get(sit.aedCn7__CL_Nominal_Code__c).Id;
                    accrualTrnObj.aedCn7__CL_Posting_Date__c=sit.aedCn7__Client_Sales_Invoice_Header__r.aedCn7__CL_Invoice_Date__c;
                    if(String.isNotBlank(sit.aedCn7__CL_Product__r.aed0n7__Product_Category__c)) {
                        accrualTrnObj.aedCn7__CL_Product_Category__c=sit.aedCn7__CL_Product__r.aed0n7__Product_Category__c;
                    }
                    if(String.isNotBlank(sit.aedCn7__CL_Sale_VAT__r.aed0n7__Product_Type__c)) {
                        //accrualTrnObj.Product_Type__c=sit.Product__r.Product_Type__c;
                        accrualTrnObj.aedCn7__CL_Product_Type__c= sit.aedCn7__CL_Sale_VAT__r.aed0n7__Product_Type__c;
                    } 
                    accrualTrnObj.aedCn7__CL_ReferenceId__c=sit.aedCn7__Client_Sales_Invoice_Header__r.Id;
                    accrualTrnObj.aedCn7__CL_Reference_Name__c=sit.aedCn7__Client_Sales_Invoice_Header__r.Name;
                    accrualTrnObj.aedCn7__CL_TransactionId__c=sit.Id;
                    accrualTrnObj.aedCn7__CL_Transaction_Name__c=sit.Name;
                    accrualTrnObj.aedCn7__CL_Transaction_Type__c='KI';
                    accrualTrnObj.aedCn7__CL_VAT_Code__c=sit.aedCn7__CL_Sale_VAT__c;
                    accrualTrnObj.aedCn7__CL_Tax_Rate__c=sit.aedCn7__CL_Tax_Rate__c;
                    accrualTrnObj.aedCn7__CL_Tax_Code_Type__c=sit.aedCn7__CL_Sale_VAT__r.aed0n7__Type__c;
                    accrualTrnObj.aedCn7__CL_Tax_Code_Name__c=sit.aedCn7__CL_Sale_VAT__r.Name;
                    if(String.isNotBlank(sit.aedCn7__CL_Sale_VAT__r.aed0n7__Category__c)) {
                        accrualTrnObj.aedCn7__CL_Tax_Category__c=sit.aedCn7__CL_Sale_VAT__r.aed0n7__Category__c;
                    }
                    if(String.isNotBlank(sit.aedCn7__CL_Sale_VAT__r.aed0n7__Additional_Category__c)) {
                        accrualTrnObj.aedCn7__CL_Tax_Additional_Category__c=sit.aedCn7__CL_Sale_VAT__r.aed0n7__Additional_Category__c;
                    }
                    
                    system.debug('sit: '+sit.aedCn7__CL_Acquisition_Tax_Amount__c);
                    accrualTrnObj.aedCn7__CL_IS_Tax_EC__c=sit.aedCn7__CL_Sale_VAT__r.aed0n7__Is_EC__c;
                    accrualTrnObj.aedCn7__CL_Net_Amount__c=sit.aedCn7__Client_Net_Transaction_Amount__c;
                    accrualTrnObj.aedCn7__CL_FX_Net_Amount__c=(sit.aedCn7__Client_Net_Transaction_Amount__c/sit.aedCn7__CL_Currency_Exchange_Rate__c).setScale(2);
                    accrualTrnObj.aedCn7__CL_Tax_Amount__c=sit.aedCn7__CL_Tax_Payable__c;
                    accrualTrnObj.aedCn7__CL_FX_Tax_Amount__c = vatLiability.setScale(2);
                    accrualTrnObj.aedCn7__CL_Gross_Amount__c=sit.aedCn7__CL_Amount__c;
                    accrualTrnObj.aedCn7__CL_FX_Gross_Amount__c=(sit.aedCn7__CL_Amount__c/sit.aedCn7__CL_Currency_Exchange_Rate__c).setScale(2);
                    //accrualTrnObj.CL_ACQ_Tax_Amount__c=sit.CL_Acquisition_Tax_Amount__c;
                    //accrualTrnObj.CL_FX_ACQ_Tax_Amount__c=(sit.CL_Acquisition_Tax_Amount__c/sit.CL_Currency_Exchange_Rate__c).setScale(2);
                    //accrualTrnObj.CL_FX_RC_Tax_Amount__c=(sit.CL_RC_Tax_Amount__c/sit.CL_Currency_Exchange_Rate__c).setScale(2);
                    //accrualTrnObj.CL_RC_Tax_Amount__c=sit.CL_RC_Tax_Amount__c;
                    accrualTrnObjList.add(accrualTrnObj);
                }
                
                
                if(accrualTrnObjList != null && accrualTrnObjList.size() > 0)   {
                    if(taxLeglisation == 'UK') {
                        accrualTrnObjList = SBclientVATUK.fillAccrualBoxes(accrualTrnObjList); 
                    } else if(taxLeglisation == 'IE') {
                        //accrualTrnObjList = VATIreland.fillAccrualBoxes(accrualTrnObjList);  
                    }
                }
                accrualTrnObjList = aed0n7.aedonAppExUtils.aedonInsert(accrualTrnObjList);
                
                List<aedCn7__VAT_Payment__c> kvhList = new List<aedCn7__VAT_Payment__c>();
                
                for(aedCn7__Client_Sales_Invoice_Header__c csih : csihList){    
                    if(csih.aedCn7__CL_Amount_Due__c == 0){
                        aedCn7__VAT_Payment__c mjh = new aedCn7__VAT_Payment__c();
                        mjh.aedCn7__CL_Date__c = date.today();
                        mjh.aedCn7__Journal_Description__c = csih.Name;
                        mjh.aedCn7__Client_Sales_Invoices__c = csih.Id;
                        kvhList.add(mjh);
                	}
                }
                
                kvhList = aed0n7.aedonAppExUtils.aedonInsert(kvhList);
                
                kvhList = [Select Id, Name, aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Total_Tax_Payable__c, aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Account__c,aedCn7__Client_Sales_Invoices__r.aedCn7__End_User__c,
                           aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Analysis_1__c, aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Analysis_2__c,aedCn7__Client_Sales_Invoices__r.aedCn7__CL_VAT_Liability__c,
                           aedCn7__Client_Sales_Invoices__r.aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c
                           from aedCn7__VAT_Payment__c where ID IN: kvhList WITH SECURITY_ENFORCED];
                
                List<aedCn7__VAT_Payment_Transactions__c> mjList = new List<aedCn7__VAT_Payment_Transactions__c>();
                
                for(aedCn7__VAT_Payment__c mjh : kvhList){
                    if(accList[0].aedCn7__VAT_Registered__c == 'VAT Registered' && accList[0].aedCn7__Client_VAT_Number__c != null && accList[0].aedCn7__Client_VAT_Number__c != ''){
                        aedCn7__VAT_Payment_Transactions__c mjtDebit1 = new aedCn7__VAT_Payment_Transactions__c();
                        mjtDebit1.aedCn7__VAT_Payment__c = mjh.Id;
                        mjtDebit1.aedCn7__CL_Nominal_Code__c = chartAccountDebit1.Id;
                        mjtDebit1.aedCn7__Debit__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Total_Tax_Payable__c;
                        mjtDebit1.aedCn7__Analysis_1__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Analysis_1__c;
                        mjtDebit1.aedCn7__Analysis_2__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Analysis_2__c;
                        mjtDebit1.aedCn7__Account__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Account__c;
                        mjtDebit1.aedCn7__CL_Account__c = accList[0].Id;
                        mjtDebit1.aedCn7__End_User__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__End_User__c;
                        mjList.add(mjtDebit1);
                        
                        
                        aedCn7__VAT_Payment_Transactions__c mjtCredit1 = new aedCn7__VAT_Payment_Transactions__c();
                        mjtCredit1.aedCn7__VAT_Payment__c = mjh.Id;
                        mjtCredit1.aedCn7__CL_Nominal_Code__c = chartAccountCredit1.Id;
                        mjtCredit1.aedCn7__Credit__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_VAT_Liability__c;
                        mjtCredit1.aedCn7__Analysis_1__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Analysis_1__c;
                        mjtCredit1.aedCn7__Analysis_2__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Analysis_2__c;
                        mjtCredit1.aedCn7__Account__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Account__c;
                        mjtCredit1.aedCn7__CL_Account__c = accList[0].Id;
                        mjtCredit1.aedCn7__End_User__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__End_User__c;
                        mjList.add(mjtCredit1);
                        
                        aedCn7__VAT_Payment_Transactions__c mjtCredit2 = new aedCn7__VAT_Payment_Transactions__c();
                        mjtCredit2.aedCn7__VAT_Payment__c = mjh.Id;
                        mjtCredit2.aedCn7__CL_Nominal_Code__c = chartAccountCredit2.Id;
                        mjtCredit2.aedCn7__Credit__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c;
                        mjtCredit2.aedCn7__Analysis_1__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Analysis_1__c;
                        mjtCredit2.aedCn7__Analysis_2__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Analysis_2__c;
                        mjtCredit2.aedCn7__Account__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__CL_Account__c;
                        mjtCredit2.aedCn7__CL_Account__c = accList[0].Id;
                        mjtCredit2.aedCn7__End_User__c = mjh.aedCn7__Client_Sales_Invoices__r.aedCn7__End_User__c;
                        mjList.add(mjtCredit2);
                    }
                }
				mjList = aed0n7.aedonAppExUtils.aedonInsert(mjList); 
            }
        }
        return errorMessageReturn;       
    }
}