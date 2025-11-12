global with sharing class clientCreateVATOnlyInvFromAccPosting {
   
    global static Boolean isErrorReturn{get;set;}
    global static String errorMessageReturn{get;set;}
   
	global static void createVI(List<Account> accList){
        if(accList.size() > 0){
         
            String errorMessage='';
            String userId;
            if(!Test.isRunningTest()) {
                userId = String.valueOf(UserInfo.getUserId()); 
            } else {
                User u = [select Id,Name,Email from User where Email='testuser@gmail.com' WITH SECURITY_ENFORCED];
                userId = u.Id;
            }
            
            aed0n7__User_Company__c userCompany=[Select Id,aed0n7__Current_Logged_In_Company__c,aed0n7__User__c from aed0n7__User_Company__c where aed0n7__User__c=:userId WITH SECURITY_ENFORCED limit 1];

            Account acc = [Select id,Name,ParentId from Account where Id=:accList[0].Id WITH SECURITY_ENFORCED];
            
            aed0n7__Chart_Of_Accounts__c nominalCode = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='9840' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];

            List<aedCn7__Client_Sales_Invoice_Header__c> kiList = [select Id, Name,aedCn7__CL_Total_Net_Amount__c,aedCn7__CL_Currency_Exchange_Rate__c,
                                                                   aedCn7__CL_Analysis_1__c,aedCn7__CL_Analysis_2__c from aedCn7__Client_Sales_Invoice_Header__c where aedCn7__Client_Account_Lookup__c =: acc.Id 
                                                     WITH SECURITY_ENFORCED];
            
            
            List<aedCn7__VAT_Only_Client_Sales_Invoice__c> vihList = new List<aedCn7__VAT_Only_Client_Sales_Invoice__c>();
            List<aedCn7__VAT_Only_Client_SI_Transaction__c> vitList = new List<aedCn7__VAT_Only_Client_SI_Transaction__c>(); 
            if(kiList.size() > 0){
                aedCn7__VAT_Only_Client_Sales_Invoice__c vih = new aedCn7__VAT_Only_Client_Sales_Invoice__c();
                vih.aedCn7__CL_Invoice_Date__c = date.today();
                vih.aedCn7__CL_Currency_Exchange_Rate__c = kiList[0].aedCn7__CL_Currency_Exchange_Rate__c;
                vih.aedCn7__CL_Due_On__c = date.today();
                vih.aedCn7__CL_Analysis_1__c = kiList[0].aedCn7__CL_Analysis_1__c;
                vih.aedCn7__CL_Analysis_2__c = kiList[0].aedCn7__CL_Analysis_2__c;
                vih.aedCn7__CL_Account__c = acc.Id;
                vih.aedCn7__Client_Account_Lookup__c = acc.ParentId;
                vihList.add(vih);
        	}
            vihList = aed0n7.aedonAppExUtils.aedonInsert(vihList);
            
            if(vihList.size() > 0){
                aed0n7__VAT__c taxCodeID = [Select Id, Name, aed0n7__Rate__c from aed0n7__VAT__c where Name = 'S1' and aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED];
                for(aedCn7__Client_Sales_Invoice_Header__c ki : kiList){
                    aedCn7__VAT_Only_Client_SI_Transaction__c vit = new aedCn7__VAT_Only_Client_SI_Transaction__c();
                    //vit.aedCn7__CL_Product__c = '';
                    vit.aedCn7__CL_Quantity__c = 1;
                    //vit.aedCn7__CL_Nominal_Code__c = '';
                    vit.aedCn7__CL_Unit_Price__c = ki.aedCn7__CL_Total_Net_Amount__c*0.2;
                    vit.aedCn7__CL_Sale_VAT__c =taxCodeID.Id;
                    vit.aedCn7__CL_Analysis_1__c = vihList[0].aedCn7__CL_Analysis_1__c;
                    vit.aedCn7__CL_Analysis_2__c = vihList[0].aedCn7__CL_Analysis_2__c;
                    vit.aedCn7__VAT_Only_Client_Sales_Invoice__c = vihList[0].Id;
                    vitList.add(vit);
                }
            }
            vitList = aed0n7.aedonAppExUtils.aedonInsert(vitList);
            
        }
    }
}