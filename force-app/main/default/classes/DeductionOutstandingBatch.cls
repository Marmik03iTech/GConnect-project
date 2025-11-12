global class DeductionOutstandingBatch implements Database.Batchable<SObject>, Database.Stateful {
    
    private Set<Id> paySheetIds;
    
    public DeductionOutstandingBatch(Set<Id> inputPaySheetIds) {
        this.paySheetIds = inputPaySheetIds;
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Client_Account__c, End_User__c, Depot_Code__c,
            Main_Contractor__c, Auto_Deduction__c, Total_Income__c
            FROM Pay_Sheet__c
            WHERE Id IN :paySheetIds
        ]);
    }
    
    global void execute(Database.BatchableContext bc, List<Pay_Sheet__c> scope) {
        try {
            if (scope.isEmpty()) return;
            
            Set<Id> clientAccountIds = new Set<Id>();
            Set<Id> endUserIds = new Set<Id>();
            Set<String> depotCodes = new Set<String>();
            Set<Id> contractorIds = new Set<Id>();
            
            for (Pay_Sheet__c paysheet : scope) {
                if (paysheet.Client_Account__c != null) clientAccountIds.add(paysheet.Client_Account__c);
                if (paysheet.End_User__c != null) endUserIds.add(paysheet.End_User__c);
                if (paysheet.Depot_Code__c != null) depotCodes.add(paysheet.Depot_Code__c);
                if (paysheet.Main_Contractor__c != null) contractorIds.add(paysheet.Main_Contractor__c);
            }
            
            if (clientAccountIds.isEmpty() && endUserIds.isEmpty() && depotCodes.isEmpty() && contractorIds.isEmpty()) {
                return;
            }
            
            List<Deduction__c> allDeductions = [
                SELECT Id, Driver__c, End_User__c, Depot__c, DSP__c, Status__c, Pause__c,
                Deduct_All_Outstanding__c, Balance_After_Payment__c,
                Repayment_Percentage__c, Minimum_Amount_to_Recover__c, CreatedDate
                FROM Deduction__c
                WHERE Status__c = 'Active'
                AND Balance_After_Payment__c > 0
                AND Pause__c = false
                AND Driver__c IN :clientAccountIds
                AND End_User__c IN :endUserIds
                AND Depot__c IN :depotCodes
                AND DSP__c IN :contractorIds
                ORDER BY CreatedDate ASC
            ];
            
            Map<String, List<Deduction__c>> matchMap = new Map<String, List<Deduction__c>>();
            for (Deduction__c ded : allDeductions) {
                String key = generateMatchKey(ded.Driver__c, ded.End_User__c, ded.Depot__c, ded.DSP__c);
                if (!matchMap.containsKey(key)) matchMap.put(key, new List<Deduction__c>());
                matchMap.get(key).add(ded);
            }
            
            List<Deduction_Payment__c> paymentsToInsert = new List<Deduction_Payment__c>();
            Map<Id, Decimal> paySheetTotals = new Map<Id, Decimal>();
            Map<Id, String> deductionStatusesToUpdate = new Map<Id, String>();
            
            List<Deduction__c> deductionsToUpdate = new List<Deduction__c>();
            List<Pay_Sheet__c> paySheetsToUpdate = new List<Pay_Sheet__c>();
            
            
            for (Pay_Sheet__c paysheet : scope) {
                if (paysheet.Total_Income__c == null || paysheet.Total_Income__c <= 0) continue;
                
                String key = generateMatchKey(paysheet.Client_Account__c, paysheet.End_User__c, paysheet.Depot_Code__c, paysheet.Main_Contractor__c);
                List<Deduction__c> matched = matchMap.get(key);
                
                if (matched == null || matched.isEmpty()) continue;
                
                Decimal remainingIncome = paysheet.Total_Income__c;
                Decimal totalDeducted = 0;
                
                List<Deduction__c> allOutStandingDeductionList = new List<Deduction__c>();
                List<Deduction__c> scheduleDeductionList = new List<Deduction__c>();
                
                for (Deduction__c deduction : matched) {
                    if (deduction.Deduct_All_Outstanding__c) {
                        allOutStandingDeductionList.add(deduction);
                    } else {
                        scheduleDeductionList.add(deduction);
                    }
                }
                
                if (!allOutStandingDeductionList.isEmpty()) {
                    for (Deduction__c deduction : allOutStandingDeductionList) {
                        if (remainingIncome <= 0) break;
                        if (deduction.Pause__c || deduction.Balance_After_Payment__c <= 0) continue;
                        
                        Decimal amount = deduction.Balance_After_Payment__c;
                        if (amount > remainingIncome) amount = remainingIncome;
                        if (amount <= 0) continue;
                        
                        paymentsToInsert.add(new Deduction_Payment__c(
                            Deduction__c = deduction.Id,
                            Pay_Sheet__c = paysheet.Id,
                            Payment_Date__c = date.today(),
                            Payment_Amount__c = amount,
                            Method__c = 'Auto'
                        ));
                        
                        if (amount == deduction.Balance_After_Payment__c) {
                            deductionsToUpdate.add(new Deduction__c(
                                Id = deduction.Id,
                                Status__c = 'Cleared'
                            ));
                        }
                        totalDeducted += amount;
                        remainingIncome -= amount;
                    }
                } 
                
                else if (!scheduleDeductionList.isEmpty()) {                 
                    Decimal groupMinimum = scheduleDeductionList[0].Minimum_Amount_to_Recover__c;
                    if (groupMinimum == null) {
                        groupMinimum = 0;
                    }
                    
                    if (scheduleDeductionList[0].Repayment_Percentage__c != null){
                        Decimal recoverPercentAmount = ((paysheet.Total_Income__c * scheduleDeductionList[0].Repayment_Percentage__c) /100);
                        if(recoverPercentAmount < groupMinimum) {
                            groupMinimum = recoverPercentAmount;
                        }
                    } 
                    
                    if (groupMinimum > paysheet.Total_Income__c) {
                        groupMinimum = paysheet.Total_Income__c;
                    }
                    
                    for (Deduction__c deduction : scheduleDeductionList) {
                        if (groupMinimum <= 0) break;
                        
                        Decimal paymentAmt = deduction.Balance_After_Payment__c;
                        
                        if (paymentAmt > groupMinimum) {
                            paymentAmt = groupMinimum;
                        }
                        
                        if (paymentAmt > 0) {
                            paymentsToInsert.add(new Deduction_Payment__c(
                                Deduction__c = deduction.Id,
                                Pay_Sheet__c = paysheet.Id,
                                Payment_Date__c = date.today(),
                                Payment_Amount__c = paymentAmt,
                                Method__c = 'Auto'
                            ));
                            
                            if (paymentAmt == deduction.Balance_After_Payment__c) {                                    
                                deductionsToUpdate.add(new Deduction__c(
                                    Id = deduction.Id,
                                    Status__c = 'Cleared'
                                ));
                            }
                            
                            totalDeducted += paymentAmt;
                        }
                        
                        groupMinimum = groupMinimum - paymentAmt;
                    }                               
                }
                
                if (totalDeducted > 0) {
                    paysheet.Auto_Deduction__c = totalDeducted;
                    paySheetsToUpdate.add(paysheet);
                }
            }
            
            if (!paymentsToInsert.isEmpty()) {
                insert paymentsToInsert;
            }
            
            if (!deductionsToUpdate.isEmpty()) {
                update deductionsToUpdate;
            }
            
            if (!paySheetsToUpdate.isEmpty()) {
                update paySheetsToUpdate;
            }
            
        } catch (Exception e) {
            System.debug('ERROR in DeductionOutstandingBatch.execute: ' + e.getMessage());
        }
    }
    
    private static String generateMatchKey(Id driver, Id endUser, String depot, Id contractor) {
        return String.valueOf(driver) + '-' +
            String.valueOf(endUser) + '-' +
            String.valueOf(depot) + '-' +
            String.valueOf(contractor);
    }
    
    global void finish(Database.BatchableContext bc) {
        System.debug('DeductionOutstandingBatch finished.');
    }
    
    
}