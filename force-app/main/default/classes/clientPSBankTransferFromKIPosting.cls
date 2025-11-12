global with sharing class clientPSBankTransferFromKIPosting {
	
    global static Boolean isErrorReturn{get;set;}
    global static String errorMessageReturn{get;set;}
    global Date paymentDate { get; set; }
    global String bankAccount { get; set; }
    global String journalDescription { get; set; }
    
    global string createKT(List<aedCn7__Client_Sales_Invoice_Header__c> siList, Date selectedDate, String selectedPicklistValue, String selectedJournalDescription){
        paymentDate = selectedDate; 
        bankAccount = selectedPicklistValue;
        journalDescription = selectedJournalDescription;
        
        String userId;
        if(!Test.isRunningTest()) {
            userId = String.valueOf(UserInfo.getUserId()); 
        } else {
            User u = [select Id,Name,Email from User where Email='testuser@gmail.com' WITH SECURITY_ENFORCED];
            userId = u.Id;
        }
        
        aed0n7__User_Company__c userCompany=[Select Id,aed0n7__Current_Logged_In_Company__c,aed0n7__User__c from aed0n7__User_Company__c where aed0n7__User__c=:userId WITH SECURITY_ENFORCED limit 1];
        String compnayId = userCompany.aed0n7__Current_Logged_In_Company__c;
        
        //KP -> ID --> KI --> all details
        
        aed0n7__Chart_Of_Accounts__c chartAccountDebit1 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='8100' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        aed0n7__Chart_Of_Accounts__c chartAccountCredit1 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Debit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='8110' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        aed0n7__Chart_Of_Accounts__c chartAccountDebit2 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='7601' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        aed0n7__Chart_Of_Accounts__c chartAccountCredit2 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Debit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where Id=: bankAccount AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        
    	if(siList.size() > 0){ 
            
            Decimal ktValue = 0.00;
            
            if((siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c != null && siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c != '') 
            	&& siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Registered__c == 'VAT Registered' 
                && siList[0].Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c){
              		ktValue = siList[0].Pay_Sheet__r.Total_Income_VAT__c != 0.00 ? siList[0].Pay_Sheet__r.Total_Income_VAT__c : 0.00;
            }
            if((siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c == null || siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c == '') 
             	&& siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Registered__c == 'VAT Registered' 
                && siList[0].Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c){
                    ktValue = 0.00;
            }
            if((siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c == null || siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c == '') 
                && siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Registered__c == 'Not Registered' 
                && siList[0].Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c){
                	ktValue = 0.00;
            }
            if(!siList[0].Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c){
            		ktValue = 0.00;
            }
            
            if(ktValue != 0.00 && !siList[0].Pay_Sheet__r.Below_Minimum_Treshold__c){
                aedCn7__Client_Bank_Transfer__c mjh = new aedCn7__Client_Bank_Transfer__c();
                mjh.aedCn7__CL_Date__c = paymentDate;
                mjh.aedCn7__Journal_Description__c = journalDescription;
                mjh.aedCn7__Client_Sales_Invoices__c = siList[0].Id;
                List<aedCn7__Client_Bank_Transfer__c> headerKMUpdateList = new List<aedCn7__Client_Bank_Transfer__c>{mjh};
                mjh = (aedCn7__Client_Bank_Transfer__c)aed0n7.aedonAppExUtils.aedonInsert(headerKMUpdateList)[0];
                
                List<aedCn7__Client_Bank_Transfer_Transactions__c> mjList = new List<aedCn7__Client_Bank_Transfer_Transactions__c>();
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtDebit1 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtDebit1.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtDebit1.aedCn7__CL_Nominal_Code__c = chartAccountDebit1.Id;
                mjtDebit1.aedCn7__Debit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtDebit1.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtDebit1.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtDebit1.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtDebit1.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtDebit1.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtDebit1);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtCredit1 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtCredit1.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtCredit1.aedCn7__CL_Nominal_Code__c = chartAccountCredit1.Id;
                mjtCredit1.aedCn7__Credit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtCredit1.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtCredit1.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtCredit1.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtCredit1.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtCredit1.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtCredit1);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtDebit2 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtDebit2.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtDebit2.aedCn7__CL_Nominal_Code__c = chartAccountDebit2.Id;
                mjtDebit2.aedCn7__Debit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtDebit2.aedCn7__Analysis_1__c =siList[0].aedCn7__CL_Analysis_1__c;
                mjtDebit2.aedCn7__Analysis_2__c =  siList[0].aedCn7__CL_Analysis_2__c;
                mjtDebit2.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtDebit2.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtDebit2.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtDebit2);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtCredit2 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtCredit2.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtCredit2.aedCn7__CL_Nominal_Code__c = chartAccountCredit2.Id;
                mjtCredit2.aedCn7__Credit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtCredit2.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtCredit2.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtCredit2.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtCredit2.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtCredit2.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtCredit2);
                
                mjList = aed0n7.aedonAppExUtils.aedonInsert(mjList); 
                
                siList[0].Client_BT_Created__c = true;
                siList = aed0n7.aedonAppExUtils.aedonUpdate(siList); 
            }
            if(ktValue != 0.00 && siList[0].Pay_Sheet__r.Below_Minimum_Treshold__c){
                aedCn7__Client_Bank_Transfer__c mjh = new aedCn7__Client_Bank_Transfer__c();
                mjh.aedCn7__CL_Date__c = paymentDate;
                mjh.aedCn7__Journal_Description__c = journalDescription;
                mjh.aedCn7__Client_Sales_Invoices__c = siList[0].Id;
                List<aedCn7__Client_Bank_Transfer__c> headerKMUpdateList = new List<aedCn7__Client_Bank_Transfer__c>{mjh};
                mjh = (aedCn7__Client_Bank_Transfer__c)aed0n7.aedonAppExUtils.aedonInsert(headerKMUpdateList)[0];
                
                List<aedCn7__Client_Bank_Transfer_Transactions__c> mjList = new List<aedCn7__Client_Bank_Transfer_Transactions__c>();
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtDebit1 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtDebit1.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtDebit1.aedCn7__CL_Nominal_Code__c = chartAccountDebit1.Id;
                mjtDebit1.aedCn7__Debit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtDebit1.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtDebit1.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtDebit1.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtDebit1.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtDebit1.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtDebit1);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtCredit1 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtCredit1.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtCredit1.aedCn7__CL_Nominal_Code__c = chartAccountCredit1.Id;
                mjtCredit1.aedCn7__Credit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtCredit1.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtCredit1.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtCredit1.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtCredit1.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtCredit1.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtCredit1);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtDebit2 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtDebit2.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtDebit2.aedCn7__CL_Nominal_Code__c = chartAccountDebit2.Id;
                mjtDebit2.aedCn7__Debit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtDebit2.aedCn7__Analysis_1__c =siList[0].aedCn7__CL_Analysis_1__c;
                mjtDebit2.aedCn7__Analysis_2__c =  siList[0].aedCn7__CL_Analysis_2__c;
                mjtDebit2.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtDebit2.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtDebit2.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtDebit2);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtCredit2 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtCredit2.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtCredit2.aedCn7__CL_Nominal_Code__c = chartAccountCredit2.Id;
                mjtCredit2.aedCn7__Credit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtCredit2.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtCredit2.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtCredit2.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtCredit2.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtCredit2.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtCredit2);
                
                mjList = aed0n7.aedonAppExUtils.aedonInsert(mjList); 
                
                siList[0].Client_BT_Created__c = true;
                siList = aed0n7.aedonAppExUtils.aedonUpdate(siList);
            }
            
        }  
    return errorMessageReturn;       
    }
    
    global string createKTForDuplicates(List<aedCn7__Client_Sales_Invoice_Header__c> siList, Date selectedDate, String selectedPicklistValue, String selectedJournalDescription){
        paymentDate = selectedDate; 
        bankAccount = selectedPicklistValue;
        journalDescription = selectedJournalDescription;
        
        String userId;
        if(!Test.isRunningTest()) {
            userId = String.valueOf(UserInfo.getUserId()); 
        } else {
            User u = [select Id,Name,Email from User where Email='testuser@gmail.com' WITH SECURITY_ENFORCED];
            userId = u.Id;
        }
        
        aed0n7__User_Company__c userCompany=[Select Id,aed0n7__Current_Logged_In_Company__c,aed0n7__User__c from aed0n7__User_Company__c where aed0n7__User__c=:userId WITH SECURITY_ENFORCED limit 1];
        String compnayId = userCompany.aed0n7__Current_Logged_In_Company__c;
        
        //KP -> ID --> KI --> all details
        
        aed0n7__Chart_Of_Accounts__c chartAccountDebit1 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='8100' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        aed0n7__Chart_Of_Accounts__c chartAccountCredit1 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Debit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='8110' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        aed0n7__Chart_Of_Accounts__c chartAccountDebit2 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='7601' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        aed0n7__Chart_Of_Accounts__c chartAccountCredit2 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Debit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where Id=: bankAccount AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        
    	if(siList.size() > 0){ 
            
            Decimal ktValue = 0.00;
            
            if((siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c != null && siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c != '') 
            	&& siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Registered__c == 'VAT Registered' 
                && siList[0].Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c){
              		ktValue = siList[0].Pay_Sheet__r.Total_Income_VAT__c != 0.00 ? siList[0].Pay_Sheet__r.Total_Income_VAT__c : 0.00;
            }
            if((siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c == null || siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c == '') 
             	&& siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Registered__c == 'VAT Registered' 
                && siList[0].Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c){
                    ktValue = 0.00;
            }
            if((siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c == null || siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c == '') 
                && siList[0].aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Registered__c == 'Not Registered' 
                && siList[0].Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c){
                	ktValue = 0.00;
            }
            if(!siList[0].Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c){
            		ktValue = 0.00;
            }
            
            if(ktValue != 0.00 && !siList[0].Pay_Sheet__r.Below_Minimum_Treshold__c){
                aedCn7__Client_Bank_Transfer__c mjh = new aedCn7__Client_Bank_Transfer__c();
                mjh.aedCn7__CL_Date__c = paymentDate;
                mjh.aedCn7__Journal_Description__c = journalDescription;
                mjh.aedCn7__Client_Sales_Invoices__c = siList[0].Id;
                List<aedCn7__Client_Bank_Transfer__c> headerKMUpdateList = new List<aedCn7__Client_Bank_Transfer__c>{mjh};
                mjh = (aedCn7__Client_Bank_Transfer__c)aed0n7.aedonAppExUtils.aedonInsert(headerKMUpdateList)[0];
                
                List<aedCn7__Client_Bank_Transfer_Transactions__c> mjList = new List<aedCn7__Client_Bank_Transfer_Transactions__c>();
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtDebit1 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtDebit1.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtDebit1.aedCn7__CL_Nominal_Code__c = chartAccountDebit1.Id;
                mjtDebit1.aedCn7__Debit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtDebit1.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtDebit1.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtDebit1.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtDebit1.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtDebit1.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtDebit1);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtCredit1 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtCredit1.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtCredit1.aedCn7__CL_Nominal_Code__c = chartAccountCredit1.Id;
                mjtCredit1.aedCn7__Credit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtCredit1.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtCredit1.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtCredit1.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtCredit1.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtCredit1.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtCredit1);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtDebit2 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtDebit2.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtDebit2.aedCn7__CL_Nominal_Code__c = chartAccountDebit2.Id;
                mjtDebit2.aedCn7__Debit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtDebit2.aedCn7__Analysis_1__c =siList[0].aedCn7__CL_Analysis_1__c;
                mjtDebit2.aedCn7__Analysis_2__c =  siList[0].aedCn7__CL_Analysis_2__c;
                mjtDebit2.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtDebit2.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtDebit2.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtDebit2);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtCredit2 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtCredit2.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtCredit2.aedCn7__CL_Nominal_Code__c = chartAccountCredit2.Id;
                mjtCredit2.aedCn7__Credit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtCredit2.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtCredit2.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtCredit2.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtCredit2.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtCredit2.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtCredit2);
                
                mjList = aed0n7.aedonAppExUtils.aedonInsert(mjList); 
                
                siList[0].Client_BT_Created__c = true;
                siList = aed0n7.aedonAppExUtils.aedonUpdate(siList); 
            }
            if(ktValue != 0.00 && siList[0].Pay_Sheet__r.Below_Minimum_Treshold__c){
                aedCn7__Client_Bank_Transfer__c mjh = new aedCn7__Client_Bank_Transfer__c();
                mjh.aedCn7__CL_Date__c = paymentDate;
                mjh.aedCn7__Journal_Description__c = journalDescription;
                mjh.aedCn7__Client_Sales_Invoices__c = siList[0].Id;
                List<aedCn7__Client_Bank_Transfer__c> headerKMUpdateList = new List<aedCn7__Client_Bank_Transfer__c>{mjh};
                mjh = (aedCn7__Client_Bank_Transfer__c)aed0n7.aedonAppExUtils.aedonInsert(headerKMUpdateList)[0];
                
                List<aedCn7__Client_Bank_Transfer_Transactions__c> mjList = new List<aedCn7__Client_Bank_Transfer_Transactions__c>();
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtDebit1 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtDebit1.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtDebit1.aedCn7__CL_Nominal_Code__c = chartAccountDebit1.Id;
                mjtDebit1.aedCn7__Debit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtDebit1.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtDebit1.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtDebit1.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtDebit1.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtDebit1.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtDebit1);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtCredit1 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtCredit1.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtCredit1.aedCn7__CL_Nominal_Code__c = chartAccountCredit1.Id;
                mjtCredit1.aedCn7__Credit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtCredit1.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtCredit1.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtCredit1.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtCredit1.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtCredit1.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtCredit1);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtDebit2 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtDebit2.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtDebit2.aedCn7__CL_Nominal_Code__c = chartAccountDebit2.Id;
                mjtDebit2.aedCn7__Debit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtDebit2.aedCn7__Analysis_1__c =siList[0].aedCn7__CL_Analysis_1__c;
                mjtDebit2.aedCn7__Analysis_2__c =  siList[0].aedCn7__CL_Analysis_2__c;
                mjtDebit2.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtDebit2.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtDebit2.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtDebit2);
                
                aedCn7__Client_Bank_Transfer_Transactions__c mjtCredit2 = new aedCn7__Client_Bank_Transfer_Transactions__c();
                mjtCredit2.aedCn7__Client_Bank_Transfer__c = mjh.Id;
                mjtCredit2.aedCn7__CL_Nominal_Code__c = chartAccountCredit2.Id;
                mjtCredit2.aedCn7__Credit__c = siList[0].aedCn7__CL_Total_Tax_Payable__c;// - siList[0].Pay_Sheet__r.Generate_Product_Gross_Amount__c;
                mjtCredit2.aedCn7__Analysis_1__c = siList[0].aedCn7__CL_Analysis_1__c;
                mjtCredit2.aedCn7__Analysis_2__c = siList[0].aedCn7__CL_Analysis_2__c;
                mjtCredit2.aedCn7__Account__c = siList[0].aedCn7__CL_Account__c;
                mjtCredit2.aedCn7__CL_Account__c = siList[0].aedCn7__Client_Account_Lookup__c;
                mjtCredit2.aedCn7__End_User__c = siList[0].aedCn7__End_User__c;
                mjList.add(mjtCredit2);
                
                mjList = aed0n7.aedonAppExUtils.aedonInsert(mjList); 
                
                siList[0].Client_BT_Created__c = true;
                siList = aed0n7.aedonAppExUtils.aedonUpdate(siList);
            }
            
        }  
    return errorMessageReturn;       
    }
}