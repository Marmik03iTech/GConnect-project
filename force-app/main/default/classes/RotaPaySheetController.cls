public without sharing class RotaPaySheetController {
    	
    
    
    @AuraEnabled
    public static String getRotaAssignments(
        Date startWeek,
        Date endWeek,
        String endUser,
        String depot,
        String dsp
    ) {
        List<Map<String, Object>> results = new List<Map<String, Object>>();
        
        // --- VAN RATE TRACKING HELPERS ---
        // Set<String> driverDateVanRateApplied = new Set<String>(); // Track driver + date combo to avoid duplicate same-day van rate
        // Map<Id, Decimal> driverVanRateTotals = new Map<Id, Decimal>(); // Track total van rate per driver
        // Decimal vanRateValue = 0; // Store van rate for current Main Contractor + End User
    
        // 1. Query Rota Assignments
        List<Rota_Assignment__c> rotaList = [
            SELECT Id, Week_Start_Date__c, Week_End_Date__c, End_User__c, Depot__c, DSP__c,
                Driver__c, Driver__r.Name, Driver__r.Role__c, Device_Number__c, Date__c,
                Vehicle__r.Name, FuelCardLast4__c, RouteHour__r.Name, RouteHour__r.Hours__c, Vehicle__r.Fleet_Status__c,
                Driver__r.aedCn7__VAT_Registered__c, Driver__r.aedCn7__Client_VAT_Number__c
            FROM Rota_Assignment__c
            WHERE Week_Start_Date__c = :startWeek
            AND Week_End_Date__c     = :endWeek
            AND End_User__c          = :endUser
            AND Depot__c             = :depot
            AND DSP__c               = :dsp
            AND Status__c            = 'Confirmed'
            //AND Vehicle__r.Fleet_Status__c = 'Available'
            AND (
                (Vehicle__c != null AND Vehicle__r.Fleet_Status__c = 'Available')
                OR Vehicle__c = null
            )
        ];
        
        // --- Rota Product Config ---
        Map<Id, Rota_Product_Config__c> productWiseRotaConfig = new Map<Id, Rota_Product_Config__c>();
        List<Id> vanRentalChargeProducts = new List<Id>();
        for (Rota_Product_Config__c rotaProductConfig : [
            SELECT Product__c, Product__r.Name, Main_Product__c, Rate__c, Van_Rental_Charged__c   
            FROM Rota_Product_Config__c 
            WHERE Main_Contractor__c = :dsp
            ORDER BY Product__r.Name
        ]) {
            productWiseRotaConfig.put(rotaProductConfig.Product__c, rotaProductConfig);
            if (rotaProductConfig.Van_Rental_Charged__c) {
                vanRentalChargeProducts.add(rotaProductConfig.Product__c);
            }
        }
    
        // --- GET VAN RATE for Main Contractor + End User ---
        Map<String,Decimal> vanRentRateMap = getVanRateMap(dsp);
        String vanRateKey = dsp + '_' + endUser;
        Decimal vanRate = vanRentRateMap.containsKey(vanRateKey) ? vanRentRateMap.get(vanRateKey) : 0;
    
        Map<Id, Integer> driverCountMap = new Map<Id, Integer>();
        List<AggregateResult> groupedResults = [
                SELECT Driver__c, COUNT_DISTINCT(Date__c) totalDays
                FROM Rota_Assignment__c
                WHERE Week_Start_Date__c = :startWeek
                AND Week_End_Date__c     = :endWeek
                AND End_User__c          = :endUser
                AND Depot__c             = :depot
                AND DSP__c               = :dsp
                AND Status__c            = 'Confirmed'
                //AND Vehicle__r.Fleet_Status__c = 'Available'
                AND (
                    (Vehicle__c != null AND Vehicle__r.Fleet_Status__c = 'Available')
                    OR Vehicle__c = null
                )
                AND RouteHour__c = :vanRentalChargeProducts
                GROUP BY Driver__c
            ];
        
        for (AggregateResult ar : groupedResults) {
            Id driverId = (Id) ar.get('Driver__c');
            Integer dayCount = (Integer) ar.get('totalDays');
            driverCountMap.put(driverId, dayCount);
        }
        System.debug('vanRate-->'+ vanRate);
        System.debug('driverCountMap-->'+ driverCountMap);
    
        // List<MainContractorEndUserAssociation__c> assocList = [
        //     SELECT Id, Main_Contractor__c, End_User__c, Van_Rate__c
        //     FROM MainContractorEndUserAssociation__c
        //     WHERE Main_Contractor__c = :dsp
        //     AND End_User__c = :endUser
        //     LIMIT 1
        // ];
        // if (!assocList.isEmpty() && assocList[0].Van_Rate__c != null) {
        //     vanRateValue = assocList[0].Van_Rate__c;
        // }
    
        // --- Collect driver IDs and roles ---
        Set<Id> driverIds = new Set<Id>();
        Set<String> roleNames = new Set<String>();
        Map<Id, String> driverRoleMap = new Map<Id, String>();
        
        for (Rota_Assignment__c rota : rotaList) {
            if (rota.Driver__c != null) {
                driverIds.add(rota.Driver__c);
                if (rota.Driver__r != null && String.isNotBlank(rota.Driver__r.Role__c)) {
                    roleNames.add(rota.Driver__r.Role__c);
                    driverRoleMap.put(rota.Driver__c, rota.Driver__r.Role__c);
                }
            }
        }
    
        
    
        // --- Payment Adjustments ---
        List<ROTA_Payment_Adjustment__c> additionalPayment = [
            SELECT Driver__c, Driver__r.Name, Amount__c, Type__c
            FROM ROTA_Payment_Adjustment__c
            WHERE Start_Date__c = :startWeek
            AND End_Date__c     = :endWeek
            AND Main_Contractor__c = :dsp
            AND End_User__c = :endUser
            AND Depot__c = :depot
            AND Paid__c != true
        ];
        
        Map<Id, Decimal> paymentMap = new Map<Id, Decimal>();
        Map<Id, Decimal> deductionMap = new Map<Id, Decimal>();
        Map<Id, String> driverNameMap = new Map<Id, String>();
        
        for (ROTA_Payment_Adjustment__c rotapayment : additionalPayment) {
            if (rotapayment.Driver__c != null) {
                driverNameMap.put(rotapayment.Driver__c, rotapayment.Driver__r != null ? rotapayment.Driver__r.Name : 'Unknown Driver');
                if (rotapayment.Type__c == 'Additional Payment') {
                    paymentMap.put(rotapayment.Driver__c,
                        (paymentMap.containsKey(rotapayment.Driver__c) ? paymentMap.get(rotapayment.Driver__c) : 0) + rotapayment.Amount__c);
                } else if (rotapayment.Type__c == 'Additional Deduction') {
                    deductionMap.put(rotapayment.Driver__c,
                        (deductionMap.containsKey(rotapayment.Driver__c) ? deductionMap.get(rotapayment.Driver__c) : 0) + rotapayment.Amount__c);
                }
            }
        }
    
        // --- Associate + Role Rates ---
        Map<Id, Decimal> associateRateMap = new Map<Id, Decimal>();
        if (!driverIds.isEmpty()) {
            for (Associate__c associate : [
                SELECT Account__c, Application__r.Driver_Rate__c
                FROM Associate__c
                WHERE End_User__c = :endUser
                AND Depot__c = :depot
                AND Account__c IN :driverIds
            ]) {
                if (associate.Application__r != null && associate.Application__r.Driver_Rate__c != null) {
                    associateRateMap.put(associate.Account__c, associate.Application__r.Driver_Rate__c);
                }
            }
        }
    
        Map<Id, Account> driverWiseAccountDetail = new Map<Id, Account>();
        if (!driverIds.isEmpty()) {
            for (Account acc : [
                SELECT Id, aedCn7__VAT_Registered__c, aedCn7__Client_VAT_Number__c
                FROM Account
                WHERE Id IN :driverIds
            ]) {
                driverWiseAccountDetail.put(acc.Id, acc);
            }
        }
    
        Map<String, Decimal> roleRateMap = new Map<String, Decimal>();
        if (!roleNames.isEmpty()) {
            for (Role__c roleRec : [
                SELECT Role_Name__c, Rate__c, Main_Contractor__c 
                FROM Role__c
                WHERE Role_Name__c IN :roleNames
                AND Main_Contractor__c = :dsp
            ]) {
                if (roleRec.Rate__c != null) roleRateMap.put(roleRec.Role_Name__c, roleRec.Rate__c);
            }
        }
    
        // --- Build response ---
        for (Rota_Assignment__c rota : rotaList) {
            Map<String, Object> wrap = new Map<String, Object>();
            wrap.put('driverId', rota.Driver__c);
            wrap.put('driverName', rota.Driver__r != null ? rota.Driver__r.Name : '');
            wrap.put('assignmentDate', rota.Date__c);
            wrap.put('vehicle', rota.Vehicle__r != null ? rota.Vehicle__r.Name : '');
            wrap.put('fuelCard', rota.FuelCardLast4__c != null ? rota.FuelCardLast4__c :'-');
            wrap.put('deviceNumber', rota.Device_Number__c != null ? rota.Device_Number__c :'-');
            wrap.put('routeHours', rota.RouteHour__r != null ? rota.RouteHour__r.Name : '-');
            wrap.put('hours', rota.RouteHour__r != null ? rota.RouteHour__r.Hours__c : 0);
            wrap.put('vat', 0);
    
            Decimal rateValue = null;
            if (rota.Driver__c != null && associateRateMap.containsKey(rota.Driver__c)) {
                rateValue = associateRateMap.get(rota.Driver__c);
            }
    
            // --- Use role rate if no associate rate ---
            if (rateValue == null && rota.Driver__c != null && driverRoleMap.containsKey(rota.Driver__c)) {
                String roleName = driverRoleMap.get(rota.Driver__c);
                if (roleRateMap.containsKey(roleName)) {
                    rateValue = roleRateMap.get(roleName);
                }
            }
    
            // --- Use product config rate if defined ---
            if (productWiseRotaConfig.containsKey(rota.RouteHour__c)) {
                Rota_Product_Config__c RotaConfig = productWiseRotaConfig.get(rota.RouteHour__c);
                if (!RotaConfig.Main_Product__c) {
                    rateValue = RotaConfig.Rate__c;
                }
            }
    
            wrap.put('rate', rateValue != null ? rateValue : 0);
    
            // --- VAT ---
            if (rota.Driver__r != null && rota.Driver__r.aedCn7__VAT_Registered__c == 'VAT Registered' 
                && rota.Driver__r.aedCn7__Client_VAT_Number__c != null) {
                wrap.put('vat', (rateValue != null ? rateValue : 0) * 0.20);
            }
    
            Decimal paymentVal = (rota.Driver__c != null && paymentMap.containsKey(rota.Driver__c)) ? paymentMap.get(rota.Driver__c) : 0;
            Decimal deductionVal = (rota.Driver__c != null && deductionMap.containsKey(rota.Driver__c)) ? deductionMap.get(rota.Driver__c) : 0;
    
            wrap.put('additionalPayment', paymentVal);
            wrap.put('additionalPaymentVat', 0);
            if (rota.Driver__r != null && rota.Driver__r.aedCn7__VAT_Registered__c == 'VAT Registered' 
                && rota.Driver__r.aedCn7__Client_VAT_Number__c != null) {
                wrap.put('additionalPaymentVat', paymentVal * 0.20);
            }
            wrap.put('additionalDeduction', deductionVal);
    
            Decimal grossValue = (rateValue != null ? rateValue : 0);
            Decimal netTotal = grossValue + paymentVal - deductionVal;
    
           wrap.put('vanRate', ((driverCountMap.containsKey(rota.Driver__c)? driverCountMap.get(rota.Driver__c) : 0) * vanRate));
            wrap.put('gross', grossValue.setScale(2));
            wrap.put('net', netTotal.setScale(2));
    
            results.add(wrap);
        }
    
        // --- Add adjustment-only drivers ---
        // for (Id driverId : driverNameMap.keySet()) {
        //     Boolean alreadyAdded = false;
        //     for (Map<String, Object> wrap : results) {
        //         if ((Id)wrap.get('driverId') == driverId) {
        //             alreadyAdded = true;
        //             break;
        //         }
        //     }
        //     if (!alreadyAdded) {
        //         Decimal payment = paymentMap.containsKey(driverId) ? paymentMap.get(driverId) : 0;
        //         Decimal deduction = deductionMap.containsKey(driverId) ? deductionMap.get(driverId) : 0;
        //         Decimal netTotal = payment - deduction;
                
        //         Map<String, Object> adjWrap = new Map<String, Object>();
        //         adjWrap.put('driverId', driverId);
        //         adjWrap.put('driverName', driverNameMap.get(driverId));
        //         adjWrap.put('rate', 0);
        //         adjWrap.put('gross', 0);
        //         adjWrap.put('additionalPayment', payment);
        //         adjWrap.put('additionalPaymentVat', 0);
    
        //         Account accDetail = driverWiseAccountDetail.get(driverId);
        //         if (accDetail != null && accDetail.aedCn7__VAT_Registered__c == 'VAT Registered' 
        //             && accDetail.aedCn7__Client_VAT_Number__c != null) {
        //             adjWrap.put('additionalPaymentVat', payment * 0.20);
        //         }
    
        //         adjWrap.put('additionalDeduction', deduction);
        //         adjWrap.put('net', netTotal.setScale(2));
        //         adjWrap.put('vanRate', ((driverCountMap.containsKey(driverId)? driverCountMap.get(driverId) : 0) * vanRate));
    
        //         results.add(adjWrap);
        //     }
        // }
        // 5. Add standalone adjustment-only drivers (no rota rows)
        for (Id driverId : driverNameMap.keySet()) {
            Boolean alreadyAdded = false;
            for (Map<String, Object> wrap : results) {
                if ((Id)wrap.get('driverId') == driverId) {
                    alreadyAdded = true;
                    break;
                }
            }

            if (!alreadyAdded) {
                Decimal payment = paymentMap.containsKey(driverId) ? paymentMap.get(driverId) : 0;
                Decimal deduction = deductionMap.containsKey(driverId) ? deductionMap.get(driverId) : 0;
                Decimal grossValue = 0;
                Decimal vatValue = 0;
                Decimal additionalPaymentVat = 0;
                Decimal vanRateValue = 0;

                Account accDetail = driverWiseAccountDetail.get(driverId);
                Boolean isVatRegistered = (
                    accDetail != null && 
                    accDetail.aedCn7__VAT_Registered__c == 'VAT Registered' && 
                    accDetail.aedCn7__Client_VAT_Number__c != null
                );

                if (isVatRegistered) {
                    // Apply 20% VAT on additional payments 
                    additionalPaymentVat = payment * 0.20;
                    vatValue = additionalPaymentVat; 
                }

                // Calculate van rate 
                if (driverCountMap.containsKey(driverId)) {
                    vanRateValue = driverCountMap.get(driverId) * vanRate;
                }

                //Decimal netTotal = (grossValue + payment + vatValue) - (deduction + vanRateValue);
                Decimal netTotal = (grossValue + payment ) - (deduction + vanRateValue);

                Map<String, Object> adjWrap = new Map<String, Object>();
                adjWrap.put('driverId', driverId);
                adjWrap.put('driverName', driverNameMap.get(driverId));
                adjWrap.put('rate', 0);
                adjWrap.put('gross', grossValue.setScale(2));
                adjWrap.put('vat', vatValue.setScale(2)); 
                adjWrap.put('additionalPayment', payment.setScale(2));
                adjWrap.put('additionalPaymentVat', additionalPaymentVat.setScale(2));
                adjWrap.put('additionalDeduction', deduction.setScale(2));
                adjWrap.put('vanRate', vanRateValue.setScale(2));
                adjWrap.put('net', netTotal.setScale(2));

                results.add(adjWrap);
            }
        }
        return JSON.serialize(results);
    }






    
    // Validate User Pin --------------------------------------------------------------------------------//
    @AuraEnabled
    public static Boolean validateUserPin(Id userId, String pin) {
        try {
            if (String.isBlank(pin)) {
                return false;
            }
            User userPin = [SELECT Id, Password__c FROM User WHERE Id = :userId LIMIT 1];
            if (userPin != null && userPin.Password__c == pin) {
                return true;  
            } else {
                return false;
            }
        } catch (Exception e) {
            return false; 
        }
    }


    // Paysheet Record Creation  -----------------------------------------------------------------

    @AuraEnabled
    public static Map<String, Object> createPaySheetRecords(Id mainContractorId, String weekStartDate, String weekEndDate,
                                                            Id endUserId, Id depotId){
        Map<String, Object> resultMap = new  Map<String, Object>();

        Map<Id, List<DriverAdditionalPaymentWrapper>> additionalPaymentMap = new  Map<Id, List<DriverAdditionalPaymentWrapper>>();
        Map<Id, List<DriverAdditionalPaymentWrapper>> driverRotaProductMap = new  Map<Id, List<DriverAdditionalPaymentWrapper>>();
        Map<Id, List<DriverAdditionalPaymentWrapper>> additionalDeductionMap = new  Map<Id, List<DriverAdditionalPaymentWrapper>>();
        Map<Id, List<DriverAdditionalPaymentWrapper>> driverIncomeMap = new Map<Id, List<DriverAdditionalPaymentWrapper>>();

        List<Rota_Assignment__c> rotaList = new List<Rota_Assignment__c>();
        List<Rota_Assignment__c> rotaProductList = new List<Rota_Assignment__c>();
        set<Id> driverIdSet = new set<Id>();
        set<Id> rotaAssignId = new set<Id>();
        Map<Id, Decimal> driverWiseRateMap = new Map<Id, Decimal>();
        Map<String, Decimal> roleWiseRateMap = new Map<String, Decimal>();
        Map<String, Rota_Assignment__c> rotaAssignmentMap = new Map<String, Rota_Assignment__c>();
        Map<String, String> productMap = new Map<String, String>();
        Map<String, ProductWrapper> productWrapperMap = new Map<String, ProductWrapper>();
        Map<String,Decimal> vanRentRateMap = new Map<String,Decimal>();
        Map<Id, Decimal> driverVanRentMap = new Map<Id, Decimal>();

        List<Pay_Sheet__c> insertedPaySheetList =  new List<Pay_Sheet__c>();
        List<Rota_Assignment__c> updateRotaAssignmentList =  new List<Rota_Assignment__c>();
        List<ROTA_Payment_Adjustment__c> updateRotaPayAdjustList =  new List<ROTA_Payment_Adjustment__c>();
        Map<Id, Rota_Product_Config__c> productWiseRotaConfig = new Map<Id, Rota_Product_Config__c>();
        Map<Id,Integer> driverWiseRotaCount = new Map<Id,Integer>();                                                         

        Rota_Product_Config__c RotaConfig;

        Date startWeekDate = Date.valueOf(weekStartDate);
        Date endWeekDate = Date.valueOf(weekEndDate);                                                        
        try {
            additionalPaymentMap = getDriverAdditionalPayment(mainContractorId, startWeekDate, endWeekDate, endUserId, depotId, 'Additional Payment');
            additionalDeductionMap = getDriverAdditionalPayment(mainContractorId, startWeekDate, endWeekDate, endUserId, depotId, 'Additional Deduction'); 
            driverRotaProductMap = getDriverWiseRotaProducts(mainContractorId, startWeekDate, endWeekDate, endUserId, depotId);
            rotaList = getRotaAssignmentsList( mainContractorId, startWeekDate, endWeekDate, endUserId, depotId );     
            productWrapperMap = getProductWrapperMap();
            productMap = getNameWiseProductMap();
            vanRentRateMap = getVanRateMap(mainContractorId);
            String vanRateKey = mainContractorId + '_' + endUserId;
            Decimal vanRate = vanRentRateMap.containsKey(vanRateKey) ? vanRentRateMap.get(vanRateKey) : 0;

            Id vanRentalProductId = [SELECT Id,Name FROM Product2 WHERE Name = :System.Label.Van_Rent_Product_Name LIMIT 1].Id;
            List<Id> vanRentalChargeProducts = new List<Id>();
            for (Rota_Product_Config__c rotaProductConfig : [SELECT Product__c, Product__r.Name, Main_Product__c, Rate__c, Van_Rental_Charged__c  FROM Rota_Product_Config__c 
                                                             WHERE Main_Contractor__c = :mainContractorId
                                                             ORDER BY Product__r.Name]) 
            {
                
                productWiseRotaConfig.put(rotaProductConfig.Product__c, rotaProductConfig);
                if (rotaProductConfig.Van_Rental_Charged__c) {
                    vanRentalChargeProducts.add(rotaProductConfig.Product__c);
                }
            }
            

            List<AggregateResult> groupedResults = [
                    SELECT Driver__c, COUNT_DISTINCT(Date__c) totalDays
                    FROM Rota_Assignment__c
                    WHERE Week_Start_Date__c = :startWeekDate
                    AND Week_End_Date__c     = :endWeekDate
                    AND End_User__c          = :endUserId
                    AND Depot__c             = :depotId
                    AND DSP__c               = :mainContractorId
                    AND Status__c            = 'Confirmed'
                    //AND Vehicle__r.Fleet_Status__c = 'Available'
                    AND (
                        (Vehicle__c != null AND Vehicle__r.Fleet_Status__c = 'Available')
                        OR Vehicle__c = null
                    )
                	AND RouteHour__c = :vanRentalChargeProducts
                    GROUP BY Driver__c
                ];
            Map<Id, Integer> driverCountMap = new Map<Id, Integer>();
            for (AggregateResult ar : groupedResults) {
                Id driverId = (Id) ar.get('Driver__c');
                Integer dayCount = (Integer) ar.get('totalDays');
                driverCountMap.put(driverId, dayCount);
            }


            // Create Income Map by Combining the additionalPaymentMap and driverRotaProductMap
            // driverIncomeMap.putAll(driverRotaProductMap);
            // for (Id driverId : additionalPaymentMap.keySet()) {
            //     if (driverIncomeMap.containsKey(driverId)) {
            //         driverIncomeMap.get(driverId).addAll(additionalPaymentMap.get(driverId));
            //     } else {
            //         driverIncomeMap.put(driverId, new List<DriverAdditionalPaymentWrapper>(additionalPaymentMap.get(driverId)));
            //     }
            // }

            // Get affected Driver Ids                                                             
            if(!rotaList.isEmpty()){
                

                for(Rota_Assignment__c rotRec :rotaList){
                    driverIdSet.add(rotRec.Driver__c);
                    rotaAssignmentMap.put(rotRec.Driver__c, rotRec);
                    rotaAssignId.add(rotRec.Id);

                    if (!driverWiseRotaCount.containsKey(rotRec.Driver__c)) {
                        driverWiseRotaCount.put(rotRec.Driver__c, 1);
                    } else {
                        driverWiseRotaCount.put(rotRec.Driver__c, driverWiseRotaCount.get(rotRec.Driver__c) + 1);
                    }

                    if (!driverVanRentMap.containsKey(rotRec.Driver__c)) {
                        driverVanRentMap.put(rotRec.Driver__c, vanRate);
                    } else {
                        driverVanRentMap.put(rotRec.Driver__c, driverVanRentMap.get(rotRec.Driver__c) + vanRate);
                    }


                }
            }
            System.debug('additionalPaymentMap-->'+ JSON.serialize(additionalPaymentMap.keySet()));
            if (!additionalPaymentMap.isEmpty()) {
                driverIdSet.addAll(additionalPaymentMap.keySet());
            }
            if (!additionalDeductionMap.isEmpty()) {
                driverIdSet.addAll(additionalDeductionMap.keySet());
            }

            // --- Preload driver Account details (for rota + adjustment-only drivers) ---
            Map<Id, Account> driverWiseAccountDetail = new Map<Id, Account>();
            if (!driverIdSet.isEmpty()) {
                for (Account acc : [
                    SELECT Id, Name, Generate_ID__c, Role__c, SC_Product__r.Name,
                        aedCn7__VAT_Registered__c, aedCn7__Client_VAT_Number__c
                    FROM Account
                    WHERE Id IN :driverIdSet
                ]) {
                    driverWiseAccountDetail.put(acc.Id, acc);
                }
            }


            // Role rates
            for (Role__c roleRec : [ SELECT Role_Name__c, Rate__c FROM Role__c WHERE Is_Active__c =  true AND Main_Contractor__c = :mainContractorId])
            {
                roleWiseRateMap.put(roleRec.Role_Name__c, roleRec.Rate__c != null? roleRec.Rate__c : 0);
            }
            
            

            // Associate rates            
            if (!driverIdSet.isEmpty() ) {

                for (Associate__c assoc : [SELECT Account__c, Application__r.Driver_Rate__c, Account__r.Role__c, Application__r.Role__c FROM Associate__c
                                                WHERE End_User__c = :endUserId
                                                AND Depot__c = :depotId
                                                AND Account__c IN :driverIdSet]) 
                {
                    Decimal rate;
                    if (assoc.Application__r != null && assoc.Application__r.Driver_Rate__c != null) {
                        rate = assoc.Application__r.Driver_Rate__c;
                    }else if (assoc.Application__r.Role__c != null && roleWiseRateMap.containsKey(assoc.Application__r.Role__c)) {
                        rate = roleWiseRateMap.get(assoc.Application__r.Role__c);
                    }else{
                        rate = 0;
                    }
                    
                    rate = rate != null ? rate : 0;
                    driverWiseRateMap.put(assoc.Account__c, rate);
                }   


                for(Id driverId : driverIdSet){
                    Pay_Sheet__c paySheetRec = new  Pay_Sheet__c();

                    Rota_Assignment__c rotaRec =  rotaAssignmentMap.get(driverId);
                    Account accDetail = driverWiseAccountDetail.get(driverId);

                    // Set Basic Details 
                    paySheetRec.Main_Contractor__c = mainContractorId;
                    paySheetRec.End_User__c = endUserId;
                    paySheetRec.Depot_Code__c = depotId;
                    paySheetRec.Client_Account__c = driverId;

                    paySheetRec.From_Date__c = startWeekDate;
                    paySheetRec.To_Date__c = endWeekDate;
                    paySheetRec.Pay_Date__c = Date.today();
                    paySheetRec.Status__c = 'Draft';

                    //paySheetRec.G_Number__c = rotaRec.Driver__r.Generate_ID__c;
                    //paySheetRec.Driver_Role__c = rotaRec.Driver__r.Role__c;
                    if (rotaRec != null && rotaRec.Driver__r != null) {
                        paySheetRec.G_Number__c = rotaRec.Driver__r.Generate_ID__c;
                        paySheetRec.Driver_Role__c = rotaRec.Driver__r.Role__c;
                    } else if (accDetail != null) {
                        paySheetRec.G_Number__c = accDetail.Generate_ID__c;
                        paySheetRec.Driver_Role__c = accDetail.Role__c;
                    }

                    // Set Product Id and Rate
                    String productName;
                    if (rotaRec != null && rotaRec.Driver__r.SC_Product__r != null){
                        productName = rotaRec.Driver__r.SC_Product__r.Name;
                    }else if (accDetail != null && accDetail.SC_Product__r != null){
                        productName = accDetail.SC_Product__r.Name;
                    }
                    
                    ProductWrapper connectProdWrapper = productWrapperMap.get(productName.toLowerCase());
                    if(connectProdWrapper != null){
                        paySheetRec.Generate_Product__c = connectProdWrapper.productId;
                        paySheetRec.Generate_Product_Price__c = connectProdWrapper.rate != null? connectProdWrapper.rate : 0;
                        paySheetRec.Generate_Product_Quantity__c = connectProdWrapper.productId != null? 1 : 0;
                        paySheetRec.Generate_Product_Net_Amount__c = (connectProdWrapper.rate != null? connectProdWrapper.rate : 0) * (connectProdWrapper.productId != null? 1 : 0);
                    }

                    Decimal driverRate = driverWiseRateMap.containsKey(driverId)? driverWiseRateMap.get(driverId) : 0;
                    
                    Integer incomeCounter = 0; 
                    //Set Rota Route Items 
                    List<DriverAdditionalPaymentWrapper> rotaIncomeItems  = driverRotaProductMap.containsKey(driverId) ? driverRotaProductMap.get(driverId) : new List<DriverAdditionalPaymentWrapper>();
                    
                    for (DriverAdditionalPaymentWrapper incomeItem : rotaIncomeItems) {
                        incomeCounter++; // start with 1
                        String productIdField = 'Income_' + incomeCounter + '__c';
                        String netAmtField   = 'Income_' + incomeCounter + '_Net_Amount__c';
                        String priceField    = 'Income_' + incomeCounter + '_Price__c';
                        String qntyField     = 'Income_' + incomeCounter + '_Quantity__c';
                        String vatField      = 'Income_' + incomeCounter + '_VAT__c';
                        
                        String productId = incomeItem.productName;
                        Decimal rateCal = driverRate;
                        if (productWiseRotaConfig.containsKey(productId) ) {
                            RotaConfig = productWiseRotaConfig.get(productId);
                            if(!RotaConfig.Main_Product__c){
                                rateCal = RotaConfig.Rate__c;
                            }
                        }
                        rateCal = rateCal != null ? rateCal : 0;
                        paySheetRec.put(productIdField, productId);
                        paySheetRec.put(netAmtField, ((incomeItem.productQty != null ? incomeItem.productQty : 0) * rateCal));
                        paySheetRec.put(priceField, rateCal);
                        paySheetRec.put(qntyField, incomeItem.productQty != null ? incomeItem.productQty : 0);
                        paySheetRec.put(vatField, 0);
                        if((rotaRec != null && rotaRec.Driver__r.aedCn7__VAT_Registered__c == 'VAT Registered' && rotaRec.Driver__r.aedCn7__Client_VAT_Number__c != null)
                            || (accDetail != null && accDetail.aedCn7__VAT_Registered__c == 'VAT Registered' && accDetail.aedCn7__Client_VAT_Number__c != null) 
                        ){
                            paySheetRec.put(vatField, ((incomeItem.productQty != null ? incomeItem.productQty : 0) * rateCal) * 0.20);
                        }
                    }
                    
                    //Set Income Items 
                    List<DriverAdditionalPaymentWrapper> additionalIncomeItems = additionalPaymentMap.containsKey(driverId) ? additionalPaymentMap.get(driverId) : new List<DriverAdditionalPaymentWrapper>();
                    for (DriverAdditionalPaymentWrapper incomeItem : additionalIncomeItems) {
                        incomeCounter++; // continue from where rota left off
                        String productIdField = 'Income_' + incomeCounter + '__c';
                        String netAmtField   = 'Income_' + incomeCounter + '_Net_Amount__c';
                        String priceField    = 'Income_' + incomeCounter + '_Price__c';
                        String qntyField     = 'Income_' + incomeCounter + '_Quantity__c';
                        String vatField      = 'Income_' + incomeCounter + '_VAT__c';

                        paySheetRec.put(productIdField, incomeItem.productName);
                        paySheetRec.put(netAmtField, (incomeItem.totalAmount != null ? incomeItem.totalAmount : 0));
                        paySheetRec.put(priceField, incomeItem.totalAmount != null ? incomeItem.totalAmount : 0);
                        paySheetRec.put(qntyField, incomeItem.productQty != null ? incomeItem.productQty : 0);
                        paySheetRec.put(vatField, 0);
                        if((rotaRec != null && rotaRec.Driver__r.aedCn7__VAT_Registered__c == 'VAT Registered' && rotaRec.Driver__r.aedCn7__Client_VAT_Number__c != null)
                            || (accDetail != null && accDetail.aedCn7__VAT_Registered__c == 'VAT Registered' && accDetail.aedCn7__Client_VAT_Number__c != null) 
                        ){
                            paySheetRec.put(vatField, (incomeItem.totalAmount * 0.20));
                        }
                    }

                    //Set Deduction Items 
                    List<DriverAdditionalPaymentWrapper> deductItems = additionalDeductionMap.containsKey(driverId) ? additionalDeductionMap.get(driverId) : new List<DriverAdditionalPaymentWrapper>();
                   
                    // add VAN RENT as Deduction_1__c
                    paySheetRec.put('Deduction_1__c', vanRentalProductId); 
                    paySheetRec.put('Deduction_1_Net_Amount__c', (driverCountMap.containsKey(driverId) ? driverCountMap.get(driverId) : 0) * vanRate);
                    paySheetRec.put('Deduction_1_Price__c', vanRate);
                    paySheetRec.put('Deduction_1_Quantity__c', driverCountMap.containsKey(driverId) ? driverCountMap.get(driverId) : 0);
                    paySheetRec.put('Deduction_1_VAT__c', 0);
                    
                    Integer deductIndex = 1; 
                    for (Integer deduct = 0; deduct < deductItems.size(); deduct++) {
                        deductIndex++;
                        DriverAdditionalPaymentWrapper deductItem = deductItems[deduct];
                        String productIdField = 'Deduction_' + String.valueOf(deductIndex) + '__c';
                        String netAmtField = 'Deduction_' + String.valueOf(deductIndex) + '_Net_Amount__c';
                        String priceField = 'Deduction_' + String.valueOf(deductIndex) + '_Price__c';
                        String qntyField = 'Deduction_' + String.valueOf(deductIndex) + '_Quantity__c';
                        String vatField = 'Deduction_' + String.valueOf(deductIndex) + '_VAT__c';

                        paySheetRec.put(productIdField, deductItem.productName);
                        paySheetRec.put(netAmtField, (deductItem.totalAmount != null? deductItem.totalAmount : 0));
                        paySheetRec.put(priceField, deductItem.totalAmount != null? deductItem.totalAmount : 0);
                        paySheetRec.put(qntyField, deductItem.productQty != null? deductItem.productQty : 0);
                        paySheetRec.put(vatField, 0);
                    }
                    insertedPaySheetList.add(paySheetRec);
                }
            }
            if (!insertedPaySheetList.isEmpty()) {
                Database.SaveResult[] results = Database.insert(insertedPaySheetList, false);
                List<Id> successIds = new List<Id>();
                List<String> errorMessages = new List<String>();
                Map<Id, Id> driverToPaySheetMap = new Map<Id, Id>();
                for (Integer i = 0; i < results.size(); i++) {
                    if (results[i].isSuccess()) {
                        Id psId = results[i].getId();
                        Id driverId = insertedPaySheetList[i].Client_Account__c;
                        driverToPaySheetMap.put(driverId, psId);
                        successIds.add(psId);
                    } else {
                        for (Database.Error err : results[i].getErrors()) {
                            errorMessages.add('Driver ' + insertedPaySheetList[i].Client_Account__c + ': ' + err.getMessage());
                        }
                    }
                }

                resultMap.put('successCount', successIds.size());
                resultMap.put('failCount', errorMessages.size());
                resultMap.put('insertedIds', successIds);
                resultMap.put('errors', errorMessages);

                if(!rotaAssignId.isEmpty()){
                    for(ROTA_Assignment__c rotaAssign : [SELECT Id, Paid__c , Paysheet_Created__c, Status__c,Driver__c
                                                             FROM ROTA_Assignment__c WHERE Id IN :rotaAssignId AND Status__c = 'Confirmed']){
                        
                        rotaAssign.Paysheet_Created__c = true;
                        rotaAssign.Paid__c = true;
                        rotaAssign.Status__c = 'Paid';
                        rotaAssign.Pay_Sheet__c = driverToPaySheetMap.get(rotaAssign.Driver__c);
                        updateRotaAssignmentList.add(rotaAssign);
                    }
                }
                for(ROTA_Payment_Adjustment__c rotaPay : 
                            [SELECT Id, Paid__c, Driver__c FROM ROTA_Payment_Adjustment__c  WHERE Main_Contractor__c = :mainContractorId
                                            AND Start_Date__c = :startWeekDate AND End_Date__c = :endWeekDate
                                            AND End_User__c = :endUserId AND Depot__c = :depotId  AND Paid__c = false])
                {
                    rotaPay.Paid__c = true;
                    rotaPay.Pay_Sheet__c = driverToPaySheetMap.get(rotaPay.Driver__c);
                    updateRotaPayAdjustList.add(rotaPay);
                }
                if (!updateRotaAssignmentList.isEmpty()) {
                    update updateRotaAssignmentList;
                }
                if (!updateRotaPayAdjustList.isEmpty()) {
                    update updateRotaPayAdjustList;
                }

            }else{
                resultMap.put('message', 'No PaySheet records to insert.');
            }

            return resultMap;
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }


    // Helper Methods and wrapper classes -----------------------------------------------------------------


    // GET ROTA assignment --------------------------------------------------------------------------------//
    public static List<Rota_Assignment__c> getRotaAssignmentsList(Id mainContractorId, Date weekStartDate, Date weekEndDate, Id endUserId, Id depotId) {
        return [
            SELECT Id, Week_Start_Date__c, Week_End_Date__c, End_User__c, Depot__c, DSP__c,
                Driver__c, Driver__r.Name, Driver__r.Role__c, Device_Number__c, Date__c,
                Driver__r.Generate_ID__c,Driver__r.SC_Product__c,Driver__r.SC_Product__r.Name,
                Vehicle__r.Name, FuelCardLast4__c, RouteHour__r.Name, RouteHour__r.Hours__c,
            	Driver__r.aedCn7__VAT_Registered__c, Driver__r.aedCn7__Client_VAT_Number__c
            FROM Rota_Assignment__c
            WHERE Week_Start_Date__c = :weekStartDate
            AND Week_End_Date__c = :weekEndDate
            AND End_User__c = :endUserId
            AND Depot__c = :depotId
            AND DSP__c = :mainContractorId
            AND Status__c = 'Confirmed'
        ];
    } 


    // GET Product for Pay Sheet Record ------------------------------------------//

    public class ProductWrapper {
        public Id productId { get; set; }
        public Decimal rate { get; set; }

        public ProductWrapper(Id productId, Decimal rate) {
            this.productId = productId;
            this.rate = rate;
        }
    }

    public static Map<String, ProductWrapper> getProductWrapperMap() {
        Map<String, ProductWrapper> productMap = new Map<String, ProductWrapper>();
        List<Product2> productList = [SELECT Id, Name, aed0n7__Standard_Price__c FROM Product2 WHERE IsActive = true];
        if(!productList.isEmpty()){
            for(Product2 prodRec : productList){
                productMap.put(prodRec.Name.toLowerCase(), new ProductWrapper(prodRec.Id, prodRec.aed0n7__Standard_Price__c));
            }
        }
        return productMap;
    } 

    // GET Additional Payment and Deduction for Pay Sheet Record ------------------------------------------//
    public class DriverAdditionalPaymentWrapper {
        public Id driverId { get; set; }
        public String productName { get; set; }
        public Integer productQty { get; set; }
        public Decimal totalAmount { get; set; }

        public DriverAdditionalPaymentWrapper(Id driverId, String productName, Integer productQty, Decimal totalAmount) {
            this.driverId = driverId;
            this.productName = productName;
            this.productQty = productQty;
            this.totalAmount = totalAmount;
        }
    }

    public static Map<String, String> getNameWiseProductMap() {
        Map<String, String> productMap = new Map<String, String>();
        List<Product2> productList = [SELECT Id, Name, aed0n7__Standard_Price__c FROM Product2 WHERE IsActive = true];
        if(!productList.isEmpty()){
            for(Product2 prodRec : productList){
                productMap.put(prodRec.Name.toLowerCase(), prodRec.Id);
            }
        }
        return productMap;
    }

    // Additional Payment and Deduction for Pay Sheet Record ------------------------------------------//
    public static Map<Id, List<DriverAdditionalPaymentWrapper>> getDriverAdditionalPayment(Id mainContractorId, Date weekStartDate, Date weekEndDate,
                                                                                                    Id endUserId, Id depotId, String sectionType) 
    {
        Map<Id, List<DriverAdditionalPaymentWrapper>> driverToSummariesMap = new Map<Id, List<DriverAdditionalPaymentWrapper>>();
        List<DriverAdditionalPaymentWrapper> summariesList = new List<DriverAdditionalPaymentWrapper>();

        List<AggregateResult> aggregateResults = [
            SELECT Driver__c, Product__c, COUNT(Id) productQty, SUM(Amount__c) totalAmount
                FROM ROTA_Payment_Adjustment__c
            WHERE Main_Contractor__c = :mainContractorId
                AND Start_Date__c      = :weekStartDate
                AND End_Date__c        = :weekEndDate
                AND End_User__c        = :endUserId
                AND Depot__c           = :depotId
                AND Type__c            = :sectionType
                AND Paid__c            = false
            GROUP BY Driver__c, Product__c
        ];
        
        for (AggregateResult result : aggregateResults) {
            summariesList.add(new DriverAdditionalPaymentWrapper(
                (Id)result.get('Driver__c'),
                (String)result.get('Product__c'),
                (Integer)result.get('productQty'),
                (Decimal)result.get('totalAmount')
            ));
        }

        if(!summariesList.isEmpty()){
            for (DriverAdditionalPaymentWrapper summaryRec : summariesList) {
                if (!driverToSummariesMap.containsKey(summaryRec.driverId)) {
                    driverToSummariesMap.put(summaryRec.driverId, new List<DriverAdditionalPaymentWrapper>());
                }
                driverToSummariesMap.get(summaryRec.driverId).add(summaryRec);
            }
        }

        return driverToSummariesMap;
    }

    // Driver Wise Product from ROTA 
    public static Map<Id, List<DriverAdditionalPaymentWrapper>> getDriverWiseRotaProducts(Id mainContractorId, Date weekStartDate, Date weekEndDate,
                                                                                                    Id endUserId, Id depotId) 
    {
        Map<Id, List<DriverAdditionalPaymentWrapper>> driverWiseRotaMap = new Map<Id, List<DriverAdditionalPaymentWrapper>>();

        List<DriverAdditionalPaymentWrapper> summariesList = new List<DriverAdditionalPaymentWrapper>();

        List<AggregateResult> aggregateResults = [
            SELECT RouteHour__c productName,
                   Driver__c, 
                   COUNT(Id) productQty,
                   SUM(RouteHour__r.Hours__c) totalAmount
            FROM Rota_Assignment__c       
            WHERE DSP__c = :mainContractorId
                AND Week_Start_Date__c = :weekStartDate
                AND Week_End_Date__c   = :weekEndDate
                AND End_User__c        = :endUserId
                AND Depot__c           = :depotId
                AND Status__c          = 'Confirmed'
                AND RouteHour__r.Name != null
            GROUP BY RouteHour__c, Driver__c];

        for (AggregateResult result : aggregateResults) {
            summariesList.add(new DriverAdditionalPaymentWrapper(
                (Id)result.get('Driver__c'),
                (String) result.get('productName'),
                (Integer)result.get('productQty'),
                (Decimal)result.get('totalAmount')
            ));
        }

        if(!summariesList.isEmpty()){
            for (DriverAdditionalPaymentWrapper summaryRec : summariesList) {
                if (!driverWiseRotaMap.containsKey(summaryRec.driverId)) {
                    driverWiseRotaMap.put(summaryRec.driverId, new List<DriverAdditionalPaymentWrapper>());
                }
                driverWiseRotaMap.get(summaryRec.driverId).add(summaryRec);
            }
        }

        return driverWiseRotaMap;
    }
    
    // GET Van Rate based on Main Contractor and End user ------------------------------------------//
    public static Map<String, Decimal> getVanRateMap(Id mainContractorId) {
        Map<String, Decimal> vanRateMap = new Map<String, Decimal>();
        if(mainContractorId != null ) {
            for(MainContractorEndUserAssociation__c  rec : [SELECT Id, Main_Contractor__c, End_User__c, Van_Rate__c 
                                                                FROM MainContractorEndUserAssociation__c 
                                                                WHERE Main_Contractor__c = :mainContractorId
                                                                ])
            {
                if(rec.End_User__c != null){
                    vanRateMap.put(rec.Main_Contractor__c + '_' + rec.End_User__c, rec.Van_Rate__c != null ? rec.Van_Rate__c : 0);
                }
            }                                                                
        }    
        return vanRateMap;
    }

    // Paysheet Record Creation  END -----------------------------------------------------------------


}