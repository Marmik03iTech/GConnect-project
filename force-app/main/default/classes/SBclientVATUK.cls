global with sharing  class SBclientVATUK {
	
    @AuraEnabled
    global static  List<aed0n7__Accrual_Transactions__c> fillAccrualBoxesAedon(List<aed0n7__Accrual_Transactions__c> listAccrualTransactions) {
        Boolean isValidSObjectType = Schema.getGlobalDescribe().containsKey('aed0n7__Accrual_Transactions__c');
        if (!isValidSObjectType) {
            throw new AuraHandledException('Invalid input of ObjectName');
        }
        Schema.DescribeSObjectResult describeResult = Schema.getGlobalDescribe().get('aed0n7__Accrual_Transactions__c').getDescribe();
        Boolean hasAccessToSObjectType = describeResult.isAccessible();
            if (!hasAccessToSObjectType) {
                throw new AuraHandledException('No Access of ObjectType');
            }

        for(aed0n7__Accrual_Transactions__c objAccrualTransaction :listAccrualTransactions ) {
            objAccrualTransaction.aed0n7__Box_1__c = 0;
            objAccrualTransaction.aed0n7__Box_2__c = 0;
            objAccrualTransaction.aed0n7__Box_3__c = 0;
            objAccrualTransaction.aed0n7__Box_4__c = 0;
            objAccrualTransaction.aed0n7__Box_5__c = 0;
            objAccrualTransaction.aed0n7__Box_6__c = 0;
            objAccrualTransaction.aed0n7__Box_7__c = 0;
            objAccrualTransaction.aed0n7__Box_8__c = 0;
            objAccrualTransaction.aed0n7__Box_9__c = 0;
        
            // box 1 logic start
            if (objAccrualTransaction.aed0n7__Transaction_Type__c  == 'FI') {
            	objAccrualTransaction.aed0n7__Box_1__c += objAccrualTransaction.aed0n7__FX_Tax_Amount__c;
            }
            // box 1 logic end
                       
            // box 2 logic start
            objAccrualTransaction.aed0n7__Box_2__c = 0.0;
            // box 2 logic end
                        
            // box 3 logic start
            objAccrualTransaction.aed0n7__Box_3__c = objAccrualTransaction.aed0n7__Box_1__c + objAccrualTransaction.aed0n7__Box_2__c; 
            // box 3 logic end
                        
            // box 4 logic start
            objAccrualTransaction.aed0n7__Box_4__c = 0.0;
            // box 4 logic end
                        
            // box 5 logic start
            objAccrualTransaction.aed0n7__Box_5__c = objAccrualTransaction.aed0n7__Box_3__c - objAccrualTransaction.aed0n7__Box_4__c; 
            // box 5 logic end
                        
            // box 6 logic start
            if (objAccrualTransaction.aed0n7__Transaction_Type__c  == 'FI' ) {
            	objAccrualTransaction.aed0n7__Box_6__c += objAccrualTransaction.aed0n7__FX_Net_Amount__c;
            }
            // box 6 logic end
                       
            // box 7 logic start
            objAccrualTransaction.aed0n7__Box_7__c = 0.0;
            // box 7 logic end
                        
            // box 8 logic start
            objAccrualTransaction.aed0n7__Box_8__c = 0.0;
            // box 8 logic end
                        
            // box 9 logic start
            objAccrualTransaction.aed0n7__Box_9__c = 0.0;
            // box 9 logic end
        }
        return listAccrualTransactions; 
    }
    
    @AuraEnabled
    global static  List<aedCn7__Client_Accrual_Transactions__c> fillAccrualBoxes(List<aedCn7__Client_Accrual_Transactions__c> listAccrualTransactions) {
        Boolean isValidSObjectType = Schema.getGlobalDescribe().containsKey('aedCn7__Client_Accrual_Transactions__c');
        if (!isValidSObjectType) {
            throw new AuraHandledException('Invalid input of ObjectName');
        }
        Schema.DescribeSObjectResult describeResult = Schema.getGlobalDescribe().get('aedCn7__Client_Accrual_Transactions__c').getDescribe();
        Boolean hasAccessToSObjectType = describeResult.isAccessible();
            if (!hasAccessToSObjectType) {
                throw new AuraHandledException('No Access of ObjectType');
            }

        for(aedCn7__Client_Accrual_Transactions__c objAccrualTransaction :listAccrualTransactions ) {
            objAccrualTransaction.aedCn7__CL_Box_1__c = 0;
            objAccrualTransaction.aedCn7__CL_Box_2__c = 0;
            objAccrualTransaction.aedCn7__CL_Box_3__c = 0;
            objAccrualTransaction.aedCn7__CL_Box_4__c = 0;
            objAccrualTransaction.aedCn7__CL_Box_5__c = 0;
            objAccrualTransaction.aedCn7__CL_Box_6__c = 0;
            objAccrualTransaction.aedCn7__CL_Box_7__c = 0;
            objAccrualTransaction.aedCn7__CL_Box_8__c = 0;
            objAccrualTransaction.aedCn7__CL_Box_9__c = 0;
        	
            // box 1 logic start
            if (objAccrualTransaction.aedCn7__CL_Transaction_Type__c  == 'KI') {
                objAccrualTransaction.aedCn7__CL_Box_1__c += objAccrualTransaction.aedCn7__CL_FX_Tax_Amount__c;
            }
            // box 1 logic end
                        
            // box 2 logic start
            objAccrualTransaction.aedCn7__CL_Box_2__c = 0.0;
            // box 2 logic end
                        
            // box 3 logic start
            objAccrualTransaction.aedCn7__CL_Box_3__c = objAccrualTransaction.aedCn7__CL_Box_1__c + objAccrualTransaction.aedCn7__CL_Box_2__c; 
            // box 3 logic end
                        
            // box 4 logic start
            if (objAccrualTransaction.aedCn7__CL_Transaction_Type__c  == 'CI') {
                objAccrualTransaction.aedCn7__CL_Box_4__c += objAccrualTransaction.aedCn7__CL_FX_Tax_Amount__c;
             }
            // box 4 logic end
                        
            // box 5 logic start
            objAccrualTransaction.aedCn7__CL_Box_5__c = objAccrualTransaction.aedCn7__CL_Box_3__c - objAccrualTransaction.aedCn7__CL_Box_4__c; 
            // box 5 logic end
                        
            // box 6 logic start
            if (objAccrualTransaction.aedCn7__CL_Transaction_Type__c  == 'KI') {
                system.debug(objAccrualTransaction.aedCn7__CL_Box_6__c );
                system.debug(objAccrualTransaction.aedCn7__CL_FX_Net_Amount__c );
                if (objAccrualTransaction.aedCn7__CL_Tax_Code_Type__c != 'Journals' && objAccrualTransaction.aedCn7__CL_Tax_Category__c != 'Outside Scope'){
                    objAccrualTransaction.aedCn7__CL_Box_6__c += objAccrualTransaction.aedCn7__CL_FX_Net_Amount__c;
                }
            }
            // box 6 logic end
                       
            // box 7 logic start
            if (objAccrualTransaction.aedCn7__CL_Transaction_Type__c  == 'CI') {
                if (objAccrualTransaction.aedCn7__CL_Tax_Code_Type__c != 'Journals' && objAccrualTransaction.aedCn7__CL_Tax_Category__c != 'Outside Scope'){
                	objAccrualTransaction.aedCn7__CL_Box_7__c += objAccrualTransaction.aedCn7__CL_FX_Net_Amount__c;
                }
            }
            // box 7 logic end
                        
            // box 8 logic start
            objAccrualTransaction.aedCn7__CL_Box_8__c = 0.0;
            // box 8 logic end
                        
            // box 9 logic start
            objAccrualTransaction.aedCn7__CL_Box_9__c = 0.0;
            // box 9 logic end
        }
        return listAccrualTransactions; 
    }
    
    @AuraEnabled
    global static List<aedCn7__Client_Prorated_Cash_Transaction__c> fillCashBoxes(List<aedCn7__Client_Prorated_Cash_Transaction__c> listProratedCashTransactions) {
        
        
        Boolean isValidSObjectType = Schema.getGlobalDescribe().containsKey('aedCn7__Client_Prorated_Cash_Transaction__c');
        if (!isValidSObjectType) {
            throw new AuraHandledException('Invalid input of ObjectName');
        }
        Schema.DescribeSObjectResult describeResult = Schema.getGlobalDescribe().get('aedCn7__Client_Prorated_Cash_Transaction__c').getDescribe();
        Boolean hasAccessToSObjectType = describeResult.isAccessible();
            if (!hasAccessToSObjectType) {
                throw new AuraHandledException('No Access of ObjectType');
            }

        
        for(aedCn7__Client_Prorated_Cash_Transaction__c objProratedCashTransaction :listProratedCashTransactions ) {
            objProratedCashTransaction.aedCn7__CL_Box_1__c = 0;
            objProratedCashTransaction.aedCn7__CL_Box_2__c = 0;
            objProratedCashTransaction.aedCn7__CL_Box_3__c = 0;
            objProratedCashTransaction.aedCn7__CL_Box_4__c = 0;
            objProratedCashTransaction.aedCn7__CL_Box_5__c = 0;
            objProratedCashTransaction.aedCn7__CL_Box_6__c = 0;
            objProratedCashTransaction.aedCn7__CL_Box_7__c = 0;
            objProratedCashTransaction.aedCn7__CL_Box_8__c = 0;
            objProratedCashTransaction.aedCn7__CL_Box_9__c = 0;
            
            //box 1 logic start
            if (objProratedCashTransaction.aedCn7__CL_Type__c  == 'KP') {
            	objProratedCashTransaction.aedCn7__CL_Box_1__c += objProratedCashTransaction.aedCn7__CL_FX_Tax_Amount__c;
            }
		    //box 1 logic end   
            
            // box 2 logic start
            objProratedCashTransaction.aedCn7__CL_Box_2__c = 0.0;
            // box 2 logic end
                    
            // box 3 logic start
            objProratedCashTransaction.aedCn7__CL_Box_3__c = objProratedCashTransaction.aedCn7__CL_Box_1__c + objProratedCashTransaction.aedCn7__CL_Box_2__c; 
            // box 3 logic end
                    
            // box 4 logic start
            if (objProratedCashTransaction.aedCn7__CL_Type__c  == 'CP') {
            	objProratedCashTransaction.aedCn7__CL_Box_4__c += objProratedCashTransaction.aedCn7__CL_FX_Tax_Amount__c;
            }
            // box 4 logic end
                    
            // box 5 logic start
            objProratedCashTransaction.aedCn7__CL_Box_5__c = objProratedCashTransaction.aedCn7__CL_Box_3__c- objProratedCashTransaction.aedCn7__CL_Box_4__c; 
            // box 5 logic end
                    
            // box 6 logic start
            if(objProratedCashTransaction.aedCn7__CL_Type__c  == 'KP') {
             	objProratedCashTransaction.aedCn7__CL_Box_6__c += objProratedCashTransaction.aedCn7__CL_FX_Net_Amount__c;
            }
            // box 6 logic end
                    
            // box 7 logic start
			if(objProratedCashTransaction.aedCn7__CL_Type__c  == 'CP') {
            	objProratedCashTransaction.aedCn7__CL_Box_7__c += objProratedCashTransaction.aedCn7__CL_FX_Net_Amount__c;
            }
            // box 7 logic end
                   
            // box 8 logic start
            objProratedCashTransaction.aedCn7__CL_Box_8__c = 0.0;        
            // box 8 logic end
                    
            // box 9 logic start
            objProratedCashTransaction.aedCn7__CL_Box_9__c = 0.0;       
            // box 9 logic end
        }
        return listProratedCashTransactions;
    }
   
    @AuraEnabled
    global static List<aed0n7__Prorated_Cash_Transaction__c> fillCashBoxesAedon(List<aed0n7__Prorated_Cash_Transaction__c> listProratedCashTransactions) {
        
        
        Boolean isValidSObjectType = Schema.getGlobalDescribe().containsKey('aed0n7__Prorated_Cash_Transaction__c');
        if (!isValidSObjectType) {
            throw new AuraHandledException('Invalid input of ObjectName');
        }
        Schema.DescribeSObjectResult describeResult = Schema.getGlobalDescribe().get('aed0n7__Prorated_Cash_Transaction__c').getDescribe();
        Boolean hasAccessToSObjectType = describeResult.isAccessible();
            if (!hasAccessToSObjectType) {
                throw new AuraHandledException('No Access of ObjectType');
            }

        
        for(aed0n7__Prorated_Cash_Transaction__c objProratedCashTransaction :listProratedCashTransactions ) {
            objProratedCashTransaction.aed0n7__Box_1__c = 0;
            objProratedCashTransaction.aed0n7__Box_2__c = 0;
            objProratedCashTransaction.aed0n7__Box_3__c = 0;
            objProratedCashTransaction.aed0n7__Box_4__c = 0;
            objProratedCashTransaction.aed0n7__Box_5__c = 0;
            objProratedCashTransaction.aed0n7__Box_6__c = 0;
            objProratedCashTransaction.aed0n7__Box_7__c = 0;
            objProratedCashTransaction.aed0n7__Box_8__c = 0;
            objProratedCashTransaction.aed0n7__Box_9__c = 0;
            
            //box 1 logic start
            if (objProratedCashTransaction.aed0n7__Type__c  == 'FP') {
            	objProratedCashTransaction.aed0n7__Box_1__c += objProratedCashTransaction.aed0n7__FX_Tax_Amount__c;
            }
		    //box 1 logic end   
            
            // box 2 logic start
            objProratedCashTransaction.aed0n7__Box_2__c = 0.0;
            // box 2 logic end
                    
            // box 3 logic start
            objProratedCashTransaction.aed0n7__Box_3__c = objProratedCashTransaction.aed0n7__Box_1__c + objProratedCashTransaction.aed0n7__Box_2__c; 
            // box 3 logic end
                    
            // box 4 logic start
            objProratedCashTransaction.aed0n7__Box_4__c = 0.0;
            // box 4 logic end
                    
            // box 5 logic start
            objProratedCashTransaction.aed0n7__Box_5__c = objProratedCashTransaction.aed0n7__Box_3__c- objProratedCashTransaction.aed0n7__Box_4__c; 
            // box 5 logic end
                    
            // box 6 logic start
            if(objProratedCashTransaction.aed0n7__Type__c  == 'FP') {
            	objProratedCashTransaction.aed0n7__Box_6__c += objProratedCashTransaction.aed0n7__FX_Net_Amount__c;
            }
            // box 6 logic end
                    
            // box 7 logic start
            objProratedCashTransaction.aed0n7__Box_7__c = 0.0;
            // box 7 logic end
                   
            // box 8 logic start
            objProratedCashTransaction.aed0n7__Box_8__c = 0.0;        
            // box 8 logic end
                    
            // box 9 logic start
            objProratedCashTransaction.aed0n7__Box_9__c = 0.0;       
            // box 9 logic end
        }
        return listProratedCashTransactions;
    }
}