global with sharing class clientRemittancePosting {
	
    global static Boolean isErrorReturn{get;set;}
    global static String errorMessageReturn{get;set;}
    global Date paymentDate { get; set; }
    global String bankAccount { get; set; }
    global String journalDescription { get; set; }
    global static Integer daysBetween = 0;
    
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
        
        //KP -> ID --> KI --> all details
        
        aed0n7__Chart_Of_Accounts__c chartAccountDebit1 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='8100' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        aed0n7__Chart_Of_Accounts__c chartAccountCredit1 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Debit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='7600' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        aed0n7__Chart_Of_Accounts__c chartAccountDebit2 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='9880' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        aed0n7__Chart_Of_Accounts__c chartAccountCredit2 = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Debit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='9800' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];
        
    	if(paysheetList.size() > 0){ 
            
            //Account acc = [Select id,Name,aedCn7__VAT_Effective_Date__c,aedCn7__Flat_Rate_VAT_First_Year_Discount__c,aedCn7__VAT_Flat_Rate__c from Account where Id=:paysheetList[0].Client_Account__c WITH SECURITY_ENFORCED];

            //aed0n7__Chart_Of_Accounts__c nominalCode = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='9840' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];

            /*List<aed0n7__Ledger_Entry__c> leList = [select Id, Name,aedCn7__Client_Account__r.aedCn7__VAT_Registered__c, aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c,aed0n7__Invoice_Reference_ID__c,aedCn7__Client_Sales_Invoice__r.aedCn7__CL_Analysis_1__c,aedCn7__Client_Sales_Invoice__r.aedCn7__CL_Analysis_2__c, aed0n7__Date__c, aed0n7__Credit__c from aed0n7__Ledger_Entry__c where aedCn7__Client_Account__c =: acc.Id and 
                                                    aed0n7__Type__c =: 'KI' and aed0n7__Nominal_Code_ID__c =: nominalCode.Id and
                                                    aed0n7__Date__c >=: paysheetList[0].From_Date__c and aed0n7__Date__c <=: paysheetList[0].To_Date__c WITH SECURITY_ENFORCED];
            
            for(aed0n7__Ledger_Entry__c le : leList){
                system.debug('CVN: '+le.aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c);
                if((le.aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c != null && le.aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c != '') 
                   && le.aedCn7__Client_Account__r.aedCn7__VAT_Registered__c == 'VAT Registered' 
                   && paysheetList[0].Generate_Product__r.Is_Accountancy__c){
                    daysBetween = acc.aedCn7__VAT_Effective_Date__c.daysBetween(le.aed0n7__Date__c);
                    system.debug('daysBetween: '+daysBetween);
                    if(daysBetween <= 365 && daysBetween > 0){
                        Decimal flatRateFirstYearDiscount = acc.aedCn7__Flat_Rate_VAT_First_Year_Discount__c != null ? acc.aedCn7__Flat_Rate_VAT_First_Year_Discount__c : 0.00;
                        Decimal netVATFlatRate =acc.aedCn7__VAT_Flat_Rate__c - flatRateFirstYearDiscount;
                        
                        Decimal vatLiability = le.aed0n7__Credit__c * 6  * (netVATFlatRate / 100);
                        system.debug('vatLiability: '+vatLiability);
                        Decimal frsIncome =le.aed0n7__Credit__c - vatLiability;   
                        system.debug('frsIncome: '+frsIncome);
    
                        paysheetList[0].Net_Remittance_Amount_2__c = paysheetList[0].Total_Income__c  -  paysheetList[0].Total_Deductions__c  -  paysheetList[0].Generate_Product_Gross_Amount__c + frsIncome;
                    }else {
                        Decimal vatLiability  = le.aed0n7__Credit__c * 6  * ((acc.aedCn7__VAT_Flat_Rate__c) /100);
                        Decimal frsIncome  = le.aed0n7__Credit__c - vatLiability;      
                    	
                        paysheetList[0].Net_Remittance_Amount_2__c = paysheetList[0].Total_Income__c  -  paysheetList[0].Total_Deductions__c  -  paysheetList[0].Generate_Product_Gross_Amount__c + frsIncome;
                    }
                }
                if((le.aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c == null || le.aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c == '') 
                       && le.aedCn7__Client_Account__r.aedCn7__VAT_Registered__c == 'VAT Registered' 
                       && paysheetList[0].Generate_Product__r.Is_Accountancy__c){
                       
                       Decimal vatLiability  = le.aed0n7__Credit__c * 6  * ((acc.aedCn7__VAT_Flat_Rate__c) /100);
                       Decimal frsIncome  = le.aed0n7__Credit__c - vatLiability;      
                    	
                       paysheetList[0].Net_Remittance_Amount_2__c = paysheetList[0].Total_Income__c  -  paysheetList[0].Total_Deductions__c  -  paysheetList[0].Generate_Product_Gross_Amount__c + frsIncome;
                }
                if((le.aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c == null || le.aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c == '') 
                       && le.aedCn7__Client_Account__r.aedCn7__VAT_Registered__c == 'Not Registered' 
                       && paysheetList[0].Generate_Product__r.Is_Accountancy__c){
                           
                       Decimal vatLiability  = le.aed0n7__Credit__c * 6  * ((acc.aedCn7__VAT_Flat_Rate__c) /100);
                       Decimal frsIncome  = le.aed0n7__Credit__c - vatLiability;      
                    	
                       paysheetList[0].Net_Remittance_Amount_2__c = paysheetList[0].Total_Income__c  -  paysheetList[0].Total_Deductions__c  -  paysheetList[0].Generate_Product_Gross_Amount__c + frsIncome;
                }
                if(!paysheetList[0].Generate_Product__r.Is_Accountancy__c){
                       paysheetList[0].Net_Remittance_Amount_2__c = paysheetList[0].Total_Income__c  -  paysheetList[0].Total_Deductions__c  -  paysheetList[0].Generate_Product_Gross_Amount__c;
                }
                
            }*/
            Account acc = [Select id,Name,aedCn7__Client_VAT_Number__c,aedCn7__VAT_Registered__c,aed0n7__Tax_Treatment__c,aedCn7__VAT_Effective_Date__c,aedCn7__Flat_Rate_VAT_First_Year_Discount__c,aedCn7__VAT_Flat_Rate__c from Account where Id=:paysheetList[0].Client_Account__c WITH SECURITY_ENFORCED];
			
            Boolean isAccountancy = false;
            Boolean isNotAccountancy = false;
            Boolean isNotAccountancyVATReg = false;
            if((acc.aedCn7__Client_VAT_Number__c != null && acc.aedCn7__Client_VAT_Number__c != '') 
               && acc.aedCn7__VAT_Registered__c == 'VAT Registered' 
               && paysheetList[0].Generate_Product__r.Is_Accountancy__c){
					isAccountancy = true;
            }
            else if((acc.aedCn7__Client_VAT_Number__c == null || acc.aedCn7__Client_VAT_Number__c == '') 
               && acc.aedCn7__VAT_Registered__c == 'VAT Registered' 
               && paysheetList[0].Generate_Product__r.Is_Accountancy__c){
					isAccountancy = true;
            }
            else if((acc.aedCn7__Client_VAT_Number__c == null || acc.aedCn7__Client_VAT_Number__c == '') 
               && acc.aedCn7__VAT_Registered__c == 'Not Registered' 
               && paysheetList[0].Generate_Product__r.Is_Accountancy__c){
					isAccountancy = true;
            }
			else if(acc.aedCn7__VAT_Registered__c == 'Not Registered' 
               && !paysheetList[0].Generate_Product__r.Is_Accountancy__c){
               	    isNotAccountancy = true;            	   
            }
            else if(acc.aedCn7__VAT_Registered__c == 'VAT Registered' 
               && !paysheetList[0].Generate_Product__r.Is_Accountancy__c){
                    isNotAccountancyVATReg = true;     	   
            }else{
                isNotAccountancyVATReg = true;
            }            
            
            if(isAccountancy){
                aedCn7__Client_Manual_Journal_Header__c mjh = new aedCn7__Client_Manual_Journal_Header__c();
                mjh.aedCn7__CL_Date__c = paymentDate;
                mjh.aedCn7__Journal_Description__c = journalDescription;
                mjh.Pay_Sheet__c = paysheetList[0].Id;
                List<aedCn7__Client_Manual_Journal_Header__c> headerKMUpdateList = new List<aedCn7__Client_Manual_Journal_Header__c>{mjh};
                mjh = (aedCn7__Client_Manual_Journal_Header__c)aed0n7.aedonAppExUtils.aedonInsert(headerKMUpdateList)[0];
                
                
                List<aedCn7__Client_Manual_Journal_Transactions__c> mjList = new List<aedCn7__Client_Manual_Journal_Transactions__c>();
                
                aedCn7__Client_Manual_Journal_Transactions__c mjtDebit1 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtDebit1.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtDebit1.aedCn7__CL_Nominal_Code__c = chartAccountDebit1.Id;
                mjtDebit1.aedCn7__Debit__c = paysheetList[0].Net_Remittance_Amount_2__c;
                mjtDebit1.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtDebit1.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtDebit1.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtDebit1.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtDebit1.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtDebit1);
                
               
                aedCn7__Client_Manual_Journal_Transactions__c mjtCredit1 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtCredit1.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtCredit1.aedCn7__CL_Nominal_Code__c = chartAccountCredit1.Id;
                mjtCredit1.aedCn7__Credit__c = paysheetList[0].Net_Remittance_Amount_2__c; 
                mjtCredit1.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtCredit1.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtCredit1.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtCredit1.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtCredit1.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtCredit1);
                
                aedCn7__Client_Manual_Journal_Transactions__c mjtDebit2 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtDebit2.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtDebit2.aedCn7__CL_Nominal_Code__c = chartAccountDebit2.Id;
                mjtDebit2.aedCn7__Debit__c = paysheetList[0].Net_Remittance_Amount_2__c;
                mjtDebit2.aedCn7__Analysis_1__c =paysheetList[0].Depot_Code__c;
                mjtDebit2.aedCn7__Analysis_2__c =  paysheetList[0].Time_Period__c;
                mjtDebit2.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtDebit2.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtDebit2.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtDebit2);
                
               
                aedCn7__Client_Manual_Journal_Transactions__c mjtCredit2 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtCredit2.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtCredit2.aedCn7__CL_Nominal_Code__c = chartAccountCredit2.Id;
                mjtCredit2.aedCn7__Credit__c = paysheetList[0].Net_Remittance_Amount_2__c;
                mjtCredit2.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtCredit2.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtCredit2.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtCredit2.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtCredit2.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtCredit2);
                
                mjList = aed0n7.aedonAppExUtils.aedonInsert(mjList);
                
                paysheetList[0].Status__c = 'Remittance created';
                paysheetList[0].Remittance_created__c = true;
                List<Pay_Sheet__c> paysheetList1 = new List<Pay_Sheet__c>{paysheetList[0]};
                paysheetList[0] =  (Pay_Sheet__c)aed0n7.aedonAppExUtils.aedonUpdate(paysheetList1)[0];
            }
            
            if(isNotAccountancy){
                aedCn7__Client_Manual_Journal_Header__c mjh = new aedCn7__Client_Manual_Journal_Header__c();
                mjh.aedCn7__CL_Date__c = paymentDate;
                mjh.aedCn7__Journal_Description__c = journalDescription;
                mjh.Pay_Sheet__c = paysheetList[0].Id;
                List<aedCn7__Client_Manual_Journal_Header__c> headerKMUpdateList = new List<aedCn7__Client_Manual_Journal_Header__c>{mjh};
                mjh = (aedCn7__Client_Manual_Journal_Header__c)aed0n7.aedonAppExUtils.aedonInsert(headerKMUpdateList)[0];
                
                
                List<aedCn7__Client_Manual_Journal_Transactions__c> mjList = new List<aedCn7__Client_Manual_Journal_Transactions__c>();
                
                aedCn7__Client_Manual_Journal_Transactions__c mjtDebit1 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtDebit1.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtDebit1.aedCn7__CL_Nominal_Code__c = chartAccountDebit1.Id;
                mjtDebit1.aedCn7__Debit__c = paysheetList[0].Net_Remittance_Amount_2__c + paysheetList[0].Total_Income_VAT__c;// - paysheetList[0].Generate_Product_Gross_Amount__c;
                mjtDebit1.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtDebit1.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtDebit1.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtDebit1.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtDebit1.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtDebit1);
                
               
                aedCn7__Client_Manual_Journal_Transactions__c mjtCredit1 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtCredit1.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtCredit1.aedCn7__CL_Nominal_Code__c = chartAccountCredit1.Id;
                mjtCredit1.aedCn7__Credit__c = paysheetList[0].Net_Remittance_Amount_2__c  + paysheetList[0].Total_Income_VAT__c;// - paysheetList[0].Generate_Product_Gross_Amount__c; 
                mjtCredit1.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtCredit1.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtCredit1.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtCredit1.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtCredit1.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtCredit1);
                
                aedCn7__Client_Manual_Journal_Transactions__c mjtDebit2 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtDebit2.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtDebit2.aedCn7__CL_Nominal_Code__c = chartAccountDebit2.Id;
                mjtDebit2.aedCn7__Debit__c = paysheetList[0].Net_Remittance_Amount_2__c  + paysheetList[0].Total_Income_VAT__c;// - paysheetList[0].Generate_Product_Gross_Amount__c;
                mjtDebit2.aedCn7__Analysis_1__c =paysheetList[0].Depot_Code__c;
                mjtDebit2.aedCn7__Analysis_2__c =  paysheetList[0].Time_Period__c;
                mjtDebit2.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtDebit2.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtDebit2.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtDebit2);
                
               
                aedCn7__Client_Manual_Journal_Transactions__c mjtCredit2 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtCredit2.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtCredit2.aedCn7__CL_Nominal_Code__c = chartAccountCredit2.Id;
                mjtCredit2.aedCn7__Credit__c = paysheetList[0].Net_Remittance_Amount_2__c + paysheetList[0].Total_Income_VAT__c;// - paysheetList[0].Generate_Product_Gross_Amount__c;
                mjtCredit2.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtCredit2.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtCredit2.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtCredit2.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtCredit2.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtCredit2);
                
                mjList = aed0n7.aedonAppExUtils.aedonInsert(mjList);
                
                paysheetList[0].Status__c = 'Remittance created';
                paysheetList[0].Remittance_created__c = true;
                List<Pay_Sheet__c> paysheetList1 = new List<Pay_Sheet__c>{paysheetList[0]};
                paysheetList[0] =  (Pay_Sheet__c)aed0n7.aedonAppExUtils.aedonUpdate(paysheetList1)[0];
            }
            
            if(isNotAccountancyVATReg){
                aedCn7__Client_Manual_Journal_Header__c mjh = new aedCn7__Client_Manual_Journal_Header__c();
                mjh.aedCn7__CL_Date__c = paymentDate;
                mjh.aedCn7__Journal_Description__c = journalDescription;
                mjh.Pay_Sheet__c = paysheetList[0].Id;
                List<aedCn7__Client_Manual_Journal_Header__c> headerKMUpdateList = new List<aedCn7__Client_Manual_Journal_Header__c>{mjh};
                mjh = (aedCn7__Client_Manual_Journal_Header__c)aed0n7.aedonAppExUtils.aedonInsert(headerKMUpdateList)[0];
                
                
                List<aedCn7__Client_Manual_Journal_Transactions__c> mjList = new List<aedCn7__Client_Manual_Journal_Transactions__c>();
                
                aedCn7__Client_Manual_Journal_Transactions__c mjtDebit1 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtDebit1.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtDebit1.aedCn7__CL_Nominal_Code__c = chartAccountDebit1.Id;
                mjtDebit1.aedCn7__Debit__c = paysheetList[0].Net_Remittance_Amount_2__c;// - paysheetList[0].Generate_Product_Gross_Amount__c;
                mjtDebit1.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtDebit1.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtDebit1.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtDebit1.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtDebit1.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtDebit1);
                
               
                aedCn7__Client_Manual_Journal_Transactions__c mjtCredit1 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtCredit1.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtCredit1.aedCn7__CL_Nominal_Code__c = chartAccountCredit1.Id;
                mjtCredit1.aedCn7__Credit__c = paysheetList[0].Net_Remittance_Amount_2__c; // - paysheetList[0].Generate_Product_Gross_Amount__c; 
                mjtCredit1.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtCredit1.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtCredit1.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtCredit1.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtCredit1.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtCredit1);
                
                aedCn7__Client_Manual_Journal_Transactions__c mjtDebit2 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtDebit2.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtDebit2.aedCn7__CL_Nominal_Code__c = chartAccountDebit2.Id;
                mjtDebit2.aedCn7__Debit__c = paysheetList[0].Net_Remittance_Amount_2__c ;// - paysheetList[0].Generate_Product_Gross_Amount__c;
                mjtDebit2.aedCn7__Analysis_1__c =paysheetList[0].Depot_Code__c;
                mjtDebit2.aedCn7__Analysis_2__c =  paysheetList[0].Time_Period__c;
                mjtDebit2.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtDebit2.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtDebit2.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtDebit2);
                
               
                aedCn7__Client_Manual_Journal_Transactions__c mjtCredit2 = new aedCn7__Client_Manual_Journal_Transactions__c();
                mjtCredit2.aedCn7__Client_Manual_Journal_Header__c = mjh.Id;
                mjtCredit2.aedCn7__CL_Nominal_Code__c = chartAccountCredit2.Id;
                mjtCredit2.aedCn7__Credit__c = paysheetList[0].Net_Remittance_Amount_2__c ;// - paysheetList[0].Generate_Product_Gross_Amount__c;
                mjtCredit2.aedCn7__Analysis_1__c = paysheetList[0].Depot_Code__c;
                mjtCredit2.aedCn7__Analysis_2__c = paysheetList[0].Time_Period__c;
                mjtCredit2.aedCn7__Account__c = paysheetList[0].Main_Contractor__c;
                mjtCredit2.aedCn7__CL_Account__c = paysheetList[0].Client_Account__c;
                mjtCredit2.aedCn7__End_User__c = paysheetList[0].End_User__c;
                mjList.add(mjtCredit2);
                
                mjList = aed0n7.aedonAppExUtils.aedonInsert(mjList);
                
                paysheetList[0].Status__c = 'Remittance created';
                paysheetList[0].Remittance_created__c = true;
                List<Pay_Sheet__c> paysheetList1 = new List<Pay_Sheet__c>{paysheetList[0]};
                paysheetList[0] =  (Pay_Sheet__c)aed0n7.aedonAppExUtils.aedonUpdate(paysheetList1)[0];
            }
        }  
    	return errorMessageReturn;       
    }
}