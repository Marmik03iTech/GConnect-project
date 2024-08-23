public class clientPaysheetGenerateTransactions {  
	public static Boolean isErrorReturn{get;set;}
    public static String errorMessageReturn{get;set;}
    
	public static string paysheetKI(List<Pay_Sheet__c> paysheetList){
        paysheetList = [SELECT Id FROM Pay_Sheet__c  where Id IN: paysheetList WITH SECURITY_ENFORCED];
        
        List<aedCn7__Client_Sales_Invoice_Transactions__c> csitList = new List<aedCn7__Client_Sales_Invoice_Transactions__c>();
        
        if(paysheetList.size() > 0){
            Pay_Sheet__c paysheetVal = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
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
                                        FROM Pay_Sheet__c  where Id =: paysheetList[0].Id WITH SECURITY_ENFORCED];
            
           
        	aedCn7__Client_Sales_Invoice_Header__c csihObj = new aedCn7__Client_Sales_Invoice_Header__c();
        	csihObj.aedCn7__CL_Invoice_Date__c = paysheetVal.Pay_Date__c;
            csihObj.aedCn7__CL_Due_On__c = paysheetVal.Pay_Date__c;
            csihObj.aedCn7__CL_Account__c = paysheetVal.Main_Contractor__c;
            csihObj.aedCn7__Client_Account_Lookup__c = paysheetVal.Client_Account__c;
            csihObj.aedCn7__CL_Analysis_1__c = paysheetVal.Depot_Code__c;
            csihObj.aedCn7__CL_Analysis_2__c = paysheetVal.Time_Period__c;
            csihObj.aedCn7__CL_Currency__c = paysheetVal.Main_Contractor__r.aed0n7__Preferred_Currency1__c;
            csihObj.aedCn7__CL_Company__c = paysheetVal.Client_Account__r.aed0n7__Company__c;
            csihObj.Pay_Sheet__c = paysheetVal.Id;
            
			List<aedCn7__Client_Sales_Invoice_Header__c> csihList = new List<aedCn7__Client_Sales_Invoice_Header__c>{csihObj};
            csihObj =  (aedCn7__Client_Sales_Invoice_Header__c)aed0n7.aedonAppExUtils.aedonInsert(csihList)[0];
            
        	aedCn7__Client_Sales_Invoice_Header__c csih = [Select Id, aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c,aedCn7__CL_Company__c from aedCn7__Client_Sales_Invoice_Header__c where Id =: csihObj.Id WITH SECURITY_ENFORCED];
                            
            List<Invoicing_Configuration__c> invoicingConfigList = [Select Name, Income_Deduction__c, Is_Income__c, Is_Deduction__c, Create_Purchase_Invoice__c from Invoicing_Configuration__c];
            system.debug(invoicingConfigList);
            
            for(Invoicing_Configuration__c invoicingConfigObj : invoicingConfigList){
                if(invoicingConfigObj.Income_Deduction__c == 'Income_1__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_1__c != null && paysheetVal.Income_1_Quantity__c > 0 && paysheetVal.Income_1_Price__c > 0 ){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj1 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj1.aedCn7__CL_Product__c = paysheetVal.Income_1__c;
                    csitObj1.aedCn7__CL_Quantity__c = paysheetVal.Income_1_Quantity__c;
                    csitObj1.aedCn7__CL_Unit_Price__c = paysheetVal.Income_1_Price__c;
                    csitObj1.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_1__r.aed0n7__Sales_Account1__c;
                    csitObj1.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_1__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj1.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj1);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_2__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_2__c != null && paysheetVal.Income_2_Quantity__c > 0  && paysheetVal.Income_2_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj2 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj2.aedCn7__CL_Product__c = paysheetVal.Income_2__c;
                    csitObj2.aedCn7__CL_Quantity__c = paysheetVal.Income_2_Quantity__c;
                    csitObj2.aedCn7__CL_Unit_Price__c = paysheetVal.Income_2_Price__c;
                    csitObj2.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_2__r.aed0n7__Sales_Account1__c;
                    csitObj2.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_2__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj2.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj2);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_3__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_3__c != null && paysheetVal.Income_3_Quantity__c > 0  && paysheetVal.Income_3_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj3 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj3.aedCn7__CL_Product__c = paysheetVal.Income_3__c;
                    csitObj3.aedCn7__CL_Quantity__c = paysheetVal.Income_3_Quantity__c;
                    csitObj3.aedCn7__CL_Unit_Price__c = paysheetVal.Income_3_Price__c;
                    csitObj3.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_3__r.aed0n7__Sales_Account1__c;
                    csitObj3.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_3__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj3.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj3);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_4__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_4__c != null && paysheetVal.Income_4_Quantity__c > 0  && paysheetVal.Income_4_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj4 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj4.aedCn7__CL_Product__c = paysheetVal.Income_4__c;
                    csitObj4.aedCn7__CL_Quantity__c = paysheetVal.Income_4_Quantity__c;
                    csitObj4.aedCn7__CL_Unit_Price__c = paysheetVal.Income_4_Price__c;
                    csitObj4.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_4__r.aed0n7__Sales_Account1__c;
                    csitObj4.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_4__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj4.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj4);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_5__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_5__c != null && paysheetVal.Income_5_Quantity__c > 0  && paysheetVal.Income_5_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj5 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj5.aedCn7__CL_Product__c = paysheetVal.Income_5__c;
                    csitObj5.aedCn7__CL_Quantity__c = paysheetVal.Income_5_Quantity__c;
                    csitObj5.aedCn7__CL_Unit_Price__c = paysheetVal.Income_5_Price__c;
                    csitObj5.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_5__r.aed0n7__Sales_Account1__c;
                    csitObj5.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_5__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj5.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj5);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_6__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_6__c != null && paysheetVal.Income_6_Quantity__c > 0  && paysheetVal.Income_6_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj6 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj6.aedCn7__CL_Product__c = paysheetVal.Income_6__c;
                    csitObj6.aedCn7__CL_Quantity__c = paysheetVal.Income_6_Quantity__c;
                    csitObj6.aedCn7__CL_Unit_Price__c = paysheetVal.Income_6_Price__c;
                    csitObj6.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_6__r.aed0n7__Sales_Account1__c;
                    csitObj6.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_6__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj6.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj6);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_7__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_7__c != null && paysheetVal.Income_7_Quantity__c > 0  && paysheetVal.Income_7_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj7 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj7.aedCn7__CL_Product__c = paysheetVal.Income_7__c;
                    csitObj7.aedCn7__CL_Quantity__c = paysheetVal.Income_7_Quantity__c;
                    csitObj7.aedCn7__CL_Unit_Price__c = paysheetVal.Income_7_Price__c;
                    csitObj7.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_7__r.aed0n7__Sales_Account1__c;
                    csitObj7.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_7__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj7.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj7);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_8__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_8__c != null && paysheetVal.Income_8_Quantity__c > 0  && paysheetVal.Income_8_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj8 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj8.aedCn7__CL_Product__c = paysheetVal.Income_8__c;
                    csitObj8.aedCn7__CL_Quantity__c = paysheetVal.Income_8_Quantity__c;
                    csitObj8.aedCn7__CL_Unit_Price__c = paysheetVal.Income_8_Price__c;
                    csitObj8.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_8__r.aed0n7__Sales_Account1__c;
                    csitObj8.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_8__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj8.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj8);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_9__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_9__c != null && paysheetVal.Income_9_Quantity__c > 0 && paysheetVal.Income_9_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj9 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj9.aedCn7__CL_Product__c = paysheetVal.Income_9__c;
                    csitObj9.aedCn7__CL_Quantity__c = paysheetVal.Income_9_Quantity__c;
                    csitObj9.aedCn7__CL_Unit_Price__c = paysheetVal.Income_9_Price__c;
                    csitObj9.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_9__r.aed0n7__Sales_Account1__c;
                    csitObj9.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_9__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj9.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj9);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_10__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_10__c != null && paysheetVal.Income_10_Quantity__c > 0  && paysheetVal.Income_10_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj10 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj10.aedCn7__CL_Product__c = paysheetVal.Income_10__c;
                    csitObj10.aedCn7__CL_Quantity__c = paysheetVal.Income_10_Quantity__c;
                    csitObj10.aedCn7__CL_Unit_Price__c = paysheetVal.Income_10_Price__c;
                    csitObj10.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_10__r.aed0n7__Sales_Account1__c;
                    csitObj10.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_10__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj10.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj10);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_11__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_11__c != null && paysheetVal.Income_11_Quantity__c > 0 && paysheetVal.Income_11_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj11 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj11.aedCn7__CL_Product__c = paysheetVal.Income_11__c;
                    csitObj11.aedCn7__CL_Quantity__c = paysheetVal.Income_11_Quantity__c;
                    csitObj11.aedCn7__CL_Unit_Price__c = paysheetVal.Income_11_Price__c;
                    csitObj11.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_11__r.aed0n7__Sales_Account1__c;
                    csitObj11.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_11__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj11.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj11);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Income_12__c' && invoicingConfigObj.Is_Income__c && paysheetVal.Income_12__c != null && paysheetVal.Income_12_Quantity__c > 0 && paysheetVal.Income_12_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj12 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj12.aedCn7__CL_Product__c = paysheetVal.Income_12__c;
                    csitObj12.aedCn7__CL_Quantity__c = paysheetVal.Income_12_Quantity__c;
                    csitObj12.aedCn7__CL_Unit_Price__c = paysheetVal.Income_12_Price__c;
                    csitObj12.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_12__r.aed0n7__Sales_Account1__c;
                    csitObj12.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Income_12__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj12.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj12);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_1__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_1__c != null && paysheetVal.Deduction_1_Quantity__c > 0 && paysheetVal.Deduction_1_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj13 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj13.aedCn7__CL_Product__c = paysheetVal.Deduction_1__c;
                    csitObj13.aedCn7__CL_Quantity__c = paysheetVal.Deduction_1_Quantity__c;
                    csitObj13.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_1_Price__c;
                    csitObj13.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_1__r.aed0n7__Purchase_Account1__c;
                    csitObj13.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_1__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj13.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj13);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_2__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_2__c != null && paysheetVal.Deduction_2_Quantity__c > 0 && paysheetVal.Deduction_2_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj14 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj14.aedCn7__CL_Product__c = paysheetVal.Deduction_2__c;
                    csitObj14.aedCn7__CL_Quantity__c = paysheetVal.Deduction_2_Quantity__c;
                    csitObj14.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_2_Price__c;
                    csitObj14.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_2__r.aed0n7__Purchase_Account1__c;
                    csitObj14.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_2__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj14.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj14);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_3__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_3__c != null && paysheetVal.Deduction_3_Quantity__c > 0 && paysheetVal.Deduction_3_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj15 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj15.aedCn7__CL_Product__c = paysheetVal.Deduction_3__c;
                    csitObj15.aedCn7__CL_Quantity__c = paysheetVal.Deduction_3_Quantity__c;
                    csitObj15.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_3_Price__c;
                    csitObj15.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_3__r.aed0n7__Purchase_Account1__c;
                    csitObj15.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_3__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj15.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj15);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_4__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_4__c != null && paysheetVal.Deduction_4_Quantity__c > 0 && paysheetVal.Deduction_4_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj16 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj16.aedCn7__CL_Product__c = paysheetVal.Deduction_4__c;
                    csitObj16.aedCn7__CL_Quantity__c = paysheetVal.Deduction_4_Quantity__c;
                    csitObj16.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_4_Price__c;
                    csitObj16.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_4__r.aed0n7__Purchase_Account1__c;
                    csitObj16.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_4__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj16.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj16);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_5__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_5__c != null && paysheetVal.Deduction_5_Quantity__c > 0 && paysheetVal.Deduction_5_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj17 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj17.aedCn7__CL_Product__c = paysheetVal.Deduction_5__c;
                    csitObj17.aedCn7__CL_Quantity__c = paysheetVal.Deduction_5_Quantity__c;
                    csitObj17.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_5_Price__c;
                    csitObj17.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_5__r.aed0n7__Purchase_Account1__c;
                    csitObj17.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_5__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj17.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj17);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_6__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_6__c != null && paysheetVal.Deduction_6_Quantity__c > 0 && paysheetVal.Deduction_6_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj18 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj18.aedCn7__CL_Product__c = paysheetVal.Deduction_6__c;
                    csitObj18.aedCn7__CL_Quantity__c = paysheetVal.Deduction_6_Quantity__c;
                    csitObj18.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_6_Price__c;
                    csitObj18.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_6__r.aed0n7__Purchase_Account1__c;
                    csitObj18.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_6__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj18.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj18);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_7__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_7__c != null && paysheetVal.Deduction_7_Quantity__c > 0 && paysheetVal.Deduction_7_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj19 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj19.aedCn7__CL_Product__c = paysheetVal.Deduction_7__c;
                    csitObj19.aedCn7__CL_Quantity__c = paysheetVal.Deduction_7_Quantity__c;
                    csitObj19.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_7_Price__c;
                    csitObj19.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_7__r.aed0n7__Purchase_Account1__c;
                    csitObj19.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_7__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj19.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj19);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_8__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_8__c != null && paysheetVal.Deduction_8_Quantity__c > 0 && paysheetVal.Deduction_8_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj20 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj20.aedCn7__CL_Product__c = paysheetVal.Deduction_8__c;
                    csitObj20.aedCn7__CL_Quantity__c = paysheetVal.Deduction_8_Quantity__c;
                    csitObj20.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_8_Price__c;
                    csitObj20.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_8__r.aed0n7__Purchase_Account1__c;
                    csitObj20.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_8__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj20.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj20);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_9__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_9__c != null && paysheetVal.Deduction_9_Quantity__c > 0 && paysheetVal.Deduction_9_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj21 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj21.aedCn7__CL_Product__c = paysheetVal.Deduction_9__c;
                    csitObj21.aedCn7__CL_Quantity__c = paysheetVal.Deduction_9_Quantity__c;
                    csitObj21.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_9_Price__c;
                    csitObj21.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_9__r.aed0n7__Purchase_Account1__c;
                    csitObj21.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_9__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj21.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj21);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_10__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_10__c != null && paysheetVal.Deduction_10_Quantity__c > 0 && paysheetVal.Deduction_10_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj22 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj22.aedCn7__CL_Product__c = paysheetVal.Deduction_10__c;
                    csitObj22.aedCn7__CL_Quantity__c = paysheetVal.Deduction_10_Quantity__c;
                    csitObj22.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_10_Price__c;
                    csitObj22.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_10__r.aed0n7__Purchase_Account1__c;
                    csitObj22.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_10__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj22.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj22);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_11__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_11__c != null && paysheetVal.Deduction_11_Quantity__c > 0 && paysheetVal.Deduction_11_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj23 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj23.aedCn7__CL_Product__c = paysheetVal.Deduction_11__c;
                    csitObj23.aedCn7__CL_Quantity__c = paysheetVal.Deduction_11_Quantity__c;
                    csitObj23.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_11_Price__c;
                    csitObj23.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_11__r.aed0n7__Purchase_Account1__c;
                    csitObj23.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_11__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj23.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj23);
                }
                if(invoicingConfigObj.Income_Deduction__c == 'Deduction_12__c' && invoicingConfigObj.Is_Deduction__c && paysheetVal.Deduction_12__c != null && paysheetVal.Deduction_12_Quantity__c > 0 && paysheetVal.Deduction_12_Price__c > 0){
                    aedCn7__Client_Sales_Invoice_Transactions__c csitObj24 = new aedCn7__Client_Sales_Invoice_Transactions__c(); 
                    csitObj24.aedCn7__CL_Product__c = paysheetVal.Deduction_12__c;
                    csitObj24.aedCn7__CL_Quantity__c = paysheetVal.Deduction_12_Quantity__c;
                    csitObj24.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_12_Price__c;
                    csitObj24.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_12__r.aed0n7__Purchase_Account1__c;
                    csitObj24.aedCn7__CL_Sale_VAT__c =  [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Deduction_12__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__Client_Account_Lookup__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj24.aedCn7__Client_Sales_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj24);
                }
                
        	}
            paysheetVal.Status__c = 'Client Sales Invoice created';
        	paysheetVal.Sales_Invoice_created__c = true;
            csitList = aed0n7.aedonAppExUtils.aedonInsert(csitList);
            List<Pay_Sheet__c> payList = new List<Pay_Sheet__c>{paysheetVal};
            paysheetVal =  (Pay_Sheet__c)aed0n7.aedonAppExUtils.aedonUpdate(payList)[0];
            
        }
        return errorMessageReturn;
    }
    
    public static string paysheetFI(List<Pay_Sheet__c> paysheetList){
    	paysheetList = [SELECT Id, Name FROM Pay_Sheet__c  where Id IN: paysheetList WITH SECURITY_ENFORCED];
        
        List<aedCn7__Client_Fee_Invoice_Transactions__c> csitList = new List<aedCn7__Client_Fee_Invoice_Transactions__c>();
      
        
		if(paysheetList.size() > 0){
            Pay_Sheet__c paysheetVal = [SELECT Id,Name,Below_Minimum_Treshold__c,Client_Account__c,Depot_Code__c,G_Number__c,Client_Account__r.aed0n7__Company__c,
                                        Generate_Product_Price__c, Generate_Product_Quantity__c, Generate_Product__c,Client_Account__r.aed0n7__Preferred_Currency1__c,
                                        Income_1_Price__c,Income_1_Quantity__c,Income_1__c,Generate_Product__r.aed0n7__Sales_Account1__c,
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
                                        FROM Pay_Sheet__c  where Id =: paysheetList[0].Id WITH SECURITY_ENFORCED];
            
          
        	aedCn7__Client_Fee_Invoice_Header__c csihObj = new aedCn7__Client_Fee_Invoice_Header__c();
        	csihObj.aedCn7__CL_Invoice_Date__c = paysheetVal.Pay_Date__c;
            csihObj.aedCn7__CL_Due_On__c = paysheetVal.Pay_Date__c;
            csihObj.aedCn7__CL_Account__c = paysheetVal.Client_Account__c;
            csihObj.aedCn7__CL_Analysis_1__c = paysheetVal.Depot_Code__c;
            csihObj.aedCn7__CL_Analysis_2__c = paysheetVal.Time_Period__c;
            csihObj.aedCn7__CL_Currency__c = paysheetVal.Client_Account__r.aed0n7__Preferred_Currency1__c;
            csihObj.Pay_Sheet__c = paysheetVal.Id;
            csihObj.aedCn7__CL_Company__c = paysheetVal.Client_Account__r.aed0n7__Company__c;
            
            List<aedCn7__Client_Fee_Invoice_Header__c> csihList = new List<aedCn7__Client_Fee_Invoice_Header__c>{csihObj};
            csihObj =  (aedCn7__Client_Fee_Invoice_Header__c)aed0n7.aedonAppExUtils.aedonInsert(csihList)[0];
		
           	aedCn7__Client_Fee_Invoice_Header__c csih = [Select Id, aedCn7__CL_Gross_Amount__c,aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c,aedCn7__CL_Company__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: csihObj.Id WITH SECURITY_ENFORCED];
            Decimal taxRate = 0.00;
            Decimal taxPayable = 0.00;
            Decimal netTransactionAmount = 0.00;
            if(paysheetVal.Generate_Product__c != null && paysheetVal.Generate_Product_Quantity__c > 0 && paysheetVal.Generate_Product_Price__c > 0){
                    aedCn7__Client_Fee_Invoice_Transactions__c csitObj1 = new aedCn7__Client_Fee_Invoice_Transactions__c(); 
                    csitObj1.aedCn7__CL_Product__c = paysheetVal.Generate_Product__c;
                    csitObj1.aedCn7__CL_Quantity__c = paysheetVal.Generate_Product_Quantity__c;
                    csitObj1.aedCn7__CL_Unit_Price__c = paysheetVal.Generate_Product_Price__c;
                    csitObj1.aedCn7__CL_Nominal_Code__c =paysheetVal.Generate_Product__r.aed0n7__Sales_Account1__c;
                    csitObj1.aedCn7__CL_Sale_VAT__c = [select aed0n7__VAT_Code__c,aed0n7__VAT_Code__r.Name from aed0n7__Product_Tax_Treatment__c WHERE 
                                                       aed0n7__Company__c =:csih.aedCn7__CL_Company__c AND aed0n7__Product__c =:paysheetVal.Generate_Product__c AND 
                                                       aed0n7__Tax_Treatment__c=:csih.aedCn7__CL_Account__r.aed0n7__Tax_Treatment__c  WITH SECURITY_ENFORCED].aed0n7__VAT_Code__c;
                    csitObj1.aedCn7__Client_Fee_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj1);
                	netTransactionAmount = csitObj1.aedCn7__CL_Quantity__c * csitObj1.aedCn7__CL_Unit_Price__c;
                    taxRate = [Select Id, Name, aed0n7__Rate__c from aed0n7__VAT__c where Id=: csitObj1.aedCn7__CL_Sale_VAT__c and aed0n7__Company__c =:csihObj.aedCn7__CL_Company__c WITH SECURITY_ENFORCED].aed0n7__Rate__c; // aedCn5__CL_Sale_VAT__r.Name aedCn5__CL_Net_Transaction_Amount__c * csitObj.aedCn5__CL_Tax_Rate__c;
					taxPayable = netTransactionAmount * (taxRate/100);
                }
        	

            paysheetVal.Status__c = 'Client Fee Invoice created';
        	paysheetVal.Fee_Invoice_created__c = true;
            csitList = aed0n7.aedonAppExUtils.aedonInsert(csitList); 
            
    		csih = [Select Id, aedCn7__CL_Gross_Amount__c from aedCn7__Client_Fee_Invoice_Header__c where Id =: csihObj.Id WITH SECURITY_ENFORCED];
            paysheetVal.Generate_Product_Gross_Amount__c = csih.aedCn7__CL_Gross_Amount__c + taxPayable;
            
            List<Pay_Sheet__c> payList = new List<Pay_Sheet__c>{paysheetVal};
            paysheetVal =  (Pay_Sheet__c)aed0n7.aedonAppExUtils.aedonUpdate(payList)[0];
        } 
        return errorMessageReturn;   
    }
    
    /*public static void paysheetCI(List<Pay_Sheet__c> paysheetList){
    	paysheetList = [SELECT Account_Address_1__c,Account_Address_2__c,Account_City__c,Account_Number__c,Account_Post_Code__c,Below_Minimum_Treshold__c,
        								Billing_Address_Line_1__c,Billing_Address_Line_2__c,Billing_City__c,Billing_Post_Code__c,Client_Account__c,Client_Email__c,CreatedById,CreatedDate,
        								Depot_Code__c,Driver_Role__c,End_User__c,
        								Flat_Rate_First_Year_Discount__c,Flat_Rate_VAT__c,From_Date__c,Generate_Product_Gross_Amount__c,Generate_Product_Net_Amount__c,Generate_Product_Price__c,
        								Generate_Product_Quantity__c,Generate_Product_VAT_Code__c,Generate_Product_VAT_Rate__c,Generate_Product_VAT__c,Generate_Product__c,
        								G_Number_Client_Account_Verification__c,G_Number_Client_Account__c,G_Number__c,Id,
                                        Income_1_Gross_Amount__c,Income_1_Net_Amount__c,Income_1_Price__c,Income_1_Quantity__c,Income_1__c,
        								Income_2_Gross_Amount__c,Income_2_Net_Amount__c,Income_2_Price__c,Income_2_Quantity__c,Income_2__c,
                                        Income_3_Gross_Amount__c,Income_3_Net_Amount__c,Income_3_Price__c,Income_3_Quantity__c,Income_3__c,
                                        Income_4_Gross_Amount__c,Income_4_Net_Amount__c,Income_4_Price__c,Income_4_Quantity__c,Income_4__c,
                                        Income_5_Gross_Amount__c,Income_5_Net_Amount__c,Income_5_Price__c,Income_5_Quantity__c,Income_5__c,
                                        Income_6_Gross_Amount__c,Income_6_Net_Amount__c,Income_6_Price__c,Income_6_Quantity__c,Income_6__c,
                                        Income_7_Gross_Amount__c,Income_7_Net_Amount__c,Income_7_Price__c,Income_7_Quantity__c,Income_7__c,
                                        Income_8_Gross_Amount__c,Income_8_Net_Amount__c,Income_8_Price__c,Income_8_Quantity__c,Income_8__c,
                                        Income_9_Gross_Amount__c,Income_9_Net_Amount__c,Income_9_Price__c,Income_9_Quantity__c,Income_9__c,
                                        Income_10_Gross_Amount__c,Income_10_Net_Amount__c,Income_10_Price__c, Income_10_Quantity__c,Income_10__c,
                                        Income_11_Gross_Amount__c,Income_11_Net_Amount__c,Income_11_Price__c, Income_11_Quantity__c,Income_11__c,
                                        Income_12_Gross_Amount__c,Income_12_Net_Amount__c,Income_12_Price__c, Income_12_Quantity__c,Income_12__c,
                                        Deduction_1_Gross_Amount__c,Deduction_1_Net_Amount__c,Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_1__c,
                                        Deduction_2_Gross_Amount__c,Deduction_2_Net_Amount__c,Deduction_2_Price__c,Deduction_2_Quantity__c,Deduction_2__c,
                                        Deduction_3_Gross_Amount__c,Deduction_3_Net_Amount__c,Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_3__c,
                                        Deduction_4_Gross_Amount__c,Deduction_4_Net_Amount__c,Deduction_4_Price__c,Deduction_4_Quantity__c,Deduction_4__c,
                                        Deduction_5_Gross_Amount__c,Deduction_5_Net_Amount__c,Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_5__c,
                                        Deduction_6_Gross_Amount__c,Deduction_6_Net_Amount__c,Deduction_6_Price__c,Deduction_6_Quantity__c,Deduction_6__c,
                                        Deduction_7_Gross_Amount__c,Deduction_7_Net_Amount__c,Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_7__c,
                                        Deduction_8_Gross_Amount__c,Deduction_8_Net_Amount__c,Deduction_8_Price__c,Deduction_8_Quantity__c,Deduction_8__c,
                                        Deduction_9_Gross_Amount__c,Deduction_9_Net_Amount__c,Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_9__c,
        								Deduction_10_Gross_Amount__c,Deduction_10_Net_Amount__c,Deduction_10_Price__c,Deduction_10_Quantity__c,Deduction_10__c,
                                        Deduction_11_Gross_Amount__c,Deduction_11_Net_Amount__c,Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_11__c,
                                        Deduction_12_Gross_Amount__c,Deduction_12_Net_Amount__c,Deduction_12_Price__c,Deduction_12_Quantity__c,Deduction_12__c,
        								Main_Contractor__c,Minimum_Invoicing_Threshold__c,Name,Net_Flat_Rate_VAT__c,Net_Remittance_Amount__c,No_of_Occurences_of_G_Number__c,OwnerId,Pay_Date__c,
                                        Recurrence_of_Same_Driver__c,Sort_Code__c,Status__c,Stop_Fee_Invoice__c,Time_Period__c,Total_Deductions__c,Total_Gross__c,Total_Income__c,Total_Net_Amount__c,
                                        Total_VAT__c,To_Date__c,UTR__c,VAT_Effective_Date__c,VAT_Number__c,VAT_Registered__c,Client_Account__r.aed0n7__Currency__c,Nominal_Code__c ,Main_Contractor__r.aed0n7__Preferred_Currency1__c,
                                        Income_1__r.aed0n7__Purchase_Account1__c, Income_2__r.aed0n7__Purchase_Account1__c, Income_3__r.aed0n7__Purchase_Account1__c, Income_4__r.aed0n7__Purchase_Account1__c, Income_5__r.aed0n7__Purchase_Account1__c,
                                        Income_6__r.aed0n7__Purchase_Account1__c, Income_7__r.aed0n7__Purchase_Account1__c, Income_8__r.aed0n7__Purchase_Account1__c, Income_9__r.aed0n7__Purchase_Account1__c, Income_10__r.aed0n7__Purchase_Account1__c,
                                        Income_11__r.aed0n7__Purchase_Account1__c, Income_12__r.aed0n7__Purchase_Account1__c,Income_1__r.aed0n7__Purchase_VAT_Code__c, Income_2__r.aed0n7__Purchase_VAT_Code__c, Income_3__r.aed0n7__Purchase_VAT_Code__c, Income_4__r.aed0n7__Purchase_VAT_Code__c, Income_5__r.aed0n7__Purchase_VAT_Code__c,
                                        Income_6__r.aed0n7__Purchase_VAT_Code__c, Income_7__r.aed0n7__Purchase_VAT_Code__c, Income_8__r.aed0n7__Purchase_VAT_Code__c, Income_9__r.aed0n7__Purchase_VAT_Code__c, Income_10__r.aed0n7__Purchase_VAT_Code__c,
                                        Income_11__r.aed0n7__Purchase_VAT_Code__c, Income_12__r.aed0n7__Purchase_VAT_Code__c,
                                        Deduction_1__r.aed0n7__Purchase_Account1__c, Deduction_2__r.aed0n7__Purchase_Account1__c, Deduction_3__r.aed0n7__Purchase_Account1__c, Deduction_4__r.aed0n7__Purchase_Account1__c, Deduction_5__r.aed0n7__Purchase_Account1__c,
                                        Deduction_6__r.aed0n7__Purchase_Account1__c, Deduction_7__r.aed0n7__Purchase_Account1__c, Deduction_8__r.aed0n7__Purchase_Account1__c, Deduction_9__r.aed0n7__Purchase_Account1__c, Deduction_10__r.aed0n7__Purchase_Account1__c,
                                        Deduction_11__r.aed0n7__Purchase_Account1__c, Deduction_12__r.aed0n7__Purchase_Account1__c,Deduction_1__r.aed0n7__Purchase_VAT_Code__c, Deduction_2__r.aed0n7__Purchase_VAT_Code__c, Deduction_3__r.aed0n7__Purchase_VAT_Code__c, Deduction_4__r.aed0n7__Purchase_VAT_Code__c, Deduction_5__r.aed0n7__Purchase_VAT_Code__c,
                                        Deduction_6__r.aed0n7__Purchase_VAT_Code__c, Deduction_7__r.aed0n7__Purchase_VAT_Code__c, Deduction_8__r.aed0n7__Purchase_VAT_Code__c, Deduction_9__r.aed0n7__Purchase_VAT_Code__c, Deduction_10__r.aed0n7__Purchase_VAT_Code__c,
                                        Deduction_11__r.aed0n7__Purchase_VAT_Code__c, Deduction_12__r.aed0n7__Purchase_VAT_Code__c
                                        FROM Pay_Sheet__c  where Id IN: paysheetList WITH SECURITY_ENFORCED];
        
		List<aedCn7__Client_Purchase_Invoice_Header__c> csihList = new List<aedCn7__Client_Purchase_Invoice_Header__c>();
        List<aedCn7__Client_Purchase_Invoice_Transactions__c> csitList = new List<aedCn7__Client_Purchase_Invoice_Transactions__c>();
        
		for(Pay_Sheet__c paysheetVal : paysheetList){
        	aedCn7__Client_Purchase_Invoice_Header__c csihObj = new aedCn7__Client_Purchase_Invoice_Header__c();
        	csihObj.aedCn7__CL_Invoice_Date__c = paysheetVal.Pay_Date__c;
            csihObj.aedCn7__CL_Due_On__c = paysheetVal.Pay_Date__c;
            csihObj.aedCn7__CL_Account__c = paysheetVal.Main_Contractor__c;
            csihObj.aedCn7__Client_Account_Lookup__c = paysheetVal.Client_Account__c;
            csihObj.aedCn7__CL_Analysis_1__c = paysheetVal.Depot_Code__c;
            csihObj.aedCn7__CL_Analysis_2__c = paysheetVal.Time_Period__c;
            csihObj.aedCn7__CL_Currency__c = paysheetVal.Main_Contractor__r.aed0n7__Preferred_Currency1__c;
            csihObj.Pay_Sheet__c = paysheetVal.Id;
            csihList.add(csihObj);
    	}        
        
        csihList = aed0n7.aedonAppExUtils.aedonInsert(csihList);
		
        
        for(Pay_Sheet__c paysheetVal : paysheetList){
            for(aedCn7__Client_Purchase_Invoice_Header__c csih : [Select Id from aedCn7__Client_Purchase_Invoice_Header__c where Pay_Sheet__c =: paysheetVal.Id WITH SECURITY_ENFORCED]){
                 if(paysheetVal.Income_1__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj1 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj1.aedCn7__CL_Product__c = paysheetVal.Income_1__c;
                    csitObj1.aedCn7__CL_Quantity__c = paysheetVal.Income_1_Quantity__c;
                    csitObj1.aedCn7__CL_Unit_Price__c = paysheetVal.Income_1_Price__c;
                    csitObj1.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_1__r.aed0n7__Purchase_Account1__c;
                    csitObj1.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_1__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj1.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj1);
                }
                if(paysheetVal.Income_2__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj2 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj2.aedCn7__CL_Product__c = paysheetVal.Income_2__c;
                    csitObj2.aedCn7__CL_Quantity__c = paysheetVal.Income_2_Quantity__c;
                    csitObj2.aedCn7__CL_Unit_Price__c = paysheetVal.Income_2_Price__c;
                    csitObj2.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_2__r.aed0n7__Purchase_Account1__c;
                    csitObj2.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_2__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj2.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj2);
                }
                if(paysheetVal.Income_3__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj3 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj3.aedCn7__CL_Product__c = paysheetVal.Income_3__c;
                    csitObj3.aedCn7__CL_Quantity__c = paysheetVal.Income_3_Quantity__c;
                    csitObj3.aedCn7__CL_Unit_Price__c = paysheetVal.Income_3_Price__c;
                    csitObj3.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_3__r.aed0n7__Purchase_Account1__c;
                    csitObj3.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_3__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj3.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj3);
                }
                if(paysheetVal.Income_4__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj4 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj4.aedCn7__CL_Product__c = paysheetVal.Income_4__c;
                    csitObj4.aedCn7__CL_Quantity__c = paysheetVal.Income_4_Quantity__c;
                    csitObj4.aedCn7__CL_Unit_Price__c = paysheetVal.Income_4_Price__c;
                    csitObj4.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_4__r.aed0n7__Purchase_Account1__c;
                    csitObj4.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_4__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj4.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj4);
                }
                if(paysheetVal.Income_5__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj5 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj5.aedCn7__CL_Product__c = paysheetVal.Income_5__c;
                    csitObj5.aedCn7__CL_Quantity__c = paysheetVal.Income_5_Quantity__c;
                    csitObj5.aedCn7__CL_Unit_Price__c = paysheetVal.Income_5_Price__c;
                    csitObj5.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_5__r.aed0n7__Purchase_Account1__c;
                    csitObj5.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_5__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj5.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj5);
                }
                if(paysheetVal.Income_6__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj6 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj6.aedCn7__CL_Product__c = paysheetVal.Income_6__c;
                    csitObj6.aedCn7__CL_Quantity__c = paysheetVal.Income_6_Quantity__c;
                    csitObj6.aedCn7__CL_Unit_Price__c = paysheetVal.Income_6_Price__c;
                    csitObj6.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_6__r.aed0n7__Purchase_Account1__c;
                    csitObj6.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_6__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj6.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj6);
                }
                if(paysheetVal.Income_7__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj7 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj7.aedCn7__CL_Product__c = paysheetVal.Income_7__c;
                    csitObj7.aedCn7__CL_Quantity__c = paysheetVal.Income_7_Quantity__c;
                    csitObj7.aedCn7__CL_Unit_Price__c = paysheetVal.Income_7_Price__c;
                    csitObj7.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_7__r.aed0n7__Purchase_Account1__c;
                    csitObj7.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_7__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj7.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj7);
                }
                if(paysheetVal.Income_8__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj8 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj8.aedCn7__CL_Product__c = paysheetVal.Income_8__c;
                    csitObj8.aedCn7__CL_Quantity__c = paysheetVal.Income_8_Quantity__c;
                    csitObj8.aedCn7__CL_Unit_Price__c = paysheetVal.Income_8_Price__c;
                    csitObj8.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_8__r.aed0n7__Purchase_Account1__c;
                    csitObj8.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_8__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj8.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj8);
                }
                if(paysheetVal.Income_9__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj9 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj9.aedCn7__CL_Product__c = paysheetVal.Income_9__c;
                    csitObj9.aedCn7__CL_Quantity__c = paysheetVal.Income_9_Quantity__c;
                    csitObj9.aedCn7__CL_Unit_Price__c = paysheetVal.Income_9_Price__c;
                    csitObj9.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_9__r.aed0n7__Purchase_Account1__c;
                    csitObj9.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_9__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj9.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj9);
                }
                if(paysheetVal.Income_10__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj10 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj10.aedCn7__CL_Product__c = paysheetVal.Income_10__c;
                    csitObj10.aedCn7__CL_Quantity__c = paysheetVal.Income_10_Quantity__c;
                    csitObj10.aedCn7__CL_Unit_Price__c = paysheetVal.Income_10_Price__c;
                    csitObj10.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_10__r.aed0n7__Purchase_Account1__c;
                    csitObj10.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_10__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj10.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj10);
                }
                if(paysheetVal.Income_11__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj11 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj11.aedCn7__CL_Product__c = paysheetVal.Income_11__c;
                    csitObj11.aedCn7__CL_Quantity__c = paysheetVal.Income_11_Quantity__c;
                    csitObj11.aedCn7__CL_Unit_Price__c = paysheetVal.Income_11_Price__c;
                    csitObj11.aedCn7__CL_Nominal_Code__c = paysheetVal.Income_11__r.aed0n7__Purchase_Account1__c;
                    csitObj11.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_11__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj11.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj11);
                }
                if(paysheetVal.Income_12__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj12 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj12.aedCn7__CL_Product__c = paysheetVal.Income_12__c;
                    csitObj12.aedCn7__CL_Quantity__c = paysheetVal.Income_12_Quantity__c;
                    csitObj12.aedCn7__CL_Unit_Price__c = paysheetVal.Income_12_Price__c;
                    csitObj12.aedCn7__CL_Nominal_Code__c =paysheetVal.Income_12__r.aed0n7__Purchase_Account1__c;
                    csitObj12.aedCn7__CL_Purchase_VAT__c = paysheetVal.Income_12__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj12.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj12);
                }
                
                if(paysheetVal.Deduction_1__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj1 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj1.aedCn7__CL_Product__c = paysheetVal.Deduction_1__c;
                    csitObj1.aedCn7__CL_Quantity__c = paysheetVal.Deduction_1_Quantity__c;
                    csitObj1.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_1_Price__c;
                    csitObj1.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_1__r.aed0n7__Purchase_Account1__c;
                    csitObj1.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_1__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj1.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj1);
                }
                if(paysheetVal.Deduction_2__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj2 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj2.aedCn7__CL_Product__c = paysheetVal.Deduction_2__c;
                    csitObj2.aedCn7__CL_Quantity__c = paysheetVal.Deduction_2_Quantity__c;
                    csitObj2.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_2_Price__c;
                    csitObj2.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_2__r.aed0n7__Purchase_Account1__c;
                    csitObj2.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_2__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj2.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj2);
                }
                if(paysheetVal.Deduction_3__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj3 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj3.aedCn7__CL_Product__c = paysheetVal.Deduction_3__c;
                    csitObj3.aedCn7__CL_Quantity__c = paysheetVal.Deduction_3_Quantity__c;
                    csitObj3.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_3_Price__c;
                    csitObj3.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_3__r.aed0n7__Purchase_Account1__c;
                    csitObj3.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_3__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj3.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj3);
                }
                if(paysheetVal.Deduction_4__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj4 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj4.aedCn7__CL_Product__c = paysheetVal.Deduction_4__c;
                    csitObj4.aedCn7__CL_Quantity__c = paysheetVal.Deduction_4_Quantity__c;
                    csitObj4.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_4_Price__c;
                    csitObj4.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_4__r.aed0n7__Purchase_Account1__c;
                    csitObj4.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_4__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj4.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj4);
                }
                if(paysheetVal.Deduction_5__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj5 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj5.aedCn7__CL_Product__c = paysheetVal.Deduction_5__c;
                    csitObj5.aedCn7__CL_Quantity__c = paysheetVal.Deduction_5_Quantity__c;
                    csitObj5.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_5_Price__c;
                    csitObj5.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_5__r.aed0n7__Purchase_Account1__c;
                    csitObj5.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_5__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj5.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj5);
                }
                if(paysheetVal.Deduction_6__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj6 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj6.aedCn7__CL_Product__c = paysheetVal.Deduction_6__c;
                    csitObj6.aedCn7__CL_Quantity__c = paysheetVal.Deduction_6_Quantity__c;
                    csitObj6.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_6_Price__c;
                    csitObj6.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_6__r.aed0n7__Purchase_Account1__c;
                    csitObj6.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_6__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj6.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj6);
                }
                if(paysheetVal.Deduction_7__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj7 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj7.aedCn7__CL_Product__c = paysheetVal.Deduction_7__c;
                    csitObj7.aedCn7__CL_Quantity__c = paysheetVal.Deduction_7_Quantity__c;
                    csitObj7.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_7_Price__c;
                    csitObj7.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_7__r.aed0n7__Purchase_Account1__c;
                    csitObj7.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_7__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj7.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj7);
                }
                if(paysheetVal.Deduction_8__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj8 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj8.aedCn7__CL_Product__c = paysheetVal.Deduction_8__c;
                    csitObj8.aedCn7__CL_Quantity__c = paysheetVal.Deduction_8_Quantity__c;
                    csitObj8.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_8_Price__c;
                    csitObj8.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_8__r.aed0n7__Purchase_Account1__c;
                    csitObj8.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_8__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj8.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj8);
                }
                if(paysheetVal.Deduction_9__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj9 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj9.aedCn7__CL_Product__c = paysheetVal.Deduction_9__c;
                    csitObj9.aedCn7__CL_Quantity__c = paysheetVal.Deduction_9_Quantity__c;
                    csitObj9.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_9_Price__c;
                    csitObj9.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_9__r.aed0n7__Purchase_Account1__c;
                    csitObj9.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_9__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj9.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj9);
                }
                if(paysheetVal.Deduction_10__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj10 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj10.aedCn7__CL_Product__c = paysheetVal.Deduction_10__c;
                    csitObj10.aedCn7__CL_Quantity__c = paysheetVal.Deduction_10_Quantity__c;
                    csitObj10.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_10_Price__c;
                    csitObj10.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_10__r.aed0n7__Purchase_Account1__c;
                    csitObj10.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_10__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj10.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj10);
                }
                if(paysheetVal.Deduction_11__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj11 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj11.aedCn7__CL_Product__c = paysheetVal.Deduction_11__c;
                    csitObj11.aedCn7__CL_Quantity__c = paysheetVal.Deduction_11_Quantity__c;
                    csitObj11.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_11_Price__c;
                    csitObj11.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_11__r.aed0n7__Purchase_Account1__c;
                    csitObj11.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_11__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj11.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj11);
                }
                if(paysheetVal.Deduction_12__c != null){
                    aedCn7__Client_Purchase_Invoice_Transactions__c csitObj12 = new aedCn7__Client_Purchase_Invoice_Transactions__c(); 
                    csitObj12.aedCn7__CL_Product__c = paysheetVal.Deduction_12__c;
                    csitObj12.aedCn7__CL_Quantity__c = paysheetVal.Deduction_12_Quantity__c;
                    csitObj12.aedCn7__CL_Unit_Price__c = paysheetVal.Deduction_12_Price__c;
                    csitObj12.aedCn7__CL_Nominal_Code__c = paysheetVal.Deduction_12__r.aed0n7__Purchase_Account1__c;
                    csitObj12.aedCn7__CL_Purchase_VAT__c = paysheetVal.Deduction_12__r.aed0n7__Purchase_VAT_Code__c;
                    csitObj12.aedCn7__Client_Purchase_Invoice_Header__c = csih.Id;
                    csitList.add(csitObj12);
                }
        	}
            paysheetVal.Status__c = 'Client Purchase Invoice created';
        }
        
        csitList = aed0n7.aedonAppExUtils.aedonInsert(csitList);   
        paysheetList = aed0n7.aedonAppExUtils.aedonUpdate(paysheetList);
    }*/
}