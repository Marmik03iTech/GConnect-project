public class DeductionCalculation {
    
    public Boolean RecordcreateSuccess {get;set;}
    private Set<Id> paySheetIdsSet = new Set<Id>();
    public String errorMessage {get;set;}
    public String alreadyProcessMessage {get;set;}

    public class DeductionSlot {
        public Id productId;
        public Decimal priceExVat;
        public Decimal vatAmount;
        public Decimal quantity;
        
        public DeductionSlot(Id pid, Decimal price, Decimal vat, Decimal qty) {
            productId = pid;
            priceExVat = price;
            vatAmount = vat;
            quantity = qty;
        }
    }
    
    public DeductionCalculation(ApexPages.StandardSetController stdSetController) {
        List<Pay_Sheet__c> selectedRecords = (List<Pay_Sheet__c>)stdSetController.getSelected();
        
        if (selectedRecords != null) {
            for (Pay_Sheet__c ps : selectedRecords) {
                paySheetIdsSet.add(ps.Id);
            }
        }   
    }
    
    public PageReference runOutstandingBatch() {
        
        RecordcreateSuccess = true;
        Set<Id> alreadyProccesePaySheetIds = new Set<Id>();
    	 Boolean hasEmptySlotError = false;
        
        if (!paySheetIdsSet.isEmpty()) {
              
              List<Pay_Sheet__c> paySheetRecordList = [
                SELECT Id, Name,Client_Account__c, End_User__c, Depot_Code__c,
                       Main_Contractor__c, Auto_Deduction__c, Net_Pay_Before_Fees__c,
                       Auto_Deduction_Processed__c,
                       Deduction_1__c, Deduction_2__c, Deduction_3__c, Deduction_4__c,
                       Deduction_5__c, Deduction_6__c, Deduction_7__c, Deduction_8__c,
                       Deduction_9__c, Deduction_10__c, Deduction_11__c, Deduction_12__c                       
                FROM Pay_Sheet__c
                WHERE Id IN :paySheetIdsSet
                AND Auto_Deduction_Processed__c = false
            ];
            
            alreadyProccesePaySheetIds = new set<Id> (paySheetIdsSet);
            
            try {
                Set<Id> clientAccountIds = new Set<Id>();
                Set<Id> endUserIds = new Set<Id>();
                Set<String> depotCodes = new Set<String>();
                Set<Id> contractorIds = new Set<Id>();
                
                for (Pay_Sheet__c paysheet : paySheetRecordList) {
                    
                    if (paysheet.Client_Account__c != null) clientAccountIds.add(paysheet.Client_Account__c);
                    if (paysheet.End_User__c != null) endUserIds.add(paysheet.End_User__c);
                    if (paysheet.Depot_Code__c != null) depotCodes.add(paysheet.Depot_Code__c);
                    if (paysheet.Main_Contractor__c != null) contractorIds.add(paysheet.Main_Contractor__c);
                }
                
                if (paySheetRecordList.isEmpty() || (clientAccountIds.isEmpty() && endUserIds.isEmpty() && depotCodes.isEmpty() && contractorIds.isEmpty())) {
                    if (alreadyProccesePaySheetIds.size() > 0 ) {
                        alreadyProcessMessage = 'Some paysheets have already been processed and will be skipped';
                        if (alreadyProccesePaySheetIds.size() ==  paySheetIdsSet.size()) {
                            alreadyProcessMessage = 'All paysheets have already been processed';
                            RecordcreateSuccess = false;
                        }
                    }
                    return null;
                }
                
                List<Deduction__c> allDeductions = [
                    SELECT Id, Driver__c, End_User__c, Depot__c, DSP__c, Status__c, Pause__c,
                    Deduct_All_Outstanding__c, Balance_After_Payment__c,Balance_After_Payment_Allocated__c,
                    Repayment_Percentage__c, Minimum_Amount_to_Recover__c, CreatedDate,VAT__c,Deduction_Type__c
                    FROM Deduction__c
                    WHERE Status__c = 'Active'
                    AND Balance_After_Payment_Allocated__c  > 0
                    AND Pause__c = false
                    AND Driver__c IN :clientAccountIds
                    AND End_User__c IN :endUserIds
                    //AND Depot__c IN :depotCodes
                    AND DSP__c IN :contractorIds
                    ORDER BY CreatedDate ASC
                ];
                
                Set<String> deductionTypesNeeded = new Set<String>();
                for (Deduction__c ded : allDeductions) {
                    if (String.isNotBlank(ded.Deduction_Type__c)) {
                        deductionTypesNeeded.add(ded.Deduction_Type__c);
                    }
                }
                
                Map<String, Id> productNameToId = new Map<String, Id>();
                if (!deductionTypesNeeded.isEmpty()) {

                    Set<String> lowerCaseNeeded = new Set<String>();
                    for (String dt : deductionTypesNeeded) {
                        if (dt != null) lowerCaseNeeded.add(dt.toLowerCase());
                    }

                    for (Product2 product : [
                        SELECT Id, Name
                        FROM Product2
                        WHERE Name != null
                    ]) {
                        if (lowerCaseNeeded.contains(product.Name.toLowerCase())) {
                            productNameToId.put(product.Name.toLowerCase(), product.Id);
                        }
                    }

                }

                Set<String> missingProducts = new Set<String>();
                for (String typeName : deductionTypesNeeded) {
                    if (!productNameToId.containsKey(typeName!= null ? typeName.toLowerCase() : null)) {
                        missingProducts.add(typeName);
                    }
                }
                
                if (!missingProducts.isEmpty()) {
                    errorMessage = 'Missing Products for Deduction Types: ' + String.join(new List<String>(missingProducts), ', ') +
                        '. Please create these Product records before running deduction.';
                    RecordcreateSuccess = false;
                    alreadyProcessMessage = null;
                   // return null;
                }
                
                Map<String, List<Deduction__c>> matchMap = new Map<String, List<Deduction__c>>();
                for (Deduction__c ded : allDeductions) {
                    String key = generateMatchKey(ded.Driver__c, ded.End_User__c, ded.DSP__c);
                    if (!matchMap.containsKey(key)) matchMap.put(key, new List<Deduction__c>());
                    matchMap.get(key).add(ded);
                }
                
                List<Deduction_Payment__c> paymentsToInsert = new List<Deduction_Payment__c>();
               // List<Deduction__c> deductionsToUpdate = new List<Deduction__c>();
                List<Pay_Sheet__c> paySheetsToUpdate = new List<Pay_Sheet__c>();
                
                
                for (Pay_Sheet__c paysheet : paySheetRecordList) {
                    if (paysheet.Net_Pay_Before_Fees__c == null || paysheet.Net_Pay_Before_Fees__c <= 0) continue;
                    // Check for empty deduction slots before processing
                    Boolean hasEmptySlot = false;
                    for (Integer i = 1; i <= 12; i++) {
                        if (paysheet.get('Deduction_' + i + '__c') == null) {
                            hasEmptySlot = true;
                            break;
                        }
                    }
                    if (!hasEmptySlot) {
                        errorMessage = 'No empty deduction slots available for Pay Sheet ' + paysheet.Name + '. Please clear a deduction slot and try again.';
                        RecordcreateSuccess = false;
                        alreadyProcessMessage = null;
                        hasEmptySlotError = true;
                        continue;
                    }
                    
                    String key = generateMatchKey(paysheet.Client_Account__c, paysheet.End_User__c, paysheet.Main_Contractor__c);
                    List<Deduction__c> matched = matchMap.get(key);
                    
                    //if (matched == null || matched.isEmpty()) continue;
                    if (matched == null || matched.isEmpty()) {                       
                        paysheet.Auto_Deduction__c = 0;
                        paysheet.Auto_Deduction_Processed__c = true;  
                        paySheetsToUpdate.add(paysheet); 
                        alreadyProccesePaySheetIds.remove(paysheet.Id); 
                        continue; 
                    }
                    
                    Decimal remainingIncome = paysheet.Net_Pay_Before_Fees__c;
                    Decimal totalDeducted = 0;
                    Decimal totalPriceExVat = 0;
                    Decimal totalVatAmount = 0;
                  
                    List<DeductionSlot> deductionSlots = new List<DeductionSlot>();
                    List<DeductionSlot> slotsToInsert = new List<DeductionSlot>();

                    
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
                            if (deduction.Pause__c || deduction.Balance_After_Payment_Allocated__c <= 0) continue;
                            
                            Decimal amount = deduction.Balance_After_Payment_Allocated__c;
                            if (amount > remainingIncome) amount = remainingIncome;
                            if (amount <= 0) continue;
                            // Product check
                            Id productId = productNameToId.get(deduction.Deduction_Type__c!= null ? deduction.Deduction_Type__c.toLowerCase() : null);
                           if (productId == null) {
                                continue;  
                            }
                            
                            paymentsToInsert.add(new Deduction_Payment__c(
                                Deduction__c = deduction.Id,
                                Pay_Sheet__c = paysheet.Id,
                                Payment_Date__c = date.today(),
                                Payment_Amount__c = amount,
                                Method__c = 'Auto'
                            ));
                             // VAT CALCULATION                           	
                            Decimal vatPercent = (deduction.VAT__c == null ? 0 : deduction.VAT__c);
                            Decimal priceExVat = amount / (1 + (vatPercent / 100));
                            priceExVat = priceExVat.setScale(2);
                            Decimal vatAmount = amount - priceExVat;
                            vatAmount = vatAmount.setScale(2); 
                            totalPriceExVat += priceExVat;
                            totalVatAmount += vatAmount;
                            
                            deductionSlots.add(new DeductionSlot(productId, priceExVat, vatAmount, 1));
                            totalPriceExVat += amount;
                            
   
                            // if (amount == deduction.Balance_After_Payment__c) {
                            //     deductionsToUpdate.add(new Deduction__c(
                            //         Id = deduction.Id,
                            //         Status__c = 'Cleared'
                            //     ));
                            // }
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
                            Decimal recoverPercentAmount = ((paysheet.Net_Pay_Before_Fees__c * scheduleDeductionList[0].Repayment_Percentage__c) /100);
                            if(recoverPercentAmount > groupMinimum) {
                                groupMinimum = recoverPercentAmount;
                            }
                        } 
                        
                        if (groupMinimum > paysheet.Net_Pay_Before_Fees__c) {
                            groupMinimum = paysheet.Net_Pay_Before_Fees__c;
                        }
                        
                        for (Deduction__c deduction : scheduleDeductionList) {
                            if (groupMinimum <= 0) break;
                            
                            Decimal paymentAmt = deduction.Balance_After_Payment_Allocated__c;
                            
                            if (paymentAmt > groupMinimum) {
                                paymentAmt = groupMinimum;
                            }
                            
                            if (paymentAmt > 0) {
                                Id productId = productNameToId.get(deduction.Deduction_Type__c!= null ? deduction.Deduction_Type__c.toLowerCase() : null);
                                if (productId == null) {
                                    continue; 
                                }
                                paymentsToInsert.add(new Deduction_Payment__c(
                                    Deduction__c = deduction.Id,
                                    Pay_Sheet__c = paysheet.Id,
                                    Payment_Date__c = date.today(),
                                    Payment_Amount__c = paymentAmt,
                                    Method__c = 'Auto'
                                ));
                                 // VAT CALCULATION                      
                                Decimal vatPercent = (deduction.VAT__c == null ? 0 : deduction.VAT__c);
                                Decimal priceExVat = paymentAmt / (1 + (vatPercent / 100));
                                priceExVat = priceExVat.setScale(2);
                                Decimal vatAmount = paymentAmt - priceExVat;
                                vatAmount = vatAmount.setScale(2);
                                
                                totalPriceExVat += priceExVat;
                                totalVatAmount += vatAmount;
                                deductionSlots.add(new DeductionSlot(productId, priceExVat, vatAmount, 1));     
                                totalPriceExVat += paymentAmt;
                                
                                // if (paymentAmt == deduction.Balance_After_Payment__c) {                                    
                                //     deductionsToUpdate.add(new Deduction__c(
                                //         Id = deduction.Id,
                                //         Status__c = 'Cleared'
                                //     ));
                                // }
                                
                                totalDeducted += paymentAmt;
                            }
                            
                            groupMinimum = groupMinimum - paymentAmt;
                        }                               
                    }
                    
                    paysheet.Auto_Deduction__c = totalDeducted;
                    paysheet.Auto_Deduction_Processed__c = true;
                    paySheetsToUpdate.add(paysheet);
                    alreadyProccesePaySheetIds.remove(paysheet.Id);
                    if (!deductionSlots.isEmpty()) {
                        assignDeductionSlots(paysheet, deductionSlots);
                    }
                }
                
                if (!paymentsToInsert.isEmpty()) {
                    insert paymentsToInsert;
                }
                
                // if (!deductionsToUpdate.isEmpty()) {
                //     update deductionsToUpdate;
                // }
                
                if (!paySheetsToUpdate.isEmpty()) {
                    update paySheetsToUpdate;   
                }
                
            } catch (Exception e) {
                System.debug('ERROR in DeductionOutstandingBatch.execute: ' + e.getMessage());
                errorMessage =  e.getMessage();
                RecordcreateSuccess = false;
                return null;
            }
        } 
        
        if (!hasEmptySlotError && alreadyProccesePaySheetIds.size() > 0 ) {
            alreadyProcessMessage = 'Some paysheets have already been processed and will be skipped';
            if (alreadyProccesePaySheetIds.size() ==  paySheetIdsSet.size()) {
                alreadyProcessMessage = 'All paysheets have already been processed';
                RecordcreateSuccess = false;
            }
        }
        return null;
    }
    
    private static String generateMatchKey(Id driver, Id endUser, Id contractor) {
        return String.valueOf(driver) + '-' +
            String.valueOf(endUser) + '-' +
            String.valueOf(contractor);
    }
    private void assignDeductionSlots(Pay_Sheet__c paysheet, List<DeductionSlot> deductionSlots) {
        List<Integer> emptySlots = new List<Integer>();
        for (Integer j = 1; j <= 12; j++) {
            String field = 'Deduction_' + j + '__c';
            if (paysheet.get(field) == null) {
                emptySlots.add(j);
            }
        }

        Integer index = 0;
        for (DeductionSlot slot : deductionSlots) {
            if (index >= emptySlots.size()) break;
            Integer slotNumber = emptySlots[index];
            paysheet.put('Deduction_' + slotNumber + '__c', slot.productId);
            paysheet.put('Deduction_' + slotNumber + '_Price__c', slot.priceExVat);
            paysheet.put('Deduction_' + slotNumber + '_Net_Amount__c', slot.priceExVat);
            paysheet.put('Deduction_' + slotNumber + '_VAT__c', slot.vatAmount);
            paysheet.put('Deduction_' + slotNumber + '_Quantity__c', slot.quantity);
            index++;
        }
    }   
}