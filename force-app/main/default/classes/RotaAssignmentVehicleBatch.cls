global class RotaAssignmentVehicleBatch  implements Database.Batchable<SObject>, Database.Stateful, Schedulable {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {

        Metadata_Control__c config = Metadata_Control__c.getInstance();
        // Skip Batch method if rota functionality is disabled
        if (config != null && config.ROTA_Functionality_Disabled__c) {
           return Database.getQueryLocator('SELECT Id FROM Rota_Assignment__c WHERE Id = null');
        }

        return Database.getQueryLocator([SELECT Id, Vehicle__c, Vehicle__r.Fleet_Status__c, Vehicle__r.Status__c, Date__c 
                                         	FROM Rota_Assignment__c 
                                         WHERE Date__c = TODAY 
                                         	AND Vehicle__c != null 
                                         	AND vehicle__r.Fleet_Status__c  = 'Available'
                                         ORDER BY CreatedDate ]);
    }

    global void execute(Database.BatchableContext bc, List<Rota_Assignment__c> rotaAssignmentList) {
        
        if(!rotaAssignmentList.isEmpty()){
        	
            // Update previous date status of vehicle -------------------------------------
            Set<Id> prevVehicleIdSet = new Set<Id>();
            List<Vehicle__c> updatePrevVehicleList = new List<Vehicle__c>();
            List<Rota_Assignment__c> previousDayROTAList = [SELECT Id, Vehicle__c, Vehicle__r.Fleet_Status__c, Vehicle__r.Status__c, Date__c 
                                         	FROM Rota_Assignment__c 
                                         WHERE Date__c = YESTERDAY  
                                         	AND Vehicle__c != null 
                                         	AND vehicle__r.Fleet_Status__c  = 'Available'
											AND vehicle__r.Status__c  = 'Allocated'                                                            
                                         ORDER BY CreatedDate ];
            for (Rota_Assignment__c porevRotaRec : previousDayROTAList) {
                prevVehicleIdSet.add(porevRotaRec.Vehicle__c);
            }
            if(!prevVehicleIdSet.isEmpty()){
                for (Vehicle__c vehRec : [SELECT Id, Fleet_Status__c, Status__c FROM Vehicle__c WHERE Id IN :prevVehicleIdSet]) {
                    vehRec.Status__c = 'Available'; 
                    updatePrevVehicleList.add(vehRec);
                }
            }
            if(!updatePrevVehicleList.isEmpty()){
                update updatePrevVehicleList;
            }
            
            
            // Update current date status of Vehicle -------------------------------------------
            List<Vehicle__c> updateCurrentVehicleList = new List<Vehicle__c>();
        	Set<Id> vehicleIdSet = new Set<Id>();
            for (Rota_Assignment__c raRec : rotaAssignmentList) {
                vehicleIdSet.add(raRec.Vehicle__c);
            }
            if(!vehicleIdSet.isEmpty()){
                for (Vehicle__c vehRec : [SELECT Id, Fleet_Status__c, Status__c FROM Vehicle__c WHERE Id IN :vehicleIdSet]) {
                    vehRec.Status__c = 'Allocated'; 
                    updateCurrentVehicleList.add(vehRec);
                }
            }
            
            if (!updateCurrentVehicleList.isEmpty()) {
                update updateCurrentVehicleList;
            }
            
        }
    }

    global void finish(Database.BatchableContext bc) {
        System.debug(' RotaAssignmentVehicleAllocationJob completed: Allocations updated for today.');
    }

    // ---------------- SCHEDULABLE ----------------
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new RotaAssignmentVehicleBatch());
    }
}