public without sharing class DeductionController {


    @AuraEnabled(cacheable=true)
    public static List<Deduction_Type_VAT_Setting__mdt> getStatusWiseVatPercentage(){
        return [
            SELECT MasterLabel, VAT__c
            FROM Deduction_Type_VAT_Setting__mdt
            WHERE VAT__c != NULL  
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Associate__c> getAssociateDataByApplicationId(String recordId){
        return [
            SELECT Id, End_User__c, Depot__c, Amount_to_Recover__c, 
                    Repayment_percentage__c, Application__c
            FROM Associate__c 
            WHERE Application__c = :recordId  
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<MainContractorEndUserAssociation__c> getDeductionConfigByMainContractor(String recordId){
        return [
            SELECT Id, End_User__c, Repayment_percentage__c, Amount_to_Recover__c
            FROM MainContractorEndUserAssociation__c 
            WHERE Main_Contractor__c IN (SELECT Main_Contractor__c FROM Application__c WHERE Id = :recordId  ) 
        ];
    }

    @AuraEnabled
    public static List<Incident__c> getIncidentList(String aplicationId, String mcAccountId, String endUserId , String depotId){
        List<Incident__c> incidentList = [SELECT Id, Name, Type__c
                                            FROM Incident__c 
                                            WHERE Void__c = false 
                                            AND Main_Contractor__c = :mcAccountId  
                                            AND Associate__r.Application__c = :aplicationId
                                            AND End_User__c = :endUserId
                                            AND Depot__c = :depotId
                                            ORDER BY CreatedDate DESC
                                        ];

        return incidentList;                                                               
    }

    @AuraEnabled
    public static List<Deduction__c> getDeductionLogList(String accountId, String mcAccountId){
        List<Deduction__c> deductionList = new List<Deduction__c>();
        
        if(mcAccountId != null  && accountId != null){
            deductionList = [SELECT Id, Name, Driver__c, Driver__r.Name, DSP__c, DSP__r.Name,
                                    End_User__c, End_User__r.Name, Depot__c, Depot__r.Name,
                                    Incident__c, Incident__r.Name, Deduction_Type__c, Deduction_Amount__c,
                                    Is_VAT_Applicable__c, VAT__c, Repayment_Percentage__c, Minimum_Amount_to_Recover__c,
                                    Deduct_All_Outstanding__c, Notes__c, Pause__c, Status__c,
                                    Total_Payment_Plan_Amount__c, Balance_After_Payment__c,
                                    Date_of_Deduction__c, Total_Amount__c, CreatedDate,Incident_Date__c
                                FROM Deduction__c  
                                WHERE DSP__c = :mcAccountId  
                                AND Driver__c = :accountId
                                ORDER BY  Deduct_All_Outstanding__c DESC,Status__c ASC,CreatedDate ];
        }
        return deductionList;
    }

    @AuraEnabled
    public static Map<String, Object> createDeduction(String deductionDetailsJson, String mainContractorId, String recordId){

        Map<String,String> result = new Map<String,String>();
        try {
            
            if (String.isBlank(mainContractorId)) {
                result.put('error', 'Main Contractor Id is not found.');
                return result;
            }
            if (String.isBlank(recordId)) {
                result.put('error', 'Record Id is not found.');
                return result;
            }
            if (String.isBlank(deductionDetailsJson)) {
                result.put('error', 'Deductions data is mandatory.');
                return result;
            }

            Map<String, Object> deductionDetails = (Map<String, Object>) JSON.deserializeUntyped(deductionDetailsJson);

            Id endUserId = (Id) deductionDetails.get('endUser');
            Id depotId = (Id) deductionDetails.get('depot');

            if (endUserId == null || depotId == null) {
                result.put('error', 'End User and Depot are required.');
                return result;
            }
            
            List<Associate__c> associates = [
                SELECT Id, End_User__c, Depot__c, Account__c, Account__r.SC_Status__c, Application__c, Application__r.Name 
                FROM Associate__c 
                WHERE Account__r.SC_Status__c = 'Engaged' 
                AND End_User__c = :endUserId
                AND Depot__c = :depotId
                AND Application__c =: recordId
                LIMIT 1
            ];
            if (associates.isEmpty()) {
                result.put('error', 'No engaged Associate found for provided End User and Depot.');
                return result;
            }
            Associate__c associate = associates[0];
            if (associate.Account__c == null) {
                result.put('error', 'Associate is missing a linked Account.');
                return result;
            }                   

            Deduction__c newDeduction = new Deduction__c();
            newDeduction.Deduct_All_Outstanding__c = deductionDetails.containsKey('deductAllOutstanding') ? (Boolean) deductionDetails.get('deductAllOutstanding') : false;  
            newDeduction.Deduction_Amount__c = deductionDetails.containsKey('deductionAmount') && deductionDetails.get('deductionAmount') != null
                                                        ? Decimal.valueOf(String.valueOf(deductionDetails.get('deductionAmount')))
                                                        : 0;
            newDeduction.Deduction_Type__c = deductionDetails.containsKey('dedType') ? (String) deductionDetails.get('dedType') : null;  
            newDeduction.Driver__c = associate.Account__c;
            newDeduction.End_User__c = endUserId;
            newDeduction.Depot__c = depotId;
            newDeduction.DSP__c = mainContractorId;
            newDeduction.Incident__c = deductionDetails.containsKey('incidentId') && deductionDetails.get('incidentId') != null && deductionDetails.get('incidentId') != '' ? (Id) deductionDetails.get('incidentId') : null;
            newDeduction.Is_VAT_Applicable__c = deductionDetails.containsKey('isVatApplicable') ? (Boolean) deductionDetails.get('isVatApplicable') : false;

            newDeduction.Minimum_Amount_to_Recover__c = deductionDetails.containsKey('minAmtToRecover') && deductionDetails.get('minAmtToRecover') != null
                                                        ? Decimal.valueOf(String.valueOf(deductionDetails.get('minAmtToRecover')))
                                                        : 0;
            newDeduction.Notes__c = deductionDetails.containsKey('notes') && deductionDetails.get('notes') != null ? (String) deductionDetails.get('notes') : null;  
            newDeduction.Pause__c = deductionDetails.containsKey('isPaused') ? (Boolean) deductionDetails.get('isPaused') : false; 
            newDeduction.Repayment_Percentage__c = deductionDetails.containsKey('repayPercentage') && deductionDetails.get('repayPercentage') != null
                                                        ? Decimal.valueOf(String.valueOf(deductionDetails.get('repayPercentage')))
                                                        : 0;
            newDeduction.VAT__c = deductionDetails.containsKey('vatAmount') && deductionDetails.get('vatAmount') != null
                                                        ? Decimal.valueOf(String.valueOf(deductionDetails.get('vatAmount')))
                                                        : 0;
            newDeduction.Total_Amount__c = deductionDetails.containsKey('totalDeduction') && deductionDetails.get('totalDeduction') != null
                                                        ? Decimal.valueOf(String.valueOf(deductionDetails.get('totalDeduction')))
                                                        : 0;          
                 
            if(newDeduction.Pause__c == true){
                newDeduction.Status__c = 'Paused';
            }
            // else if(checkActiveDeduction(associate.Account__c, mainContractorId) > 0){
            //     newDeduction.Status__c = 'Pending';
            // }
            else{
                 newDeduction.Status__c = 'Active';
            }                                                        
            
            if (deductionDetails.containsKey('dateOfDeduction')) {
                String dateTimeStr = ((String) deductionDetails.get('dateOfDeduction'))
                                        .replace('T', ' ')
                                        .replace('Z', '');
                newDeduction.Date_of_Deduction__c = DateTime.valueOfGmt(dateTimeStr);
            }
            

            insert newDeduction;
            
            Deduction__c insertedDeduction = [SELECT Id,Name FROM Deduction__c WHERE Id =: newDeduction.Id LIMIT 1];
            result.put('deductionId', insertedDeduction.Id);
            result.put('deductionName', insertedDeduction.Name);
            return result;

        }
        catch (Exception e) {
            String errorMessage = 'Error while creating the deduction: ' + e.getMessage();
            errorMessage += ' | Stack Trace: ' + e.getStackTraceString();

            result.put('error', errorMessage);
            return result;
        }
    }

    public static Integer checkActiveDeduction(Id accountId, Id mainContractorId){
        List<Deduction__c> existingDedList = [SELECT Id FROM Deduction__c 
                                                        WHERE Driver__c = :accountId 
                                                        AND DSP__c = :mainContractorId 
                                                        AND Status__c = 'Active'];
        return existingDedList.size();
    }

    @AuraEnabled
    public static Map<String, Object> updateDeduction(String deductionId, String deductionUpdateData) {
        Map<String,String> result = new Map<String,String>();
        List<Deduction__c> updatedDeductionList = new List<Deduction__c>();

        if (String.isBlank(deductionId)) {
            result.put('error', 'Deduction Id is not found.');
            return result;
        }

        if (String.isBlank(deductionUpdateData)) {
            result.put('error', 'Deduction data is not found.');
            return result;
        }

        try {
            Map<String, Object> deductionDetails = (Map<String, Object>) JSON.deserializeUntyped(deductionUpdateData);
            List<Deduction__c> deductionList = [
                SELECT Id, Name, Driver__c, Driver__r.Name, DSP__c, DSP__r.Name,
                    End_User__c, End_User__r.Name, Depot__c, Depot__r.Name,
                    Incident__c, Incident__r.Name, Deduction_Type__c, Deduction_Amount__c,
                    Is_VAT_Applicable__c, VAT__c, Repayment_Percentage__c, Minimum_Amount_to_Recover__c,
                    Deduct_All_Outstanding__c, Notes__c, Pause__c, Status__c,
                    Total_Payment_Plan_Amount__c, Balance_After_Payment__c,
                    Date_of_Deduction__c, Total_Amount__c, CreatedDate
                FROM Deduction__c 
                WHERE Id = :deductionId
            ];

            for(Deduction__c deductionRec : deductionList){
                Deduction__c updatedDeduction = new Deduction__c();
                updatedDeduction.Id = deductionId;
                updatedDeduction.Deduct_All_Outstanding__c = deductionDetails.containsKey('deductAllOutstanding') && deductionDetails.get('deductAllOutstanding') != null ? (Boolean) deductionDetails.get('deductAllOutstanding') : deductionRec.Deduct_All_Outstanding__c;  
                updatedDeduction.Deduction_Amount__c = deductionDetails.containsKey('deductionAmount') && deductionDetails.get('deductionAmount') != null
                    ? Decimal.valueOf(String.valueOf(deductionDetails.get('deductionAmount')))
                    : deductionRec.Deduction_Amount__c;

                updatedDeduction.Deduction_Type__c = deductionDetails.containsKey('dedType') && deductionDetails.get('dedType') != null
                    ? (String) deductionDetails.get('dedType')
                    : deductionRec.Deduction_Type__c;

                updatedDeduction.Incident__c = deductionDetails.containsKey('incidentId') && deductionDetails.get('incidentId') != null
                    ? (Id) deductionDetails.get('incidentId')
                    : deductionRec.Incident__c;

                updatedDeduction.Is_VAT_Applicable__c = deductionDetails.containsKey('isVatApplicable') && deductionDetails.get('isVatApplicable') != null
                    ? (Boolean) deductionDetails.get('isVatApplicable')
                    : (Boolean) deductionRec.Is_VAT_Applicable__c;

                updatedDeduction.Minimum_Amount_to_Recover__c = deductionDetails.containsKey('minAmtToRecover') && deductionDetails.get('minAmtToRecover') != null
                    ? Decimal.valueOf(String.valueOf(deductionDetails.get('minAmtToRecover')))
                    : deductionRec.Minimum_Amount_to_Recover__c;

                updatedDeduction.Notes__c = deductionDetails.containsKey('notes') && deductionDetails.get('notes') != null
                    ? (String) deductionDetails.get('notes')
                    : deductionRec.Notes__c;

                updatedDeduction.Pause__c = deductionDetails.containsKey('isPaused') && deductionDetails.get('isPaused') != null
                    ? (Boolean) deductionDetails.get('isPaused')
                    : deductionRec.Pause__c;

                updatedDeduction.Repayment_Percentage__c = deductionDetails.containsKey('repayPercentage') && deductionDetails.get('repayPercentage') != null
                    ? Decimal.valueOf(String.valueOf(deductionDetails.get('repayPercentage')))
                    : deductionRec.Repayment_Percentage__c;

                updatedDeduction.VAT__c = deductionDetails.containsKey('vatAmount') && deductionDetails.get('vatAmount') != null
                    ? Decimal.valueOf(String.valueOf(deductionDetails.get('vatAmount')))
                    : deductionRec.VAT__c;

                updatedDeduction.Total_Amount__c = deductionDetails.containsKey('totalDeduction') && deductionDetails.get('totalDeduction') != null
                    ? Decimal.valueOf(String.valueOf(deductionDetails.get('totalDeduction')))
                    : deductionRec.Total_Amount__c;

                if (deductionDetails.containsKey('dateOfDeduction') && deductionDetails.get('dateOfDeduction') != null) {
                    String dateTimeStr = ((String) deductionDetails.get('dateOfDeduction')).replace('T', ' ').replace('Z', '');
                    updatedDeduction.Date_of_Deduction__c = DateTime.valueOfGmt(dateTimeStr);
                } else {
                    updatedDeduction.Date_of_Deduction__c = deductionRec.Date_of_Deduction__c;
                }

                if(updatedDeduction.Pause__c == true && updatedDeduction.Deduct_All_Outstanding__c == false ){
                    updatedDeduction.Status__c = 'Paused';
                }
                // else if(checkActiveDeduction(deductionRec.Driver__c, deductionRec.DSP__c) > 0){
                //     updatedDeduction.Status__c = 'Pending';
                // }
                else{
                    updatedDeduction.Status__c = 'Active';
                } 
                updatedDeductionList.add(updatedDeduction);
            }

            if(!updatedDeductionList.isEmpty()){
                update updatedDeductionList;
                result.put('SUCCESS', 'Success');
            }
            return result;
        }catch (Exception e) {
            String errorMessage = 'Error while updating the deduction: ' + e.getMessage();
            errorMessage += ' | Stack Trace: ' + e.getStackTraceString();

            result.put('error', errorMessage);
            return result;
        } 
    }

    @AuraEnabled
    public static List<Map<String, Object>> getDeductionPaymentData(String deductionId){
        List<Deduction_Payment__c> deductionPayList = new List<Deduction_Payment__c>();
        List<Map<String, Object>> resultList = new List<Map<String, Object>>();
        Map<Id, aedCn7__Client_Sales_Invoice_Header__c> invoiceMap = new Map<Id, aedCn7__Client_Sales_Invoice_Header__c>();
        Set<Id> paySheetIds = new Set<Id>();

        if(deductionId != null){
            deductionPayList = [SELECT Id, Name, Deduction__c, Method__c, Notes__c, 
                                       Payment_Amount__c, Payment_Date__c, 
                                       Pay_Sheet__c, Pay_Sheet__r.Name
                                FROM Deduction_Payment__c  
                                WHERE Deduction__c = :deductionId 
                                AND Status__c = 'Paid' 
                                ORDER BY CreatedDate DESC];
        }

        for (Deduction_Payment__c dp : deductionPayList) {
            if (dp.Pay_Sheet__c != null) {
                paySheetIds.add(dp.Pay_Sheet__c);
            }
        }

        if (!paySheetIds.isEmpty()) {
            for (aedCn7__Client_Sales_Invoice_Header__c inv : [
                SELECT Id, Name, Pay_Sheet__c
                FROM aedCn7__Client_Sales_Invoice_Header__c
                WHERE Pay_Sheet__c IN :paySheetIds
                ORDER BY CreatedDate DESC
            ]) {
                if (!invoiceMap.containsKey(inv.Pay_Sheet__c)) {
                    invoiceMap.put(inv.Pay_Sheet__c, inv);
                }
            }
        }

        for (Deduction_Payment__c dp : deductionPayList) {
            Map<String, Object> dedMap = dp.getPopulatedFieldsAsMap();
            Map<String, Object> recordMap = new Map<String, Object>();
            aedCn7__Client_Sales_Invoice_Header__c inv = invoiceMap.get(dp.Pay_Sheet__c);
            recordMap.putAll(dedMap);
            recordMap.put('Invoice_Name', inv != null ? inv.Name : '-');
            resultList.add(recordMap);
        }

        return resultList;
    }

    @AuraEnabled
    public static Integer checkAvaliableIncident(Id accountId, Id mainContractorId, Id selectedIncidentId){
        List<Deduction__c> existingIncList = [SELECT Id FROM Deduction__c 
                                                        WHERE Driver__c = :accountId 
                                                        AND DSP__c = :mainContractorId 
                                                        AND Incident__c = :selectedIncidentId];
        return existingIncList.size();
    }

    @AuraEnabled
    public static DeductionResponse fetchDeductionRemainAmt(Id applicationId, Id mainContractorId){

        DeductionResponse resp = new DeductionResponse();
        resp.deductions = new List<DeductionWrapper>();
        resp.hasActiveDeduction = false;

        if (applicationId == null || mainContractorId == null) {
            return resp;
        }

        // Fetch Application and its Driver (Account)
        Application__c app = [
            SELECT Gconnect_Account__c 
            FROM Application__c 
            WHERE Id = :applicationId
            LIMIT 1
        ];

        if (app == null || app.Gconnect_Account__c == null) {
            return resp;
        }

        // Aggregate Deduction sum
        // List<AggregateResult> groupedResults = [
        //     SELECT Name, Deduction_Type__c type,
        //            Status__c status,
        //            SUM(Balance_After_Payment__c) totalBalance
        //     FROM Deduction__c
        //     WHERE Driver__c = :app.Gconnect_Account__c
        //       AND DSP__c = :mainContractorId
        //       AND Balance_After_Payment__c > 0
        //       AND Status__c != 'Cleared'
        //     GROUP BY Name,  Deduction_Type__c, Status__c
        // ];

        List<Deduction__c> deductionList =[
            SELECT Name, Deduction_Type__c,
                   Status__c, Driver__r.Name,
                   Balance_After_Payment__c
            FROM Deduction__c
            WHERE Driver__c = :app.Gconnect_Account__c
              AND DSP__c = :mainContractorId
              AND Balance_After_Payment__c > 0
              AND Status__c != 'Cleared'
        ];

        if (!deductionList.isEmpty()) {
            resp.hasActiveDeduction = true;
            for (Deduction__c ar : deductionList) {
                DeductionWrapper dw = new DeductionWrapper();
                dw.deductionType = (String) ar.Deduction_Type__c;
                dw.balanceAmount = (Decimal) ar.Balance_After_Payment__c;
                dw.status = (String) ar.Status__c;
                dw.name = (String) ar.Name;
                resp.deductions.add(dw);
            }
        }

        return resp;
    }

    public class DeductionWrapper {
        @AuraEnabled public String deductionType { get; set; }
        @AuraEnabled public Decimal balanceAmount { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public String name { get; set; }
    }

    public class DeductionResponse {
        @AuraEnabled public Boolean hasActiveDeduction { get; set; }
        @AuraEnabled public List<DeductionWrapper> deductions { get; set; }
    }

}