@isTest
private class RotaAssignmentTriggerHandlerTest {
    @testSetup
    static void setupData(){
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
        RecordType cuRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        
        Account mainCont = new Account(Name = 'Main Contractor Test', RecordTypeId = mcRecordType.Id, isBackground_Check__c = true, isToxicology_Validate__c = false);
        insert mainCont;
        
        Account euAccount = new Account(Name = 'End User Test', RecordTypeId = euRecordType.Id, Depot_logo__c = 'logo_end_user');
        insert euAccount;
        
        Account testAccount = new Account(Name = 'Test Account', RecordTypeId = cuRecordType.Id, Main_Contractor__c = mainCont.Id, End_User__c = euAccount.Id, SC_Status__c = 'Engaged');
        insert testAccount;
        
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
            Fleet_Status__c = 'Available'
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
        
        Application__c app = new Application__c(
            Gconnect_Account__c = testAccount.Id,
            First_Name__c = 'Test',
            Main_Contractor__c = mainCont.Id,
            Last_Name__c = 'Account',
            Email__c = 'john.doe@test.com',
            EncryptedKey__c = 'key123'
        );
        insert app;
        
        
        Rota_Assignment__c ra1 = new Rota_Assignment__c(
            Vehicle__c = veh1.Id,
            Week_End_Date__c = Date.newInstance(2025, 10, 11),
            Week_Start_Date__c= Date.newInstance(2025, 10, 5),
            Depot__c = ana.Id,
            End_User__c = euAccount.Id,
            Driver__c =  testAccount.Id,
            DSP__c = mainCont.Id,
            Date__c = Date.today()
            
        );
        insert ra1;
        
        Rota_Assignment__c ra2 = new Rota_Assignment__c(
            Vehicle__c = veh2.Id,
            Week_End_Date__c = Date.newInstance(2025, 10, 11),
            Week_Start_Date__c= Date.newInstance(2025, 10, 5),
            Depot__c = ana.Id,
            End_User__c = euAccount.Id,
            Driver__c =  testAccount.Id,
            DSP__c = mainCont.Id,
            Date__c = Date.today()
            
        );
        insert ra2;
        
        Vehicle_Status_History__c hist = new Vehicle_Status_History__c(
            Vehicle__c = veh2.Id,
            Status__c = 'Unavailable',
            Start_Date__c = Date.today(),
            End_Date__c = null
        );
        insert hist;
    }
    
    @isTest
    static void TestHandleAfterInsert_Available() {
        Vehicle__c vc = [SELECT id,Fleet_Status__c from Vehicle__c where VIN__c ='VIN12345' limit 1 ];
        
        List<Rota_Assignment__c> ra = [SELECT id, Vehicle__c, Vehicle__r.Fleet_Status__c, Date__c  from Rota_Assignment__c where Vehicle__c =: vc.id ];
        Test.startTest(); 
        RotaAssignmentTriggerHandler.handleAfterInsert(ra);
        Test.stopTest();
        
    }
    
    @isTest
    static void TestHandleAfterUpdate_Available(){
        List<Vehicle__c> vehicles = [SELECT Id, Fleet_Status__c FROM Vehicle__c WHERE VIN__c IN ('VIN12345','VIN67890')];

        Vehicle__c oldVehicle = vehicles[0];
        Vehicle__c newVehicle = vehicles[1];
        
        // Get a rota record that currently uses oldVehicle
        Rota_Assignment__c rota = [SELECT Id, Vehicle__c,Vehicle__r.Fleet_Status__c,Vehicle__r.VIN__c,  Date__c FROM Rota_Assignment__c WHERE Vehicle__c = :oldVehicle.Id LIMIT 1];

        // Create simulated old and new versions of the rota
        Map<Id, Rota_Assignment__c> oldMap = new Map<Id, Rota_Assignment__c>{
            rota.Id => new Rota_Assignment__c(
                Id = rota.Id,
                Vehicle__c = oldVehicle.Id,
                Date__c = Date.today()
            )
                };
                    
                    Map<Id, Rota_Assignment__c> newMap = new Map<Id, Rota_Assignment__c>{
                        rota.Id => new Rota_Assignment__c(
                            Id = rota.Id,
                            Vehicle__c = newVehicle.Id,
                            Date__c = Date.today()
                        )
                            };
                                
                                
                                Test.startTest();
        RotaAssignmentTriggerHandler.handleAfterUpdate(oldMap, newMap);
        Test.stopTest();
    }
    
}