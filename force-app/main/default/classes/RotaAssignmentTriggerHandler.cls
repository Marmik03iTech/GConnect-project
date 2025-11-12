public class RotaAssignmentTriggerHandler {

    // Handle After Insert
    public static void handleAfterInsert(List<Rota_Assignment__c> newList) {
        List<Vehicle__c> vehiclesToUpdate = new List<Vehicle__c>();
        Date todayDate = Date.today();
        
        // Collect all Vehicle IDs from the new Rota Assignments
        Set<Id> vehicleIds = new Set<Id>();
        for (Rota_Assignment__c rota : newList) {
            if (rota.Vehicle__c != null && rota.Date__c == todayDate) {
                vehicleIds.add(rota.Vehicle__c);
            }
        }
        
        // Query Vehicles only once
        Map<Id, Vehicle__c> vehicleMap = new Map<Id, Vehicle__c>();
        if(!vehicleIds.isEmpty()){
            for(Vehicle__c vehRec : [SELECT Id, Status__c FROM Vehicle__c WHERE Id IN :vehicleIds]){
				vehicleMap.put(vehRec.Id, vehRec);                
            }
        }
        
        // Loop again to decide which to update
        if(!vehicleMap.isEmpty()){
        	for (Rota_Assignment__c rota : newList) {
                Vehicle__c veh = vehicleMap.get(rota.Vehicle__c);
                if (veh != null && veh.Status__c == 'Available') {
                    veh.Status__c = 'Allocated';
                    vehiclesToUpdate.add(veh);
                }
            }    
        }
        
        
        // Update once at the end
        if (!vehiclesToUpdate.isEmpty()) {
            update vehiclesToUpdate;
        }
    }
    
    public static void handleAfterUpdate(Map<Id, Rota_Assignment__c> oldMap,
                                         Map<Id, Rota_Assignment__c> newMap) {
            Date todayDate = Date.today();

            Set<Id> oldVehicleIds = new Set<Id>();
            Set<Id> newVehicleIds = new Set<Id>();
        
            // Collect old/new vehicle IDs only when changed
            for (Id rotaId : newMap.keySet()) {
                Rota_Assignment__c oldRota = oldMap.get(rotaId);
                Rota_Assignment__c newRota = newMap.get(rotaId);
                
                if (oldRota.Vehicle__c != null && (oldRota.Vehicle__c != newRota.Vehicle__c || oldRota.Date__c != newRota.Date__c)) {
                    oldVehicleIds.add(oldRota.Vehicle__c);
                    if (newRota.Vehicle__c != null && newRota.Date__c == todayDate) newVehicleIds.add(newRota.Vehicle__c);
                }
            }
        
            Set<Id> allVehicleIds = new Set<Id>();
            allVehicleIds.addAll(oldVehicleIds);
            allVehicleIds.addAll(newVehicleIds);
        
            if (allVehicleIds.isEmpty()) return;
        
            Map<Id, Vehicle__c> vehicleMap = new Map<Id, Vehicle__c>(
                [SELECT Id, Status__c, Fleet_Status__c FROM Vehicle__c WHERE Id IN :allVehicleIds]
            );
        
            List<Vehicle__c> vehiclesToUpdate = new List<Vehicle__c>();
        
            // Make old vehicles Available
            if(!oldVehicleIds.isEmpty()){
            	for (Id oldVehId : oldVehicleIds) {
                    Vehicle__c veh = vehicleMap.get(oldVehId);
                    if (veh != null && veh.Status__c != 'Available') {
                        veh.Status__c = 'Available';
                        vehiclesToUpdate.add(veh);
                    }
                }    
            }
            
        
            // Allocate new vehicles (today only, and only if Fleet_Status is Available)
            if(!newVehicleIds.isEmpty()){
                for (Id newVehId : newVehicleIds) {
                    Vehicle__c veh = vehicleMap.get(newVehId);
                    if (veh != null && veh.Fleet_Status__c == 'Available' && veh.Status__c != 'Allocated') {
                        veh.Status__c = 'Allocated';
                        vehiclesToUpdate.add(veh);
                    }
                }
            } 
        
            if (!vehiclesToUpdate.isEmpty()) {
                update vehiclesToUpdate;
            }
         }
 
}