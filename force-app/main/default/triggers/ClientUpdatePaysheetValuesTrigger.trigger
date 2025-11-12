trigger ClientUpdatePaysheetValuesTrigger on Pay_Sheet__c (before insert) {
    /*Set<Id> clientAccountIds = new Set<Id>();
    
    // Collect Client Account IDs
    for (Pay_Sheet__c paysheetVal : Trigger.new) {
        if (paysheetVal.Client_Account__c != null) {
            clientAccountIds.add(paysheetVal.Client_Account__c);
        }
    }
    
    // Query Client Accounts to get VAT Registered status
    Map<Id, Account> clientAccountsMap = new Map<Id, Account>(
        [SELECT Id, aedCn7__VAT_Registered__c, aed0n7__Company__c, aed0n7__Tax_Treatment__c , aedCn7__Client_VAT_Number__c
         FROM Account 
         WHERE Id IN :clientAccountIds 
         WITH SECURITY_ENFORCED]
    );
    
    system.debug('clientAccountsMap: '+clientAccountsMap);
    
    // Collect all unique company IDs and product IDs in advance
    Set<Id> companyIds = new Set<Id>();
    Set<Id> productIds = new Set<Id>();
    
    // Get the map of all fields once outside the loop
    Map<String, Schema.SObjectField> fieldMap = Pay_Sheet__c.SObjectType.getDescribe().fields.getMap();
    
    // Loop through the paysheet records to gather all relevant data
    for (Pay_Sheet__c paysheetVal : Trigger.new) {
        
        Account clientAccount = clientAccountsMap.get(paysheetVal.Client_Account__c);
        
        system.debug('clientAccount' + clientAccount);
        
        if (clientAccount != null && clientAccount.aedCn7__VAT_Registered__c == 'VAT Registered' && clientAccount.aedCn7__Client_VAT_Number__c != null) {
            companyIds.add(clientAccount.aed0n7__Company__c);
            system.debug('companyIds1: '+companyIds);
            
            // Add product IDs from each income and deduction field to the Set
            for (Integer i = 1; i <= 24; i++) {
                String incomeField = 'Income_' + i + '__c';
                String deductionField = 'Deduction_' + i + '__c';
                
                if (fieldMap.containsKey(incomeField)) {
                    if (paysheetVal.get(incomeField) != null) {
                        productIds.add((Id)paysheetVal.get(incomeField));
                        system.debug('productIds1: '+productIds);
                    }
                }
                
                if (fieldMap.containsKey(deductionField)) {
                    if (paysheetVal.get(deductionField) != null) {
                        productIds.add((Id)paysheetVal.get(deductionField));
                    }
                }
            }
        }
    }
    
    // Initialize an empty Map to hold Product IDs as keys and lists of Product Tax Treatments as values
    Map<Id, List<aed0n7__Product_Tax_Treatment__c>> productTaxTreatmentMapByProduct = new Map<Id, List<aed0n7__Product_Tax_Treatment__c>>();
    
    system.debug('companyIds: '+companyIds);
    system.debug('productIds: '+productIds);    
    
    // Query the Product Tax Treatment records
    List<aed0n7__Product_Tax_Treatment__c> taxTreatments = [
        SELECT aed0n7__VAT_Code__c, aed0n7__Product__c, aed0n7__Tax_Treatment__c 
        FROM aed0n7__Product_Tax_Treatment__c
        WHERE aed0n7__Company__c IN :companyIds
        AND aed0n7__Product__c IN :productIds
    ];
    
    system.debug('taxTreatments: '+taxTreatments);
    
    // Iterate over the query results and populate the map
    for (aed0n7__Product_Tax_Treatment__c taxTreatment : taxTreatments) {
        // Get the product ID
        Id productId = taxTreatment.aed0n7__Product__c;
        
        // If the product is already in the map, add this tax treatment to its list
        if (!productTaxTreatmentMapByProduct.containsKey(productId)) {
            productTaxTreatmentMapByProduct.put(productId, new List<aed0n7__Product_Tax_Treatment__c>());
        }
        
        // Add the current tax treatment to the list for this product
        productTaxTreatmentMapByProduct.get(productId).add(taxTreatment);
    }
    
    // Collect all VAT Code IDs for query
    Set<Id> vatCodeIds = new Set<Id>();
    for (List<aed0n7__Product_Tax_Treatment__c> taxTreatments : productTaxTreatmentMapByProduct.values()) {
        for (aed0n7__Product_Tax_Treatment__c taxTreatment : taxTreatments) {
            if (taxTreatment.aed0n7__VAT_Code__c != null) {
                vatCodeIds.add(taxTreatment.aed0n7__VAT_Code__c);
            }
        }
    }
    
    // Query the VAT records using the VAT Code IDs
    List<aed0n7__VAT__c> vatRecords = [
        SELECT Id, aed0n7__Rate__c 
        FROM aed0n7__VAT__c 
        WHERE Id IN :vatCodeIds
    ];
    
    // Create a map for VAT rate lookups by VAT Code ID
    Map<Id, Decimal> vatRateMap = new Map<Id, Decimal>();
    for (aed0n7__VAT__c vatRecord : vatRecords) {
        vatRateMap.put(vatRecord.Id, vatRecord.aed0n7__Rate__c);
    }
        
    // Now process the paysheet records and calculate VAT
    for (Pay_Sheet__c paysheetVal : Trigger.new) {
        Account clientAccount = clientAccountsMap.get(paysheetVal.Client_Account__c);
        
        if (clientAccount != null && clientAccount.aedCn7__VAT_Registered__c == 'VAT Registered' && clientAccount.aedCn7__Client_VAT_Number__c != null) {
            for (Integer i = 1; i <= 24; i++) {
                String incomeField = 'Income_' + i + '__c';
                String incomeNetAmountField = 'Income_' + i + '_Net_Amount__c';
                String incomeVatField = 'Income_' + i + '_VAT__c';
                String deductionField = 'Deduction_' + i + '__c';
                String deductionNetAmountField = 'Deduction_' + i + '_Net_Amount__c';
                String deductionVatField = 'Deduction_' + i + '_VAT__c';
                
                // Calculate VAT for income fields
                if (fieldMap.containsKey(incomeField) && fieldMap.containsKey(incomeNetAmountField) && fieldMap.containsKey(incomeVatField)) {
                    if (paysheetVal.get(incomeField) != null) {
                        Id productId = (Id)paysheetVal.get(incomeField);
                        
                        List<aed0n7__Product_Tax_Treatment__c> taxTreatments = productTaxTreatmentMapByProduct.get(productId);
                        if (taxTreatments != null) {
                            Decimal totalIncomeVat = 0;
                            for (aed0n7__Product_Tax_Treatment__c taxTreatment : taxTreatments) {
                                if (taxTreatment.aed0n7__VAT_Code__c != null) {
                                    Id vatCodeId = taxTreatment.aed0n7__VAT_Code__c;
                                    Decimal taxRate = vatRateMap.get(vatCodeId);
                                    if (taxRate != null) {
                                        Decimal netAmount = (Decimal)paysheetVal.get(incomeNetAmountField);
                                        totalIncomeVat += (netAmount * taxRate) / 100;
                                    }
                                }
                            }
                            paysheetVal.put(incomeVatField, totalIncomeVat);  
                        }
                    }
                }
                
                // Calculate VAT for deduction fields
                if (fieldMap.containsKey(deductionField) && fieldMap.containsKey(deductionNetAmountField) && fieldMap.containsKey(deductionVatField)) {
                    if (paysheetVal.get(deductionField) != null) {
                        Id productId = (Id)paysheetVal.get(deductionField);
                        
                        List<aed0n7__Product_Tax_Treatment__c> taxTreatments = productTaxTreatmentMapByProduct.get(productId);
                        if (taxTreatments != null) {
                            Decimal totalDeductionVat = 0;
                            for (aed0n7__Product_Tax_Treatment__c taxTreatment : taxTreatments) {
                                if (taxTreatment.aed0n7__VAT_Code__c != null) {
                                    Id vatCodeId = taxTreatment.aed0n7__VAT_Code__c;
                                    Decimal taxRate = vatRateMap.get(vatCodeId);
                                    if (taxRate != null) {
                                        Decimal netAmount = (Decimal)paysheetVal.get(deductionNetAmountField);
                                        totalDeductionVat += (netAmount * taxRate) / 100;
                                    }
                                }
                            }
                            paysheetVal.put(deductionVatField, totalDeductionVat);  
                        }
                    }
                }
            }
        }
        else {
            paysheetVal.Income_1_VAT__c = 0;
            paysheetVal.Income_2_VAT__c = 0;
            paysheetVal.Income_3_VAT__c = 0;
            paysheetVal.Income_4_VAT__c = 0;
            paysheetVal.Income_5_VAT__c = 0;
            paysheetVal.Income_6_VAT__c = 0;
            paysheetVal.Income_7_VAT__c = 0;
            paysheetVal.Income_8_VAT__c = 0;
            paysheetVal.Income_9_VAT__c = 0;
            paysheetVal.Income_10_VAT__c = 0;
            paysheetVal.Income_11_VAT__c = 0;
            paysheetVal.Income_12_VAT__c = 0;
            paysheetVal.Income_13_VAT__c = 0;
            paysheetVal.Income_14_VAT__c = 0;
            paysheetVal.Income_15_VAT__c = 0;
            paysheetVal.Income_16_VAT__c = 0;
            paysheetVal.Income_17_VAT__c = 0;
            paysheetVal.Income_18_VAT__c = 0;
            paysheetVal.Income_19_VAT__c = 0;
            paysheetVal.Income_20_VAT__c = 0;
            paysheetVal.Income_21_VAT__c = 0;
            paysheetVal.Income_22_VAT__c = 0;
            paysheetVal.Income_23_VAT__c = 0;
            paysheetVal.Income_24_VAT__c = 0;
            paysheetVal.Deduction_1_VAT__c = 0;
            paysheetVal.Deduction_2_VAT__c = 0;
            paysheetVal.Deduction_3_VAT__c = 0;
            paysheetVal.Deduction_4_VAT__c = 0;
            paysheetVal.Deduction_5_VAT__c = 0;
            paysheetVal.Deduction_6_VAT__c = 0;
            paysheetVal.Deduction_7_VAT__c = 0;
            paysheetVal.Deduction_8_VAT__c = 0;
            paysheetVal.Deduction_9_VAT__c = 0;
            paysheetVal.Deduction_10_VAT__c = 0;
            paysheetVal.Deduction_11_VAT__c = 0;
            paysheetVal.Deduction_12_VAT__c = 0;
        }
    }*/
     
}