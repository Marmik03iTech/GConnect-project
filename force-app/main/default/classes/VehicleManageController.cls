public without sharing class VehicleManageController {

    @AuraEnabled
    public static Map<String,String> getDSPfromUserId(String userId){
        Id contactId = null;
        User userRec = [Select Id, ContactId from User WHERE Id =: userId LIMIT 1];
        if(String.isNotBlank(userRec.ContactId)){
            contactId = userRec.ContactId;
        }
        if(contactId!= null){
            Map<String,String> returnMap = new Map<String,String>();
            List<Contact> con = [SELECT Id, AccountId, Account.Name  FROM Contact  WHERE Id = :contactId  LIMIT 1];
            if (con[0].AccountId != null && con[0].Account != null) {
                returnMap.put('MCAccountName', con[0].Account.Name);
                returnMap.put('MCAccountId', con[0].AccountId);
                returnMap.put('ContactId', con[0].Id);
            }
            return returnMap;
        }
        return null;
    }
    
    /*@AuraEnabled
    public static List<Vehicle__c> getVehicleDetails(String mainContractorId )
    {
        List<Vehicle__c> vehicleList = new List<Vehicle__c>();
		if(String.isNotBlank(mainContractorId) && String.isNotEmpty(mainContractorId))
        {    
            
            vehicleList = [SELECT Id, Name, VIN__c, Status__c, Reason_Code__c, Notes__c, Depot_Location__r.Name,
                           		Expected_Return_Date__c, Depot_Location__c, Off_Road_Location__c,
                           		IsActive__c, Onboarded_Date__c, Offboarded_Date__c, Fleet_Status__c, 
                           		Allocated_To__c, Allocated_To__r.Name
                           FROM Vehicle__c 
                           WHERE Allocated_To__c = :mainContractorId 
                           ORDER BY CreatedDate DESC
                           ];
        }
        return vehicleList;
    }*/
    @AuraEnabled
    public static List<Map<String, Object>> getVehicleDetails(String mainContractorId) {
        List<Map<String, Object>> resultList = new List<Map<String, Object>>();
        
        if (String.isNotBlank(mainContractorId)) {

            List<Vehicle__c> vehicleList = [
                SELECT Id, Name, VIN__c, Status__c, Reason_Code__c, Notes__c, Depot_Location__r.Name,
                           		Expected_Return_Date__c, Depot_Location__c, Off_Road_Location__c,
                           		IsActive__c, Onboarded_Date__c, Offboarded_Date__c, Fleet_Status__c, 
                           		Allocated_To__c, Allocated_To__r.Name
                    FROM Vehicle__c 
                    WHERE Allocated_To__c = :mainContractorId
                    ORDER BY CreatedDate DESC
                ];
            
            if (!vehicleList.isEmpty()) {
                Set<Id> vehicleIds = new Set<Id>();
                for (Vehicle__c v : vehicleList) {
                    vehicleIds.add(v.Id);
                }

                Map<Id, List<Vehicle__History>> vehicleHistoryMap = new Map<Id, List<Vehicle__History>>();
                for (Vehicle__History Vehiclehistory : [
                    SELECT ParentId, CreatedDate, OldValue, NewValue 
                    FROM Vehicle__History
                    WHERE Field = 'Depot_Location__c' 
                    AND DataType = 'Text'
                    AND ParentId IN :vehicleIds
                    ORDER BY CreatedDate DESC
                ]) {
                    if (!vehicleHistoryMap.containsKey(Vehiclehistory.ParentId)) {
                        vehicleHistoryMap.put(Vehiclehistory.ParentId, new List<Vehicle__History>());
                    }
                    vehicleHistoryMap.get(Vehiclehistory.ParentId).add(Vehiclehistory);
                }

                for (Vehicle__c Vehicle : vehicleList) {
                    Map<String, Object> recordData = new Map<String, Object>();
                    recordData.put('vehicle', Vehicle);
                    recordData.put('history', vehicleHistoryMap.containsKey(Vehicle.Id) 
                                   ? vehicleHistoryMap.get(Vehicle.Id) 
                                   : new List<Vehicle__History>());
                    resultList.add(recordData);
                }
            }
        }
        return resultList;
    }
    
    
  
    
    @AuraEnabled
    public static Map<String, Object> createVehicleRecord(String vehicleDetailsJson, String mainContractorId){
        Map<String,String> resultMap = new Map<String,String>();
        try {
            
            if (String.isBlank(mainContractorId)) {
                resultMap.put('error', 'Main Contractor Id is not found.');
                return resultMap;
            }
            if (vehicleDetailsJson == null) {
                resultMap.put('error', 'Vehicle data is mandatory.');
                return resultMap;
            }
            Map<String, Object> vehicleDetails = (Map<String, Object>) JSON.deserializeUntyped(vehicleDetailsJson);
            if(!vehicleDetails.containsKey('vinNumber') || vehicleDetails.get('vinNumber') == null){
                resultMap.put('validError', 'Vehicle Identification Number is mandatory.');
                return resultMap;
            }
            String vinNumber = vehicleDetails.containsKey('vinNumber') ? (String) vehicleDetails.get('vinNumber') : null; 
            // if(vinNumber!= null){
            //     List<Vehicle__c> existingVehicleList = [SELECT Id from Vehicle__c where VIN__c = :vinNumber];
            //     if(existingVehicleList.size() > 0){
            //         resultMap.put('validError', 'A vehicle with the same VIN is already exists.');
            //     	return resultMap;
            //     }
            // }
            if (vinNumber != null) {
                List<Vehicle__c> existingVehicleList = [
                    SELECT Id, Allocated_To__c 
                    FROM Vehicle__c 
                    WHERE VIN__c = :vinNumber
                    //LIMIT 10
                ];

                if (!existingVehicleList.isEmpty()) {
                    Boolean sameContractor = false;
                    Boolean differentContractor = false;

                    for (Vehicle__c veh : existingVehicleList) {
                        if (veh.Allocated_To__c == mainContractorId) {
                            sameContractor = true;
                        } else {
                            differentContractor = true;
                        }
                    }

                    if (sameContractor) {
                        resultMap.put('validError', 'A vehicle with the same VIN already exists.');
                        return resultMap;
                    } 
                    else if (differentContractor) {
                        resultMap.put('validError', 'Something wrong with this Vehicle, please contact Admin.');
                        return resultMap;
                    }
                }
            }

            Vehicle__c newVehicle = new Vehicle__c();
                newVehicle.Allocated_To__c = mainContractorId;
                newVehicle.Depot_Location__c = vehicleDetails.containsKey('depot') ? (Id) vehicleDetails.get('depot') : null; 
                newVehicle.VIN__c = vinNumber; 
                newVehicle.Status__c = 'Available';
                newVehicle.Fleet_Status__c = 'Available';
            	// if(newVehicle.Status__c == 'Off Road'){
                //     if(!vehicleDetails.containsKey('reasonCode') || vehicleDetails.get('reasonCode') == null){
                //         resultMap.put('error', 'Reason Code is mandatory.');
                // 		return resultMap;
                //     }
                //     newVehicle.Reason_Code__c = vehicleDetails.containsKey('reasonCode') && vehicleDetails.get('reasonCode') != null ? 
                //         						(String) vehicleDetails.get('reasonCode') : null;
                //     newVehicle.Expected_Return_Date__c = vehicleDetails.containsKey('expRetDate') && vehicleDetails.get('expRetDate') != null 
                //                                             ? Date.valueOf((String)vehicleDetails.get('expRetDate')) : null;
                //     newVehicle.Off_Road_Location__c = vehicleDetails.containsKey('offRoadLoc') && vehicleDetails.get('offRoadLoc') != null ? 
                //         						(String) vehicleDetails.get('offRoadLoc') : null;
                // }
            	// 
            	// newVehicle.IsActive__c = vehicleDetails.containsKey('isActive') ? (Boolean) vehicleDetails.containsKey('isActive') : false;
                newVehicle.Onboarded_Date__c = Date.today();
            	newVehicle.Notes__c = vehicleDetails.containsKey('notes') && vehicleDetails.get('notes') != null ?
										 (String) vehicleDetails.get('notes') : null;
            
            insert newVehicle;
            
            return resultMap;
        }catch (Exception e) {
            String errorMessage = 'Error while onboarding the Vehicle: ' + e.getMessage();
            errorMessage += ' | Stack Trace: ' + e.getStackTraceString();
            resultMap.put('error', errorMessage);
            return resultMap;
        }
    }
    
    @AuraEnabled
    public static String updateVehicle(String recordId, String vehicleDetailsJson, String mainContractorId) {
        try {
            if (String.isBlank(recordId)) {
                return 'Vehicle record Id is mandatory.';
            }
            if (String.isBlank(mainContractorId)) {
                return 'Main Contractor Id is not found.';
            }
            if (String.isBlank(vehicleDetailsJson)) {
                return 'Vehicle data is mandatory.';
            }
    
            Map<String, Object> vehicleDetails = (Map<String, Object>) JSON.deserializeUntyped(vehicleDetailsJson);
    
            Vehicle__c existingVehicle = [
                SELECT Id, Allocated_To__c, Depot_Location__c, VIN__c, Status__c, Fleet_Status__c,
                       Reason_Code__c, Expected_Return_Date__c, Off_Road_Location__c,
                       Onboarded_Date__c, IsActive__c, Notes__c
                FROM Vehicle__c
                WHERE Id = :recordId 
				AND Allocated_To__c = :mainContractorId
            ];
    
            // Update fields
            existingVehicle.Depot_Location__c = vehicleDetails.containsKey('depot') ? (Id) vehicleDetails.get('depot') : existingVehicle.Depot_Location__c;
            existingVehicle.VIN__c = vehicleDetails.containsKey('vinNumber') ? (String) vehicleDetails.get('vinNumber') : existingVehicle.VIN__c;
            // existingVehicle.Status__c = vehicleDetails.containsKey('status') ? (String) vehicleDetails.get('status') : existingVehicle.Status__c;
    
            if (existingVehicle.Fleet_Status__c == 'Unavailable') {
                existingVehicle.Reason_Code__c = vehicleDetails.containsKey('reasonCode') || vehicleDetails.get('reasonCode') != null 
                                                            ? (String) vehicleDetails.get('reasonCode') : existingVehicle.Reason_Code__c;
                existingVehicle.Expected_Return_Date__c = vehicleDetails.containsKey('expRetDate') && vehicleDetails.get('expRetDate') != null
                                                            ? Date.valueOf((String) vehicleDetails.get('expRetDate')) : existingVehicle.Expected_Return_Date__c;
                existingVehicle.Off_Road_Location__c = vehicleDetails.containsKey('offRoadLoc') ? (String) vehicleDetails.get('offRoadLoc') : existingVehicle.Off_Road_Location__c;
                existingVehicle.Offboarded_Date__c = Date.today();
            } else {
                // clear off-road fields if status is On Road
                existingVehicle.Reason_Code__c = null;
                existingVehicle.Expected_Return_Date__c = null;
                existingVehicle.Off_Road_Location__c = null;
                existingVehicle.Offboarded_Date__c = null;
            }
    
            // existingVehicle.IsActive__c = vehicleDetails.containsKey('isActive') ? (Boolean) vehicleDetails.get('isActive') : existingVehicle.IsActive__c;
            existingVehicle.Notes__c = vehicleDetails.containsKey('notes') ? (String) vehicleDetails.get('notes') : existingVehicle.Notes__c;
    
            update existingVehicle;
    
            return 'SUCCESS';
        } catch (DmlException dmlEx) {
            // Known duplicate VIN error
            if (dmlEx.getDmlType(0) == StatusCode.DUPLICATE_VALUE) {
                return 'A vehicle with the same Vehicle Identification Number already exists.';
            }
            return 'Unable to update the vehicle. ' + dmlEx.getMessage();
        }catch (Exception e) {
            return 'Error while updating the Vehicle: ' + e.getMessage() + ' | Stack Trace: ' + e.getStackTraceString();
        }
    }
    
    @AuraEnabled
    public static String updateOffOnBoardVehicle(Id recordId, Id mainContractorId, String currentStatus, String vehicleDetailsJson) {
        try {
            if (String.isBlank(recordId)) {
                return 'Vehicle record Id is required.';
            }
            Map<String, Object> vehicleDetails = vehicleDetailsJson != null ? (Map<String, Object>) JSON.deserializeUntyped(vehicleDetailsJson)
                                                    : new Map<String, Object>();
            
            Vehicle__c vehicle = [
                SELECT Id, Status__c, IsActive__c, Offboarded_Date__c, Allocated_To__c, Onboarded_Date__c, Fleet_Status__c,
                            Off_Road_Location__c, Reason_Code__c, Expected_Return_Date__c,Notes__c
                FROM Vehicle__c 
				WHERE Id = :recordId AND Allocated_To__c = :mainContractorId LIMIT 1
            ];
            if(vehicle == null ){
                return 'Vehicle record not found.';
            }
            
            if(currentStatus == 'Unavailable'){
                vehicle.Fleet_Status__c = 'Available';
                vehicle.Reason_Code__c = null;
                vehicle.Expected_Return_Date__c = null;
                vehicle.Off_Road_Location__c = null;
                vehicle.Offboarded_Date__c =null;
                vehicle.Onboarded_Date__c = Date.today();
            }else{
                vehicle.Fleet_Status__c = 'Unavailable';
                vehicle.Reason_Code__c = vehicleDetails != null && vehicleDetails.containsKey('reasonCode') && vehicleDetails.get('reasonCode') != null 
                                                            ? (String) vehicleDetails.get('reasonCode') : vehicle.Reason_Code__c;
                vehicle.Expected_Return_Date__c = vehicleDetails != null && vehicleDetails.containsKey('expRetDate') && vehicleDetails.get('expRetDate') != null
                                                            ? Date.valueOf((String) vehicleDetails.get('expRetDate')) : vehicle.Expected_Return_Date__c;
                vehicle.Off_Road_Location__c = vehicleDetails != null && vehicleDetails.containsKey('offRoadLoc') && vehicleDetails.get('offRoadLoc') != null 
                                                            ? (String) vehicleDetails.get('offRoadLoc') : vehicle.Off_Road_Location__c;
                vehicle.Notes__c = vehicleDetails != null && vehicleDetails.containsKey('notes') && vehicleDetails.get('notes') != null
                                                            ? (String) vehicleDetails.get('notes') : vehicle.Notes__c;                                            
                vehicle.Offboarded_Date__c = Date.today();
            }
    
            update vehicle;
    
            return 'SUCCESS';
        } catch (Exception e) {
            return 'Error while off-boarding Vehicle: ' + e.getMessage();
        }
    }

    @AuraEnabled
    public static List<Vehicle_Status_History__c> getVehicleHistory(Id vehicleId) {
        return [
            SELECT Name, Vehicle__c, Vehicle__r.VIN__c, Status__c, Reason_Code__c, Start_Date__c, End_Date__c, Notes__c
            FROM Vehicle_Status_History__c
            WHERE Vehicle__c = :vehicleId
            ORDER BY Start_Date__c 
        ];
    }

    @AuraEnabled
    public static Map<Id, String> getVehicleFleetStatus(String mainContractorId, String depotId) {
        Map<Id, String> vehicleMap = new Map<Id, String>();
    
        List<Vehicle__c> vehicleList = [
            SELECT Id, Fleet_Status__c
            FROM Vehicle__c 
            WHERE Allocated_To__c = :mainContractorId
        ];

        for (Vehicle__c vehicleRec : vehicleList) {
            vehicleMap.put(vehicleRec.Id, vehicleRec.Fleet_Status__c);
        }

        return vehicleMap;
    }

    
    
}