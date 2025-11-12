global with sharing class clientBulkCalcFRSIPosting {
   
    global static Integer daysBetween = 0;
	global static Date selectedFromDate;
    global static Date selectedToDate;
    
	global static void calcFRSI(List<Account> csihList, Date fromDate, Date toDate){
        if(csihList.size() > 0){
            selectedFromDate = fromDate;
            selectedToDate = toDate;
            String errorMessage='';
            String userId;
            if(!Test.isRunningTest()) {
                userId = String.valueOf(UserInfo.getUserId()); 
            } else {
                User u = [select Id,Name,Email from User where Email='testuser@gmail.com' WITH SECURITY_ENFORCED];
                userId = u.Id;
            }
            
            aed0n7__User_Company__c userCompany=[Select Id,aed0n7__Current_Logged_In_Company__c,aed0n7__User__c from aed0n7__User_Company__c where aed0n7__User__c=:userId WITH SECURITY_ENFORCED limit 1];

            Account acc = [Select id,Name,aedCn7__VAT_Effective_Date__c,aedCn7__Flat_Rate_VAT_First_Year_Discount__c,aedCn7__VAT_Flat_Rate__c from Account where Id=:csihList[0].Id WITH SECURITY_ENFORCED];
            
            List<FRSI_Crystallisation__c> frsiCrystallisationListDelete = [Select Id, Name,Account__c from FRSI_Crystallisation__c where Account__c =: acc.Id WITH SECURITY_ENFORCED];
            system.debug('frsiCrystallisationListDelete: '+frsiCrystallisationListDelete);
            if(frsiCrystallisationListDelete.size() > 0){
                if (Schema.sObjectType.FRSI_Crystallisation__c.isAccessible() && Schema.sObjectType.FRSI_Crystallisation__c.isDeletable()) {
                    delete frsiCrystallisationListDelete;
                }
            }
            
            aed0n7__Chart_Of_Accounts__c nominalCode = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='9840' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];

            List<aed0n7__Ledger_Entry__c> leList = [select Id, Name,aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c,aed0n7__Invoice_Reference_ID__c,aedCn7__Client_Sales_Invoice__r.aedCn7__CL_Analysis_1__c,aedCn7__Client_Sales_Invoice__r.aedCn7__CL_Analysis_2__c, aed0n7__Date__c, aed0n7__Credit__c from aed0n7__Ledger_Entry__c where aedCn7__Client_Account__c =: acc.Id and 
                                                    aed0n7__Type__c =: 'KI' and aed0n7__Nominal_Code_ID__c =: nominalCode.Id and
                                                    aed0n7__Date__c >=: selectedFromDate and aed0n7__Date__c <=: selectedToDate WITH SECURITY_ENFORCED];
            
            
            List<FRSI_Crystallisation__c> frsiCrystallisationList = new List<FRSI_Crystallisation__c>();
            
            for(aed0n7__Ledger_Entry__c le : leList){
                if(le.aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c != null && le.aedCn7__Client_Account__r.aedCn7__Client_VAT_Number__c != ''){
                    daysBetween = acc.aedCn7__VAT_Effective_Date__c.daysBetween(le.aed0n7__Date__c);
                    system.debug('daysBetween: '+daysBetween);
                    if(daysBetween <= 365 && daysBetween > 0){
                        Decimal flatRateFirstYearDiscount = acc.aedCn7__Flat_Rate_VAT_First_Year_Discount__c != null ? acc.aedCn7__Flat_Rate_VAT_First_Year_Discount__c : 0.00;
                        Decimal netVATFlatRate =acc.aedCn7__VAT_Flat_Rate__c - flatRateFirstYearDiscount;
                        
                        Decimal vatLiability = le.aed0n7__Credit__c * 6  * (netVATFlatRate / 100);
                        system.debug('vatLiability: '+vatLiability);
                        Decimal frsIncome =le.aed0n7__Credit__c - vatLiability;   
                        system.debug('frsIncome: '+frsIncome);
    
                        FRSI_Crystallisation__c frsiCrystallisation = new FRSI_Crystallisation__c();
                        frsiCrystallisation.Account__c = acc.Id;
                        frsiCrystallisation.FRS_Income__c = frsIncome;
                        frsiCrystallisation.CL_From_Date__c = selectedFromDate;
                        frsiCrystallisation.CL_To_Date__c = selectedToDate;
                        frsiCrystallisation.Client_Sales_Invoices__c = le.aedCn7__Client_Sales_Invoice__c;
                        frsiCrystallisation.Analysis_1__c = le.aedCn7__Client_Sales_Invoice__r.aedCn7__CL_Analysis_1__c;
                        frsiCrystallisation.Analysis_2__c = le.aedCn7__Client_Sales_Invoice__r.aedCn7__CL_Analysis_2__c;
                        frsiCrystallisationList.add(frsiCrystallisation);
                    }else{
                        Decimal vatLiability  = le.aed0n7__Credit__c * 6  * ((acc.aedCn7__VAT_Flat_Rate__c) /100);
                        Decimal frsIncome  = le.aed0n7__Credit__c - vatLiability;      
                    
                        FRSI_Crystallisation__c frsiCrystallisation = new FRSI_Crystallisation__c();
                        frsiCrystallisation.Account__c = acc.Id;
                        frsiCrystallisation.FRS_Income__c = frsIncome;
                        frsiCrystallisation.CL_From_Date__c = selectedFromDate;
                        frsiCrystallisation.CL_To_Date__c = selectedToDate;
                        frsiCrystallisationList.add(frsiCrystallisation);          
                    }
                }
            }
            frsiCrystallisationList = aed0n7.aedonAppExUtils.aedonInsert(frsiCrystallisationList);
        }
    }
}