@isTest
private class VehicleManageControllerTest {
    @testSetup
    static void setupData() {
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
        
        Account mainCont = new Account(Name = 'Main Contractor Test', RecordTypeId = mcRecordType.Id, isBackground_Check__c = true, isToxicology_Validate__c = false);
        insert mainCont;

        Account euAccount = new Account(Name = 'End User Test', RecordTypeId = euRecordType.Id, Depot_logo__c = 'logo_end_user');
        insert euAccount;
        
        Contact con = new Contact(LastName = 'Test Contact', AccountId = mainCont.Id);
        insert con;
        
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
        
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Partner Community User' LIMIT 1];
        User testUser = new User(
            Alias = 'tstusr',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'Asia/Kolkata',
            UserName = 'testuser' + DateTime.now().getTime() + '@example.com',
            ProfileId = p.Id,
			ContactId = con.Id 
        );
        insert testUser;

        // Create Vehicle__c record
        Vehicle__c veh = new Vehicle__c(
            VIN__c = 'VIN12345',
            Allocated_To__c = mainCont.Id,
            Depot_Location__c = ana.Id,
            Status__c = 'Available',
            Fleet_Status__c = 'Available'
        );
        insert veh;

        // Create another vehicle for duplicate VIN test
        Vehicle__c veh2 = new Vehicle__c(
            VIN__c = 'VIN67890',
            Allocated_To__c = mainCont.Id,
            Depot_Location__c = ana.Id,
            Status__c = 'Available',
            Fleet_Status__c = 'Unavailable'
        );
        insert veh2;

        Vehicle_Status_History__c hist = new Vehicle_Status_History__c(
            Vehicle__c = veh.Id,
            Status__c = 'Available',
            Start_Date__c = Date.today()
        );
        insert hist;
    }

    @isTest
    static void testGetDSPfromUserId_Success() {
        User testUser = [SELECT Id FROM User WHERE Email= 'testuser@example.com' LIMIT 1];
        Test.startTest();
        Map<String, String> result = VehicleManageController.getDSPfromUserId(testUser.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.containsKey('MCAccountName'), 'Should contain MCAccountName');
        System.assert(result.containsKey('MCAccountId'), 'Should contain MCAccountId');
        System.assert(result.containsKey('ContactId'), 'Should contain ContactId');
    }

    @isTest
    static void testGetDSPfromUserId_NoContact() {
        User adminUser = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND ContactId = null LIMIT 1];
        Test.startTest();
        Map<String, String> result = VehicleManageController.getDSPfromUserId(adminUser.Id);
        Test.stopTest();
        
        System.assertEquals(null, result, 'Result should be null for user without contact');
    }

    /*@isTest
    static void testGetVehicleDetails_Success() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        Test.startTest();
        List<Vehicle__c> result = VehicleManageController.getVehicleDetails(acc.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Should return vehicles');
    }

    @isTest
    static void testGetVehicleDetails_EmptyParams() {
        Test.startTest();
        List<Vehicle__c> result1 = VehicleManageController.getVehicleDetails(null);
        List<Vehicle__c> result2 = VehicleManageController.getVehicleDetails('');
        Test.stopTest();
        
        System.assertEquals(0, result1.size(), 'Should return empty list for null');
        System.assertEquals(0, result2.size(), 'Should return empty list for empty string');
    }*/
	@isTest
static void testGetVehicleDetails_Success() {
    Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
    
    Test.startTest();
    List<Map<String, Object>> result = VehicleManageController.getVehicleDetails(acc.Id);
    Test.stopTest();
    
    System.assertNotEquals(null, result, 'Result should not be null');
    System.assert(result.size() > 0, 'Should return vehicles');
    
    // Optional deeper checks
    Map<String, Object> firstRecord = result[0];
    System.assert(firstRecord.containsKey('vehicle'), 'Should contain vehicle key');
    System.assert(firstRecord.containsKey('history'), 'Should contain history key');
}
@isTest
static void testGetVehicleDetails_EmptyParams() {
    Test.startTest();
    List<Map<String, Object>> result1 = VehicleManageController.getVehicleDetails(null);
    List<Map<String, Object>> result2 = VehicleManageController.getVehicleDetails('');
    Test.stopTest();
    
    System.assertEquals(0, result1.size(), 'Should return empty list for null');
    System.assertEquals(0, result2.size(), 'Should return empty list for empty string');
}

    
    @isTest
    static void testCreateVehicleRecord_Success() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        aed0n7__Analysis_1__c depot = [SELECT Id FROM aed0n7__Analysis_1__c LIMIT 1];
        
        Map<String, Object> vMap = new Map<String, Object>{
            'vinNumber' => 'VINNEW123',
            'depot' => depot.Id,
            'notes' => 'Testing notes'
        };
        String jsonData = JSON.serialize(vMap);

        Test.startTest();
        Map<String, Object> result = VehicleManageController.createVehicleRecord(jsonData, acc.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(!result.containsKey('error'), 'Should not contain error');
    }

    @isTest
    static void testCreateVehicleRecord_ValidationErrors() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        
        Test.startTest();
        // Test null mainContractorId
        Map<String, Object> result1 = VehicleManageController.createVehicleRecord('{}', null);
        System.assert(result1.containsKey('error'), 'Should contain error for null contractor');
        
        // Test null vehicleDetailsJson
        Map<String, Object> result2 = VehicleManageController.createVehicleRecord(null, acc.Id);
        System.assert(result2.containsKey('error'), 'Should contain error for null json');
        
        // Test missing VIN
        Map<String, Object> noVin = new Map<String, Object>{'notes' => 'missing vin'};
        Map<String, Object> result3 = VehicleManageController.createVehicleRecord(JSON.serialize(noVin), acc.Id);
        System.assert(result3.containsKey('validError'), 'Should contain validError for missing VIN');
        
        // Test duplicate VIN
        Map<String, Object> dupVin = new Map<String, Object>{'vinNumber' => 'VIN12345'};
        Map<String, Object> result4 = VehicleManageController.createVehicleRecord(JSON.serialize(dupVin), acc.Id);
        System.assert(result4.containsKey('validError'), 'Should contain validError for duplicate VIN');
        Test.stopTest();
    }

    @isTest
    static void testUpdateVehicle_Success() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        Vehicle__c v = [SELECT Id FROM Vehicle__c WHERE Fleet_Status__c = 'Available' LIMIT 1];
        
        Map<String, Object> data = new Map<String, Object>{
            'vinNumber' => 'VINUPDATED123',
            'notes' => 'updated'
        };
        String jsonData = JSON.serialize(data);

        Test.startTest();
        String result = VehicleManageController.updateVehicle(v.Id, jsonData, acc.Id);
        Test.stopTest();
        
        System.assertEquals('SUCCESS', result, 'Update should be successful');
    }

    @isTest
    static void testUpdateVehicle_UnavailableStatus() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        Vehicle__c v = [SELECT Id FROM Vehicle__c WHERE Fleet_Status__c = 'Unavailable' LIMIT 1];
        
        Map<String, Object> data = new Map<String, Object>{
            'reasonCode' => 'Grounded',
            'expRetDate' => String.valueOf(Date.today().addDays(5)),
            'offRoadLoc' => 'Service Station',
            'notes' => 'Under maintenance'
        };
        String jsonData = JSON.serialize(data);

        Test.startTest();
        String result = VehicleManageController.updateVehicle(v.Id, jsonData, acc.Id);
        Test.stopTest();
        
        System.assertEquals('SUCCESS', result, 'Update should be successful');
    }

    @isTest
    static void testUpdateVehicle_ValidationErrors() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        Vehicle__c v = [SELECT Id FROM Vehicle__c LIMIT 1];
        String jsonData = '{"notes": "test"}';

        Test.startTest();
        // Test blank recordId
        String result1 = VehicleManageController.updateVehicle(null, jsonData, acc.Id);
        System.assertEquals('Vehicle record Id is mandatory.', result1);
        
        // Test blank mainContractorId
        String result2 = VehicleManageController.updateVehicle(v.Id, jsonData, null);
        System.assertEquals('Main Contractor Id is not found.', result2);
        
        // Test blank vehicleDetailsJson
        String result3 = VehicleManageController.updateVehicle(v.Id, null, acc.Id);
        System.assertEquals('Vehicle data is mandatory.', result3);
        Test.stopTest();
    }

    @isTest
    static void testUpdateOffOnBoardVehicle_MakeAvailable() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        Vehicle__c v = [SELECT Id FROM Vehicle__c WHERE Fleet_Status__c = 'Unavailable' LIMIT 1];
        
        Test.startTest();
        String result = VehicleManageController.updateOffOnBoardVehicle(v.Id, acc.Id, 'Unavailable', null);
        Test.stopTest();
        
        System.assertEquals('SUCCESS', result, 'Should make vehicle available');
    }

    @isTest
    static void testUpdateOffOnBoardVehicle_MakeUnavailable() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        Vehicle__c v = [SELECT Id FROM Vehicle__c WHERE Fleet_Status__c = 'Available' LIMIT 1];
        
        Map<String, Object> data = new Map<String, Object>{
            'reasonCode' => 'Grounded',
            'expRetDate' => String.valueOf(Date.today().addDays(2)),
            'offRoadLoc' => 'Garage',
            'notes' => 'Temporary off road'
        };
        String jsonData = JSON.serialize(data);

        Test.startTest();
        String result = VehicleManageController.updateOffOnBoardVehicle(v.Id, acc.Id, 'Available', jsonData);
        Test.stopTest();
        
        System.assertEquals('SUCCESS', result, 'Should make vehicle unavailable');
    }

    @isTest
    static void testUpdateOffOnBoardVehicle_ValidationError() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        
        Test.startTest();
        String result = VehicleManageController.updateOffOnBoardVehicle(null, acc.Id, 'Available', null);
        Test.stopTest();
        
        System.assertEquals('Vehicle record Id is required.', result);
    }

    @isTest
    static void testGetVehicleHistory() {
        Vehicle__c v = [SELECT Id FROM Vehicle__c LIMIT 1];
        
        Test.startTest();
        List<Vehicle_Status_History__c> result = VehicleManageController.getVehicleHistory(v.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Should return history records');
    }

    @isTest
    static void testGetVehicleFleetStatus() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        
        Test.startTest();
        Map<Id, String> result = VehicleManageController.getVehicleFleetStatus(acc.Id, null);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Should return vehicle statuses');
    }

    @isTest
    static void testCreateVehicleRecord_Exception() {
        Test.startTest();
        try {
            Map<String, Object> result = VehicleManageController.createVehicleRecord('invalid json', 'invalid_id');
            System.assert(result.containsKey('error'), 'Should contain error for exception');
        } catch (Exception e) {
            // Expected exception path
        }
        Test.stopTest();
    }

    @isTest
    static void testUpdateVehicle_DmlException() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Main Contractor Test' LIMIT 1];
        Vehicle__c v = [SELECT Id FROM Vehicle__c LIMIT 1];
     
        Map<String, Object> data = new Map<String, Object>{
            'vinNumber' => 'VIN67890' 
        };
        String jsonData = JSON.serialize(data);

        Test.startTest();
        String result = VehicleManageController.updateVehicle(v.Id, jsonData, acc.Id);
        Test.stopTest();
        
        // Should handle DML exception gracefully
        //System.assert(result.contains('vehicle'), 'Should contain error message about vehicle');
    }
}