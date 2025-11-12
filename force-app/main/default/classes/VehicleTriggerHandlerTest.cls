@isTest
private class VehicleTriggerHandlerTest {
    @testSetup
    static void setupData(){
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        Account mainCont = new Account(Name = 'Main Contractor Test', RecordTypeId = mcRecordType.Id, isBackground_Check__c = true, isToxicology_Validate__c = false);
        insert mainCont;
        
        
        aed0n7__Tax_Legislation__c taxleg = new aed0n7__Tax_Legislation__c(Name = 'test tax', aed0n7__Short_Code__c = 'test');
        insert taxleg;
        
        aed0n7__Company__c comp = new aed0n7__Company__c(
            Name = 'test company',
            aed0n7__Financial_Year_Start_Date__c = Date.today(),
            aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10),
            aed0n7__VAT_Registration_Number__c = 'test111',
            aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly',
            aed0n7__Tax_Legislation__c = taxleg.Id
        );
        insert comp;
        
        aed0n7__Analysis_1__c ana = new aed0n7__Analysis_1__c(Name = 'Test Depot', aed0n7__Company__c = comp.Id, Main_Contractor__c = mainCont.Id);
        insert ana;
        
        Vehicle__c veh1 = new Vehicle__c(
            VIN__c = 'VIN12345',
            Allocated_To__c = mainCont.Id,
            Depot_Location__c = ana.Id,
            Status__c = 'Available',
            Fleet_Status__c = 'Unavailable'
        );
        insert veh1;
        
        Vehicle__c veh2 = new Vehicle__c(
            VIN__c = 'VIN67890',
            Allocated_To__c = mainCont.Id,
            Depot_Location__c = ana.Id,
            Status__c = 'Available',
            Fleet_Status__c = 'Available'
        );
        insert veh2;
        
         Vehicle_Status_History__c hist = new Vehicle_Status_History__c(
            Vehicle__c = veh2.Id,
            Status__c = 'Unavailable',
            Start_Date__c = Date.today(),
            End_Date__c = null
        );
        insert hist;
    }
    
    @isTest
    static void testHandleAfterUpdate_AvailableToUnvailable() {
        
        List<Vehicle__c> vehicles = [SELECT Id, Fleet_Status__c, Notes__c FROM Vehicle__c LIMIT 2];
        Vehicle__c veh1 = vehicles[0];
        Vehicle__c veh2 = vehicles[1];
        
        
        Map<Id, Vehicle__c> oldMap1 = new Map<Id, Vehicle__c>{
            veh1.Id => new Vehicle__c(Id = veh1.Id, Fleet_Status__c = 'Available', Notes__c = 'On Road')
                };
                    Map<Id, Vehicle__c> newMap1 = new Map<Id, Vehicle__c>{
                        veh1.Id => new Vehicle__c(Id = veh1.Id, Fleet_Status__c = 'Unavailable', Notes__c = 'Off Road for maintenance')
                            };
                                
                                Test.startTest();
        VehicleTriggerHandler.handleAfterUpdate(oldMap1, newMap1);
        Test.stopTest();
        
        
    }
    
    @isTest
    static void testHandleAfterUpdate_UnavailableToAvailable() {
        
        List<Vehicle__c> vehicles = [SELECT Id, Fleet_Status__c, Notes__c FROM Vehicle__c LIMIT 2];
        Vehicle__c veh1 = vehicles[0];
        Vehicle__c veh2 = vehicles[1];
        
        
         Map<Id, Vehicle__c> oldMap2 = new Map<Id, Vehicle__c>{
        veh2.Id => new Vehicle__c(Id = veh2.Id, Fleet_Status__c = 'Unavailable', Notes__c = 'Off Road')
    };
    Map<Id, Vehicle__c> newMap2 = new Map<Id, Vehicle__c>{
        veh2.Id => new Vehicle__c(Id = veh2.Id, Fleet_Status__c = 'Available', Notes__c = 'Back On Road')
    };

       
                                Test.startTest();
        VehicleTriggerHandler.handleAfterUpdate(oldMap2, newMap2);
        Test.stopTest();
        
        
    }
    
}