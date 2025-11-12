public without sharing class DriverAvailabilityController {
    
    @AuraEnabled
    public static List<Driver_Availability__c> getDriverAvailabilityList(String contractorId, String accountId, String mainContractorId) {
        
        List<Driver_Availability__c> drAvailList = new List<Driver_Availability__c>();
        if (contractorId != null) {
            drAvailList = [SELECT Id, Driver_Name__c, Status__c, Reason__c, From_Date__c, To_Date__c, CreatedDate, Application__c
                            FROM Driver_Availability__c
                            WHERE Application__c = :contractorId
                            AND DSP__c = :mainContractorId
                            ORDER BY CreatedDate DESC
                          ];             
        }
        return drAvailList;
    }
    
    
    @AuraEnabled
    public static Map<String, Object> createDriverAvailability(String mainContractorId, String drvAvailabilityJson, 
                                                                    String accountId, String contractorId) {
        Map<String, Object> result = new Map<String, Object>();
        try {

            if (String.isBlank(accountId) || accountId == null) {
                result.put('error', 'Did not found related driver id.');
                return result;
            }

            if (String.isBlank(contractorId) || contractorId == null) {
                result.put('error', 'Did not found related contractor id.');
                return result;
            }

            if (String.isBlank(mainContractorId) || mainContractorId == null) {
                result.put('error', 'Did not found related main contarctor id.');
                return result;
            }

            if (String.isBlank(drvAvailabilityJson) || drvAvailabilityJson == null) {
                result.put('error', 'Driver Availability data is mandatory.');
                return result;
            }
    
            // Parse JSON into a Map
            Map<String, Object> drvDetails = (Map<String, Object>) JSON.deserializeUntyped(drvAvailabilityJson);
    
            Id driverId = (Id) accountId;
            Id applicationId = (Id) contractorId;
            String status = (String) drvDetails.get('status');
            Date fromDate = drvDetails.containsKey('fromDate') && drvDetails.get('fromDate') != null 
                            ? Date.valueOf((String)drvDetails.get('fromDate')) 
                            : null;

            Date toDate =  drvDetails.containsKey('toDate') && drvDetails.get('toDate') != null 
                              ? Date.valueOf((String)drvDetails.get('toDate')) 
                              : null;                           
    
            if (driverId == null) {
                result.put('error', 'Driver Id is required.');
                return result;
            }
            if (String.isBlank(status)) {
                result.put('error', 'Status is required.');
                return result;
            }
            if (fromDate == null) {
                result.put('error', 'From Date is required.');
                return result;
            }
            if (toDate == null) {
                result.put('error', 'To Date is required.');
                return result;
            }

            List<Driver_Availability__c> existing = [
                SELECT Id, From_Date__c, To_Date__c, Application__c
                FROM Driver_Availability__c
                WHERE Application__c = :applicationId
                AND DSP__c = :mainContractorId
                AND (From_Date__c <= :toDate AND To_Date__c >= :fromDate)
            ];

            if (!existing.isEmpty()) {
                result.put('error', 'You already applied leave between these dates.');
                return result;
            }

            List<Rota_Assignment__c> existingRotaRec = [
                SELECT Id, Date__c, Driver__c
                FROM Rota_Assignment__c
                WHERE Application__c = :applicationId
                AND DSP__c = :mainContractorId
                AND Date__c >= :fromDate
                AND Date__c <= :toDate
            ];

            if (!existingRotaRec.isEmpty()) {
                result.put('error', 'We found assigned ROTA jobs for the selected dates. Please remove or reassign those ROTA jobs before applying for leave.');
                return result;
            }

    
            Driver_Availability__c drv = new Driver_Availability__c();
            drv.DSP__c = mainContractorId;
            drv.Driver_Name__c = driverId;
            drv.Application__c = applicationId;
            drv.Status__c = status;
            drv.Reason__c = drvDetails.containsKey('reason') ? (String) drvDetails.get('reason') : null;
            drv.From_Date__c = fromDate;
            drv.To_Date__c = toDate;
    
            insert drv;
    
            Driver_Availability__c insertedRec = [SELECT Id, Name FROM Driver_Availability__c WHERE Id = :drv.Id LIMIT 1];
    
            result.put('recordId', insertedRec.Id);
            result.put('recordName', insertedRec.Name);
            result.put('message', 'Driver Availability created successfully.');
            return result;
        }
        catch (Exception e) {
            String errorMessage = 'Error while creating Driver Availability: ' + e.getMessage();
            errorMessage += ' | Stack Trace: ' + e.getStackTraceString();
            result.put('error', errorMessage);
            return result;
        }
    }

    @AuraEnabled
    public static Map<String, String> checkDriverAvailability(
        Id mainContractorId,
        Id driverAccountId,
        Date currentDate,
        Id contractorId
    ) {
        Map<String, String> response = new Map<String, String>{
            'driverStatus' => 'N/A',
            'reason'       => ''
        };

        if (mainContractorId == null || currentDate == null || contractorId == null) {
            response.put('reason', 'Missing parameters');
            return response;
        }

        Date todayDate = currentDate;

        List<Driver_Availability__c> drvAvailList = [
            SELECT Id, Status__c, Reason__c, From_Date__c, To_Date__c, Application__r.SC_Status__c
            FROM Driver_Availability__c
            WHERE Application__c = :contractorId
            AND DSP__c         = :mainContractorId
            AND From_Date__c  <= :todayDate
            AND (To_Date__c = NULL OR To_Date__c >= :todayDate)
            LIMIT 1
        ];


        if (!drvAvailList.isEmpty()) {
            Driver_Availability__c drv = drvAvailList[0];
            String appStatus = (drv.Application__r != null ? drv.Application__r.SC_Status__c : null);

            // If Application is present and NOT Engaged → treat as N/A
            if (appStatus != null && appStatus != 'Engaged') {
                response.put('driverStatus', 'N/A');
                response.put('reason', 'Application not engaged');
                return response;
            }

            if (drv.Status__c != null) {
                response.put('driverStatus', drv.Status__c);
                response.put('reason', drv.Reason__c == null ? '' : drv.Reason__c);
            } else {
                response.put('driverStatus', 'Available');
                response.put('reason', '');
            }
            return response;
        }

        // No availability record found → check the Application.SC_Status__c
        try {
            Application__c app = [
                SELECT Id, SC_Status__c
                FROM Application__c
                WHERE Id = :contractorId
                LIMIT 1
            ];
            String sc = app.SC_Status__c;
            if (sc == 'Engaged') {
                response.put('driverStatus', 'Available');
                response.put('reason', 'No availability record (Application engaged)');
            } else {
                response.put('driverStatus', 'N/A');
                response.put('reason', 'Application not engaged');
            }
        } catch (Exception ex) {
            System.debug('Error querying Application: ' + ex.getMessage());
            response.put('driverStatus', 'N/A');
            response.put('reason', 'No record found');
        }

        return response;
    }


    
    @AuraEnabled
    public static Map<String, Object> deleteDriverAvailability(Id contractorId, Id driverId, Id availabilityId, Id mainContractorId) {
        Map<String, Object> response = new Map<String, Object>();
        try {
            if (driverId == null || availabilityId == null || mainContractorId == null) {
                response.put('error', 'Driver Id and Availability Id are required.');
                return response;
            }
            Driver_Availability__c drvRec = [
                SELECT Id, Driver_Name__c 
                FROM Driver_Availability__c 
                WHERE Id = :availabilityId 
                AND DSP__c = :mainContractorId
                LIMIT 1
            ];
    
            // if (drvRec.Driver_Name__c != driverId) {
            //     response.put('error', 'Driver Id does not match with the Availability record.');
            //     return response;
            // }
    
            delete drvRec;
            response.put('message', 'Driver Availability record deleted successfully.');
        } catch (Exception e) {
            response.put('error', e.getMessage());
        }
        return response;
    }

//========================= Driver rate Methods ==========================================================//

    @AuraEnabled
    public static Map<String, Object> getDriverRate(Id applicationId, Id mainContractorId, String roleName) {
            Map<String, Object> response = new Map<String, Object>();
            try {
            if(applicationId == null || mainContractorId == null || String.isEmpty(roleName)) {
                response.put('error', 'Application Id, Main Contractor Id and Role Name are required.');
                return response;
            }
            List<Role__c> roleWiseRate = [SELECT Id, Name, Rate__c, Role_Name__c 
                                        FROM Role__c 
                                        WHERE Main_Contractor__c = :mainContractorId
                                        AND Role_Name__c = :roleName
                                        AND Is_Active__c  = true
                                        ORDER BY CreatedDate DESC LIMIT 1];

            if(roleWiseRate.size() > 0) {
                response.put('defaultRate', roleWiseRate[0].Rate__c);
            } else {
                response.put('defaultRate', 0);
            }

            List<Application__c> appList = [SELECT Id, Name, Driver_Rate__c 
                                            FROM Application__c 
                                            WHERE Id = :applicationId
                                            LIMIT 1];
            Decimal driverRateVal = (appList.size() > 0) ? appList[0].Driver_Rate__c : null;                                            
            if (driverRateVal != null) {
                response.put('driverRate', driverRateVal);
            } else {
                response.put('driverRate', null);
            }

            if (driverRateVal != null && driverRateVal != 0) {
                response.put('rateStatus', 'Override');
            }else{
                response.put('rateStatus', 'Default');
            }

        } catch (Exception e) {
            response.put('error', e.getMessage());
        }
        return response;
    }

    @AuraEnabled
    public static Map<String, Object> updateDriverRate(Id applicationId, Id mainContractorId, Decimal driverRate) {

        Map<String, Object> response = new Map<String, Object>();
        try {
            // if(applicationId == null || mainContractorId == null || driverRate == null) {
            //     response.put('error', 'Application Id, Main Contractor Id and Driver Rate are required.');
            //     return response;
            // }
            if(applicationId == null || mainContractorId == null ) {
                response.put('error', 'Application Id, Main Contractor Id and Driver Rate are required.');
                return response;
            }
            if (driverRate != null && driverRate < 0) {
                response.put('error', 'The value provided for the Driver Rate is invalid. It must be greater than zero.');
                return response;
            }

            Application__c appRecord = [
                SELECT Id, Name, Driver_Rate__c 
                FROM Application__c 
                WHERE Id = :applicationId
                LIMIT 1
            ];

            if(appRecord != null) {
                appRecord.Driver_Rate__c = driverRate;
                update appRecord;
                response.put('message', 'Driver Rate updated successfully.');
            } else {
                response.put('error', 'Application not found.');
            }

        } catch (Exception e) {
            response.put('error', e.getMessage());
        }
        return response;
    }

//============================== Driver Avalibility for ROTA ===============================================//
    @AuraEnabled
    public static List<Driver_Availability__c> getDriverAvailabilityROTA(Date fromDate, Date toDate) {
        
        List<Driver_Availability__c> drAvailList = new List<Driver_Availability__c>();
		if (fromDate == null || toDate == null) {
            return drAvailList;
        }
        drAvailList = [SELECT Id, Driver_Name__c, Status__c, Reason__c, From_Date__c, To_Date__c, CreatedDate
                            FROM Driver_Availability__c
                            WHERE From_Date__c <= :toDate
                            AND To_Date__c >= :fromDate
                          ];             
        return drAvailList;
    }

    @AuraEnabled
    public static Map<Id, List<Driver_Availability__c>> getDriverAvailabilityForDrivers(String mainContractorId , List<Id> driverApplicationIds) {
        Map<Id, List<Driver_Availability__c>> result = new Map<Id, List<Driver_Availability__c>>(); 
        if (driverApplicationIds == null || driverApplicationIds.isEmpty() || mainContractorId == null) {
            return result;
        }
        List<Driver_Availability__c> drvAvailabilityList = [
            SELECT Id, Driver_Name__c, Status__c, Reason__c, From_Date__c, To_Date__c, Application__c
                FROM Driver_Availability__c
                WHERE Application__c IN :driverApplicationIds
                AND DSP__c = :mainContractorId
            //     AND From_Date__c <= :toDate
            //     AND To_Date__c >= :fromDate
            // ORDER BY Driver_Name__c, From_Date__c
        ];
        if(drvAvailabilityList.isEmpty()){
            return result;
        }
        for (Driver_Availability__c rec : drvAvailabilityList) {
            if (!result.containsKey(rec.Application__c)) {
                result.put(rec.Application__c, new List<Driver_Availability__c>());
            }
            result.get(rec.Application__c).add(rec);
        } 
        return result;
    }
    



}