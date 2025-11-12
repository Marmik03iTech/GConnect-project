public class VehicleTriggerHandler {

    // Handle After Insert
    public static void handleAfterInsert(List<Vehicle__c> newList) {
        // List<Vehicle_Status_History__c> historiesToInsert = new List<Vehicle_Status_History__c>();

        // for(Vehicle__c Vehicle : newList){
        //     if(Vehicle.Fleet_Status__c == 'Unavailable'){  // New vehicle Off Road
        //         historiesToInsert.add(new Vehicle_Status_History__c(
        //             Vehicle__c = Vehicle.Id,
        //             Status__c = Vehicle.Fleet_Status__c,
        //             Reason_Code__c = Vehicle.Reason_Code__c,
        //             Start_Date__c = System.now(),
        //             End_Date__c = null,
        //             Notes__c = Vehicle.Notes__c
        //         ));
        //     }
        // }

        // if(!historiesToInsert.isEmpty()){
        //     insert historiesToInsert;
        // }
    }

    // Handle After Update
     public static void handleAfterUpdate(Map<Id, Vehicle__c> oldMap, Map<Id, Vehicle__c> newMap) {
        List<Vehicle_Status_History__c> historiesToInsert = new List<Vehicle_Status_History__c>();
        List<Vehicle_Status_History__c> historiesToUpdate = new List<Vehicle_Status_History__c>();

        Set<Id> vehicleIds = new Set<Id>();

        // Collect vehicles where status changed
        for (Id vehicleId : newMap.keySet()) {
            Vehicle__c oldVehicle = oldMap.get(vehicleId);
            Vehicle__c newVehicle = newMap.get(vehicleId);

            // Case: On Road -> Off Road
            if (oldVehicle.Fleet_Status__c == 'Available' && newVehicle.Fleet_Status__c == 'Unavailable' 
                    && oldVehicle.Fleet_Status__c != newVehicle.Fleet_Status__c) {
                historiesToInsert.add(new Vehicle_Status_History__c(
                    Vehicle__c   = newVehicle.Id,
                    Status__c    = newVehicle.Fleet_Status__c,
                    Reason_Code__c = newVehicle.Reason_Code__c,
                    Start_Date__c = System.now(),
                    End_Date__c   = null,
                    Notes__c      = newVehicle.Notes__c
                ));
            }

            // Case: Off Road -> On Road
            if (oldVehicle.Fleet_Status__c == 'Unavailable' && newVehicle.Fleet_Status__c == 'Available' 
                    && oldVehicle.Fleet_Status__c != newVehicle.Fleet_Status__c) {
                vehicleIds.add(newVehicle.Id);
            }
        }

        // Query open histories (where End_Date__c is NULL)
        if (!vehicleIds.isEmpty()) {
            for (Vehicle_Status_History__c historyRec : [
                SELECT Id, Vehicle__c 
                FROM Vehicle_Status_History__c
                WHERE Vehicle__c IN :vehicleIds
                AND End_Date__c = null
            ]) {
                Vehicle__c vehicleRec = newMap.get(historyRec.Vehicle__c);
                historyRec.End_Date__c = System.now();
                historyRec.Status__c   = vehicleRec.Fleet_Status__c;
                historyRec.Notes__c    = vehicleRec.Notes__c;
                historiesToUpdate.add(historyRec);
            }
        }

        if (!historiesToInsert.isEmpty()) {
            insert historiesToInsert;
        }
        if (!historiesToUpdate.isEmpty()) {
            update historiesToUpdate;
        }
    }
}