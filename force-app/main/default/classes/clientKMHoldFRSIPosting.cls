global with sharing class clientKMHoldFRSIPosting {
	
    global static Boolean isErrorReturn{get;set;}
    global static String errorMessageReturn{get;set;}
    global Date paymentDate { get; set; }
    global String bankAccount { get; set; }
    global String journalDescription { get; set; }
    
    global string createKM(List<Pay_Sheet__c> paysheetList, Date selectedDate, String selectedPicklistValue, String selectedJournalDescription){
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
        
        Set<String> coaUniqueKeys = new Set<String>();
        coaUniqueKeys.add('9670'); //K-Flat Rate Scheme Income - Dr
		coaUniqueKeys.add('9800'); //K-Company Account 
        coaUniqueKeys.add('8130'); //Client Weekly Payments
        
        List<aed0n7__Chart_Of_Accounts__c> coaList = [Select Id, aed0n7__Nominal_Account_UID__c, aed0n7__Nominal_Account__c, aed0n7__Debit__c, aed0n7__Credit__c,aed0n7__Ledger_Balance__c, aed0n7__Balance__c,aed0n7__Nominal_Code__c
                                                  FROM aed0n7__Chart_Of_Accounts__c
                                                  WHERE aed0n7__Nominal_Account_UID__c IN : coaUniqueKeys AND aed0n7__Company__c = :userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED  ];
    
        Map<String,aed0n7__Chart_Of_Accounts__c> coaMap = new Map<String,aed0n7__Chart_Of_Accounts__c>();
        Map<String,Decimal> coaLedgerBalance = new Map<String,Decimal>();
        
        for(aed0n7__Chart_Of_Accounts__c coa : coaList){
                coaMap.put(coa.aed0n7__Nominal_Account_UID__c, coa);
                coaLedgerBalance.put(coa.aed0n7__Nominal_Account_UID__c, coa.aed0n7__Ledger_Balance__c);
        }
       
        aed0n7__Chart_Of_Accounts__c chartAccountDebit2 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='8100' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        
    	if(paysheetList.size() > 0){ 
            
            List<aedCn7__Client_Sales_Invoice_Header__c> clientSIList = [Select Id, Name, Pay_Sheet__c, aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c,aedCn7__CL_VAT_Liability__c
                                                                    from aedCn7__Client_Sales_Invoice_Header__c where Pay_Sheet__c=:paysheetList[0].Id 
                                                                    AND aedCn7__CL_Posting_Status__c ='Posted' WITH SECURITY_ENFORCED LIMIT 1];
    
            if(clientSIList.size() > 0){     
                aedCn7__Client_Manual_Journal_Header__c mjh = new aedCn7__Client_Manual_Journal_Header__c();
                mjh.aedCn7__CL_Date__c = paymentDate;
                mjh.aedCn7__Journal_Description__c = journalDescription;
                mjh.Pay_Sheet__c = paysheetList[0].Id;
                List<aedCn7__Client_Manual_Journal_Header__c> headerKMUpdateList = new List<aedCn7__Client_Manual_Journal_Header__c>{mjh};
                mjh = (aedCn7__Client_Manual_Journal_Header__c)aed0n7.aedonAppExUtils.aedonInsert(headerKMUpdateList)[0];
                
                
                List<aedCn7__Client_Manual_Journal_Transactions__c> mjList = new List<aedCn7__Client_Manual_Journal_Transactions__c>();
                
                aedCn7__Client_Manual_Journal_Transactions__c mjtDebit1 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtDebit1.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtDebit1.aedCn7__CL_Nominal_Code__c =  coaMap.get('9670').Id;
                mjtDebit1.aedCn7__Debit__c = clientSIList[0].aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c;
                mjtDebit1.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtDebit1.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtDebit1.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtDebit1.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjList.add(mjtDebit1);
                
               
                aedCn7__Client_Manual_Journal_Transactions__c mjtCredit1 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtCredit1.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtCredit1.aedCn7__CL_Nominal_Code__c = coaMap.get('9800').Id;
                mjtCredit1.aedCn7__Credit__c = clientSIList[0].aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c;
                mjtCredit1.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtCredit1.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtCredit1.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtCredit1.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjList.add(mjtCredit1);
                
                aedCn7__Client_Manual_Journal_Transactions__c mjtDebit2 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtDebit2.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtDebit2.aedCn7__CL_Nominal_Code__c = chartAccountDebit2.Id;
                mjtDebit2.aedCn7__Debit__c = clientSIList[0].aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c;
                mjtDebit2.aedCn7__Analysis_1__c =paysheetList[0].Depot_Code__c;
                mjtDebit2.aedCn7__Analysis_2__c =  paysheetList[0].Time_Period__c;
                mjtDebit2.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtDebit2.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjList.add(mjtDebit2);
                
               
                aedCn7__Client_Manual_Journal_Transactions__c mjtCredit2 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtCredit2.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtCredit2.aedCn7__CL_Nominal_Code__c = coaMap.get('8130').Id;
                mjtCredit2.aedCn7__Credit__c = clientSIList[0].aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c;
                mjtCredit2.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtCredit2.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtCredit2.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtCredit2.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjList.add(mjtCredit2);
                
                mjList = aed0n7.aedonAppExUtils.aedonInsert(mjList);
                
                paysheetList[0].Pay_Back_FRS_Income__c = clientSIList[0].aedCn7__CL_VAT_Flat_Rate_Scheme_Income__c;
                paysheetList[0].Pay_back_FRS_Income_Created__c = true;
                List<Pay_Sheet__c> paysheetList1 = new List<Pay_Sheet__c>{paysheetList[0]};
                paysheetList[0] =  (Pay_Sheet__c)aed0n7.aedonAppExUtils.aedonUpdate(paysheetList1)[0];
            }
            /*paysheetList[0].Status__c = 'Remittance created';
            paysheetList[0].Remittance_created__c = true;
            List<Pay_Sheet__c> paysheetList1 = new List<Pay_Sheet__c>{paysheetList[0]};
            paysheetList[0] =  (Pay_Sheet__c)aed0n7.aedonAppExUtils.aedonUpdate(paysheetList1)[0];*/
        }  
    return errorMessageReturn;       
    }
}