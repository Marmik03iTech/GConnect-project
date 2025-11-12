global with sharing class clientCreateVATOnlyInvFromAccPosting {
   
    global static Boolean isErrorReturn{get;set;}
    global static String errorMessageReturn{get;set;}
    global Date fromDate { get; set; }
    global Date toDate { get; set; }
    global Date invoiceDate { get; set; }
    global String customerReference { get; set; }
    
	global  void createVI(List<Account> accList,  Date selectedFromDate,  Date selectedToDate, Date selectedInvoiceDate, String selectedCustomerReference){
        fromDate = selectedFromDate;
        toDate = selectedToDate;
        invoiceDate = selectedInvoiceDate;
        customerReference = selectedCustomerReference;
        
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

            Account acc = [Select id,Name,ParentId,Main_Contractor__c  from Account where Id=:accList[0].Id WITH SECURITY_ENFORCED];
            System.debug('acc'+JSON.serialize(acc));
            System.debug('fromDate'+fromDate);
            System.debug('toDate'+toDate);
            aed0n7__Chart_Of_Accounts__c nominalCode = [Select Id,Name,aed0n7__Nominal_Account__c,aed0n7__Ledger_Balance__c,aed0n7__Credit__c,aed0n7__Nominal_Code__c from aed0n7__Chart_Of_Accounts__c where aed0n7__Nominal_Account_UID__c='9840' AND aed0n7__Company__c =:userCompany.aed0n7__Current_Logged_In_Company__c WITH SECURITY_ENFORCED limit 1];

            List<aedCn7__Client_Sales_Invoice_Header__c> kiList = [select Id, Name, VAT_Only_Invoice_Created__c, aedCn7__CL_Total_Tax_Payable__c, aedCn7__CL_Total_Net_Amount__c,aedCn7__CL_Currency_Exchange_Rate__c, Pay_Sheet__r.Total_Income__c,
                                                                   aedCn7__CL_Analysis_1__c,aedCn7__CL_Analysis_2__c ,
                                                                   aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Registered__c, aedCn7__Client_Account_Lookup__r.aedcn7__Client_VAT_Number__c,aedCn7__CL_Account__c 
                                                                   from aedCn7__Client_Sales_Invoice_Header__c 
                                                                   where aedCn7__Client_Account_Lookup__c =: acc.Id 
                                                                   and aedCn7__CL_Invoice_Date__c >=: fromDate
                                                                   and aedCn7__CL_Invoice_Date__c <=: toDate
                                                                   and VAT_Only_Invoice_Created__c = false
                                                                   and aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Registered__c = 'VAT Registered'
                                                                   and aedCn7__Client_Account_Lookup__r.aedcn7__Client_VAT_Number__c != null
                                                                   and aedCn7__CL_Total_Tax_Payable__c = 0
                                                     WITH SECURITY_ENFORCED];
            
            
            List<aedCn7__VAT_Only_Client_Sales_Invoice__c> vihList = new List<aedCn7__VAT_Only_Client_Sales_Invoice__c>();
            List<aedCn7__VAT_Only_Client_SI_Transaction__c> vitList = new List<aedCn7__VAT_Only_Client_SI_Transaction__c>(); 
            if(kiList.size() > 0){
                aedCn7__VAT_Only_Client_Sales_Invoice__c vih = new aedCn7__VAT_Only_Client_Sales_Invoice__c();
                vih.aedCn7__CL_Invoice_Date__c = invoiceDate;
                vih.aedCn7__CL_Currency_Exchange_Rate__c = kiList[0].aedCn7__CL_Currency_Exchange_Rate__c;
                vih.aedCn7__CL_Due_On__c = invoiceDate;
                vih.aedCn7__CL_Analysis_1__c = kiList[0].aedCn7__CL_Analysis_1__c;
                vih.aedCn7__CL_Analysis_2__c = kiList[0].aedCn7__CL_Analysis_2__c;
                //vih.aedCn7__CL_Account__c = acc.ParentId ;
                vih.aedCn7__CL_Account__c = acc.Main_Contractor__c ;
                //vih.aedCn7__CL_Account__c = kiList[0].aedCn7__CL_Account__c;
                vih.aedCn7__Client_Account_Lookup__c = acc.Id;
                vih.aedCn7__CL_Customer_Reference__c = customerReference;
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
                    vit.aedCn7__CL_Unit_Price__c = ki.Pay_Sheet__r.Total_Income__c*0.2;
                    vit.aedCn7__CL_Sale_VAT__c =taxCodeID.Id;
                    vit.aedCn7__CL_Analysis_1__c = ki.aedCn7__CL_Analysis_1__c;
                    vit.aedCn7__CL_Analysis_2__c = ki.aedCn7__CL_Analysis_2__c;
                    vit.aedCn7__VAT_Only_Client_Sales_Invoice__c = vihList[0].Id;
                    vit.aedCn7__CL_Customer_Reference__c = ki.Name;
                    vitList.add(vit);
                    
                    ki.VAT_Only_Invoice_Created__c = true;
                }
            }
            vitList = aed0n7.aedonAppExUtils.aedonInsert(vitList);
            kiList = aed0n7.aedonAppExUtils.aedonUpdate(kiList);
        }
    }
}