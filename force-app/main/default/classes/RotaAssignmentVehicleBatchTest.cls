@IsTest
private class RotaAssignmentVehicleBatchTest {

    @TestSetup
    static void setupData() {
        // --------- Record Type Setup ---------
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
        System.assertEquals(3, recordTypeMap.size(), 'Record Types must exist');

        // --------- Account Setup ---------
        Account mainContractor = new Account(
            Name = 'Test Main Contractor',
            RecordTypeId = recordTypeMap.get('Main_Contractor'),
            isBackground_Check__c = true,
            isToxicology_Validate__c = false
        );
        insert mainContractor;

        Account endUser = new Account(
            Name = 'Test End User',
            RecordTypeId = recordTypeMap.get('End_User'),
            Depot_logo__c = 'testLogo'
        );
        insert endUser;

        Account client = new Account(
            Name = 'Test Client Account',
            RecordTypeId = recordTypeMap.get('Client'),
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id
        );
        insert client;

        // --------- Related Custom Objects ---------
        aed0n7__Tax_Legislation__c taxLeg = new aed0n7__Tax_Legislation__c(
            Name = 'Test Tax',
            aed0n7__Short_Code__c = 'TEST'
        );
        insert taxLeg;

        aed0n7__Company__c company = new aed0n7__Company__c(
            Name = 'Test Company',
            aed0n7__Financial_Year_Start_Date__c = Date.today(),
            aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10),
            aed0n7__VAT_Registration_Number__c = 'VAT123',
            aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly',
            aed0n7__Tax_Legislation__c = taxLeg.Id
        );
        insert company;

        aed0n7__Analysis_1__c analysis = new aed0n7__Analysis_1__c(
            Name = 'Depot Analysis',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert analysis;

        // --------- Vehicle Setup ---------
        List<Vehicle__c> vehicles = new List<Vehicle__c>();
        for (Integer i = 1; i <= 5; i++) {
            vehicles.add(new Vehicle__c(
                //Name = 'Vehicle ' + i,
                Depot_Location__c = analysis.Id,
                Allocated_To__c = mainContractor.Id,
                Fleet_Status__c = 'Available',
                Status__c = 'Available'
            ));
        }
        insert vehicles;

        // --------- Rota Assignment Setup ---------
        Date weekStart = Date.newInstance(2025, 10, 5);
        Date weekEnd   = Date.newInstance(2025, 10, 11);

        // Yesterday’s rota assignments
        List<Rota_Assignment__c> prevDayRota = new List<Rota_Assignment__c>();
        for (Vehicle__c v : vehicles) {
            prevDayRota.add(new Rota_Assignment__c(
                Vehicle__c = v.Id,
                Week_Start_Date__c = weekStart,
                Week_End_Date__c = weekEnd,
                Depot__c = analysis.Id,
                End_User__c = endUser.Id,
                Driver__c = client.Id,
                DSP__c = mainContractor.Id,
                Date__c = Date.today().addDays(-1)
            ));
        }
        insert prevDayRota;

        // Today’s rota assignments
        List<Rota_Assignment__c> todayRota = new List<Rota_Assignment__c>();
        for (Vehicle__c v : vehicles) {
            todayRota.add(new Rota_Assignment__c(
                Vehicle__c = v.Id,
                Week_Start_Date__c = weekStart,
                Week_End_Date__c = weekEnd,
                Depot__c = analysis.Id,
                End_User__c = endUser.Id,
                Driver__c = client.Id,
                DSP__c = mainContractor.Id,
                Date__c = Date.today()
            ));
        }
        insert todayRota;
    }

    // --------- TEST: Batch Execution ---------
    @IsTest
    static void testBatchExecution() {
        Test.startTest();
        Database.executeBatch(new RotaAssignmentVehicleBatch(), 5);
        Test.stopTest();

        // Validate: Vehicles should be Allocated for today
        for (Vehicle__c v : [SELECT Id, Status__c FROM Vehicle__c]) {
            System.assertEquals('Allocated', v.Status__c, 'Vehicle should be allocated for today');
        }
    }

    // --------- TEST: Scheduled Execution ---------
    @IsTest
    static void testSchedulableExecution() {
        Test.startTest();
        String cronExp = '0 0 0 * * ?';
        System.schedule('TestRotaAssignmentVehicleBatch', cronExp, new RotaAssignmentVehicleBatch());
        Test.stopTest();

        for (Vehicle__c v : [SELECT Id, Status__c FROM Vehicle__c]) {
            System.assertEquals('Allocated', v.Status__c, 'Vehicle should be allocated for today via schedule');
        }
    }

    // --------- TEST: Empty Batch ---------
    @IsTest
    static void testEmptyBatch() {
        // Delete today’s Rota assignments
        delete [SELECT Id FROM Rota_Assignment__c WHERE Date__c = TODAY];

        Test.startTest();
        Database.executeBatch(new RotaAssignmentVehicleBatch(), 5);
        Test.stopTest();

        // Verify Vehicles unaffected
        System.assertEquals(5, [SELECT COUNT() FROM Vehicle__c], 'Vehicles should remain intact');
    }
}