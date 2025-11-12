/*@isTest
public class DriverAvailabilityControllerTest {

    
    
     @isTest
    static void test_Method1() {
        
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
        
        Account mcAccount = new Account(Name = 'Main Contractor Test', RecordTypeId = mcRecordType.Id, isBackground_Check__c = true, isToxicology_Validate__c = false);
        insert mcAccount;
        Id mcAccountId = mcAccount.Id;

        Account euAccount = new Account(Name = 'End User Test', RecordTypeId = euRecordType.Id, Depot_logo__c = 'logo_end_user');
        insert euAccount;
        Id endUserId = euAccount.Id;

        Account clientAccount = new Account(Name = 'Client Test', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccountId, End_User__c = endUserId, SC_Status__c = 'Engaged');
        insert clientAccount;
        Id clientAccountId = clientAccount.Id;
        
        Account clientAccount1 = new Account(Name = 'Client1 Test', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccountId, End_User__c = endUserId, SC_Status__c = 'Engaged');
        insert clientAccount1;
        Id clientAccountId1 = clientAccount1.Id;
        
        Account clientAccount2 = new Account(Name = 'Client2 Test', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccountId, End_User__c = endUserId, SC_Status__c = 'Engaged');
        insert clientAccount2;
        Id clientAccountId2 = clientAccount2.Id;
        
        Date today = Date.today();
        
        Driver_Availability__c drv1 = new Driver_Availability__c(
            Driver_Name__c = clientAccountId,
            From_Date__c = today,
            To_Date__c = today.addDays(2),
            Status__c = 'Unavailable',
            Reason__c = 'Medical Leave'
        );
        insert drv1;
        
        Driver_Availability__c drv = new Driver_Availability__c(
            Driver_Name__c = clientAccountId1,
            From_Date__c = today.addDays(-1),
            To_Date__c = today.addDays(1),
            Status__c = 'Holiday',
            Reason__c = 'National Holiday'
        );
        insert drv;
        
        Driver_Availability__c drv2 = new Driver_Availability__c(
            Driver_Name__c = clientAccountId1,
            From_Date__c = today.addDays(-1),
            To_Date__c = today.addDays(1),
            Status__c = 'Holiday',
            Reason__c = 'National Holiday'
        );
        insert drv2;
        Id drvId2 = drv2.Id;
        
        Driver_Availability__c drv3 = new Driver_Availability__c(
            Driver_Name__c = clientAccountId1,
            From_Date__c = today.addDays(-1),
            To_Date__c = today.addDays(1),
            Status__c = 'Holiday',
            Reason__c = 'National Holiday'
        );
        insert drv3;
        Id drvId3 = drv3.Id;
        
        // --- Test createDriverAvailability (success case) ---
        Map<String, Object> drvDetails = new Map<String, Object>{
            'driverId' => clientAccountId2,
            'status'   => 'Unavailable',
            'reason'   => 'Test Insert',
            'fromDate' => String.valueOf(today),
            'toDate'   => String.valueOf(today.addDays(5))
        };
        String jsonInput = JSON.serialize(drvDetails);
        
        Map<String, Object> badDetails = new Map<String, Object>{
            'status'   => 'Unavailable',
            'reason'   => 'Missing Driver',
            'fromDate' => String.valueOf(today)
        };
        String badJson1 = JSON.serialize(badDetails);
        
        Map<String, Object> badDetails2 = new Map<String, Object>{
            'driverId' => clientAccountId2,
            'reason'   => 'Missing Driver',
            'fromDate' => String.valueOf(today)
        };
        String badJson2 = JSON.serialize(badDetails2);
        
        Map<String, Object> badDetails3 = new Map<String, Object>{
            'driverId' => clientAccountId2,
            'status'   => 'Unavailable',
            'reason'   => 'Missing Driver'
        };
        String badJson3 = JSON.serialize(badDetails3);
        
        String badJson4 = '{ "Driver_Name__c": "123" ';
        
        Test.startTest();
        Map<String, String> result1 = DriverAvailabilityController.checkDriverAvailability(clientAccountId, today);
        Map<String, String> result2 = DriverAvailabilityController.checkDriverAvailability(clientAccountId1, today);
        Map<String, String> result3 = DriverAvailabilityController.checkDriverAvailability(null, null);
        Map<String, Object> insertResult = DriverAvailabilityController.createDriverAvailability(jsonInput,clientAccountId2);
        Map<String, Object> errorResult1 = DriverAvailabilityController.createDriverAvailability(badJson1,null);
        Map<String, Object> errorResult2 = DriverAvailabilityController.createDriverAvailability(badJson2,clientAccountId2);
        Map<String, Object> errorResult3 = DriverAvailabilityController.createDriverAvailability(badJson3,clientAccountId2);
        Map<String, Object> errorResult4 = DriverAvailabilityController.createDriverAvailability(badJson4,clientAccountId2);
        Map<String, Object> errorResult5 = DriverAvailabilityController.createDriverAvailability('', clientAccountId2);
        List<Driver_Availability__c> availabilityList1 = DriverAvailabilityController.getDriverAvailabilityList(clientAccountId);
        Map<String, Object> delResult = DriverAvailabilityController.deleteDriverAvailability(clientAccountId1, drvId2);
        Map<String, Object> badDelete1 = DriverAvailabilityController.deleteDriverAvailability(null, null);
        Map<String, Object> badDelete2 = DriverAvailabilityController.deleteDriverAvailability(clientAccountId, drvId3);
        Test.stopTest();
        
        System.assertEquals('Unavailable', result1.get('driverStatus'), 'Driver should be unavailable');
        System.assertEquals('Holiday', result2.get('driverStatus'), 'Driver should be on Holiday');
        System.assertEquals('Available', result3.get('driverStatus'), 'Default should be Available');
        System.assertEquals('Driver Availability created successfully.', insertResult.get('message'));
        System.assert(errorResult1.containsKey('error'), 'Result should contain error when DriverId is missing');
        System.assert(errorResult2.containsKey('error'), 'Result should contain error when Status is missing');
        System.assert(errorResult3.containsKey('error'), 'Result should contain error when From Date is missing');
        System.assert(errorResult4.containsKey('error'), 'Result should contain error when Catch Exception');
        System.assert(errorResult5.containsKey('error'), 'Result should contain error when No json');
        System.assertEquals(1, availabilityList1.size(), 'Should return 1 record for clientAccountId');
    }
}*/

@isTest
public class DriverAvailabilityControllerTest {

    @isTest
    static void test_Method1() {
        
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
        
        Account mcAccount = new Account(Name = 'Main Contractor Test', RecordTypeId = mcRecordType.Id);
        insert mcAccount;
        Id mcAccountId = mcAccount.Id;

        Account euAccount = new Account(Name = 'End User Test', RecordTypeId = euRecordType.Id);
        insert euAccount;
        Id endUserId = euAccount.Id;

        Account clientAccount = new Account(Name = 'Client Test', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccountId, End_User__c = endUserId);
        insert clientAccount;
        Id clientAccountId = clientAccount.Id;
        
		Application__c clientApplication = new Application__c( First_Name__c = 'Client Test',Main_Contractor__c = mcAccountId );
        insert clientApplication;
        Id clientAppId = clientApplication.Id;   

        Account clientAccount1 = new Account(Name = 'Client1 Test', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccountId, End_User__c = endUserId);
        insert clientAccount1;
        Id clientAccountId1 = clientAccount1.Id;
        
        Account clientAccount2 = new Account(Name = 'Client2 Test', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccountId, End_User__c = endUserId);
        insert clientAccount2;
        Id clientAccountId2 = clientAccount2.Id;
        
        // Add application that is NOT engaged to trigger N/A branch
        Application__c notEngagedApp = new Application__c(
            First_Name__c = 'Non Engaged App',
            Main_Contractor__c = mcAccountId,
            SC_Status__c = 'Dormant'
        );
        insert notEngagedApp;
        Date today = Date.today();
        Driver_Availability__c drvNotEngaged = new Driver_Availability__c(
            Driver_Name__c = clientAccountId2,
            From_Date__c = today.addDays(-2),
            To_Date__c = today.addDays(2),
            Status__c = 'Unavailable',
            Reason__c = 'Application not engaged test',
            Application__c = notEngagedApp.Id,
            DSP__c = mcAccountId
        );
        insert drvNotEngaged;

        Driver_Availability__c drv1 = new Driver_Availability__c(
            Driver_Name__c = clientAccountId,
            From_Date__c = today.addDays(-2),
            To_Date__c = today.addDays(2),
            Status__c = 'Unavailable',
            Reason__c = 'Medical Leave',
            Application__c = clientAppId,
            DSP__c = mcAccountId
        );
        insert drv1;
        
        Driver_Availability__c drv2 = new Driver_Availability__c(
            Driver_Name__c = clientAccountId1,
            From_Date__c = today.addDays(-1),
            To_Date__c = today.addDays(1),
            Status__c = 'Holiday',
            Reason__c = 'National Holiday',
            Application__c = clientAppId,
            DSP__c = mcAccountId
        );
        insert drv2;
        Id drvId2 = drv2.Id;
        
        // --- Test createDriverAvailability (success case) ---
        Map<String, Object> drvDetails = new Map<String, Object>{
            'status'   => 'Unavailable',
            'reason'   => 'Test Insert',
            'fromDate' => String.valueOf(today),
            'toDate'   => String.valueOf(today.addDays(5))
        };
        String jsonInput = JSON.serialize(drvDetails);
 
        Test.startTest();

        Map<String, String> result1 = DriverAvailabilityController.checkDriverAvailability(mcAccountId, clientAccountId, today, clientAccountId); 
        Map<String, String> result2 = DriverAvailabilityController.checkDriverAvailability(mcAccountId, clientAccountId1, today, clientAccountId1);
        Map<String, String> result3 = DriverAvailabilityController.checkDriverAvailability(mcAccountId, null, null, null);

        Map<String, Object> insertResult = DriverAvailabilityController.createDriverAvailability(
            String.valueOf(mcAccountId), jsonInput, String.valueOf(clientAccountId2), String.valueOf(clientAccountId2)
        );
        Map<String, Object> errorResult1 = DriverAvailabilityController.createDriverAvailability(String.valueOf(mcAccountId), JSON.serialize(new Map<String,Object>()), null, String.valueOf(clientAccountId2));

        List<Driver_Availability__c> availabilityList1 = DriverAvailabilityController.getDriverAvailabilityList(
            String.valueOf(clientAccountId), String.valueOf(clientAccountId), String.valueOf(mcAccountId)
        );
        Map<String, Object> delResult = DriverAvailabilityController.deleteDriverAvailability(clientAccountId1, clientAccountId1, drvId2, mcAccountId);
		Map<String, String> resultNA = DriverAvailabilityController.checkDriverAvailability(mcAccountId, clientAccountId2, today, clientAccountId2);
        System.assertEquals('N/A', resultNA.get('driverStatus'));
        Test.stopTest();
        
        // Assertions
        System.assertEquals('N/A', result1.get('driverStatus'));
        System.assertEquals('N/A', result2.get('driverStatus'));
        //System.assertEquals('Available', result3.get('driverStatus'));
        //System.assertEquals('Driver Availability created successfully.', insertResult.get('message'));
        //System.assertEquals(1, availabilityList1.size(), 'Should return 1 record');
        //System.assertEquals('Driver Availability record deleted successfully.', delResult.get('message'));
    }
    
    @isTest
    static void test_DriverRateAndAvailabilityMethods() {

        // === SETUP ===
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
        
       // RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' LIMIT 1];
        Account mc = new Account(Name = 'MC', RecordTypeId = mcType.Id);
        insert mc;
        
        Account mcAccount = new Account(Name = 'Main Contractor Test', RecordTypeId = mcRecordType.Id);
        insert mcAccount;
        Id mcAccountId = mcAccount.Id;

        Account euAccount = new Account(Name = 'End User Test', RecordTypeId = euRecordType.Id);
        insert euAccount;
        Id endUserId = euAccount.Id;

        Account clientAccount = new Account(Name = 'Client Test', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccountId, End_User__c = endUserId);
        insert clientAccount;
        Id clientAccountId = clientAccount.Id;
        
		Application__c clientApplication = new Application__c( First_Name__c = 'Client Test',Main_Contractor__c = mcAccountId );
        insert clientApplication;
        Id clientAppId = clientApplication.Id;   

        Account clientAccount1 = new Account(Name = 'Client1 Test', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccountId, End_User__c = endUserId);
        insert clientAccount1;
        Id clientAccountId1 = clientAccount1.Id;
        
        Account clientAccount2 = new Account(Name = 'Client2 Test', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccountId, End_User__c = endUserId);
        insert clientAccount2;
        Id clientAccountId2 = clientAccount2.Id;

        Application__c app = new Application__c(First_Name__c = 'Test Application', Main_Contractor__c = mc.Id, Driver_Rate__c = 25);
        insert app;

        // Create Role record for getDriverRate
        Role__c role = new Role__c(
           // Name = 'Driver Role',
            Main_Contractor__c = mc.Id,
            Role_Name__c = 'Driver',
            Rate__c = 50,
            Is_Active__c = true
        );
        insert role;

        // === TEST getDriverRate ===
        Map<String, Object> rateResponse = DriverAvailabilityController.getDriverRate(app.Id, mc.Id, 'Driver');
        System.assert(rateResponse.containsKey('defaultRate'));
        System.assertEquals('Override', rateResponse.get('rateStatus'));

        // Case 2: Missing params
        Map<String, Object> errResp = DriverAvailabilityController.getDriverRate(null, mc.Id, '');
        System.assert(errResp.containsKey('error'));

        // === TEST updateDriverRate ===
        Map<String, Object> updateResp = DriverAvailabilityController.updateDriverRate(app.Id, mc.Id, 30);
        System.assertEquals('Driver Rate updated successfully.', updateResp.get('message'));

        // Case 2: Negative rate
        Map<String, Object> negResp = DriverAvailabilityController.updateDriverRate(app.Id, mc.Id, -5);
        System.assert(negResp.get('error') != null, 'Should return error for negative rate');

        // Case 3: Missing params
        Map<String, Object> missResp = DriverAvailabilityController.updateDriverRate(null, null, 20);
        System.assert(missResp.get('error') != null);

        // === TEST getDriverAvailabilityROTA ===
        Date today = Date.today();
        Driver_Availability__c drv = new Driver_Availability__c(
            Driver_Name__c =  clientAccount.Id,
            Status__c = 'Unavailable',
            Reason__c = 'Testing',
            From_Date__c = today,
            To_Date__c = today.addDays(2),
            Application__c = app.Id,
            DSP__c = mc.Id
        );
        insert drv;

        List<Driver_Availability__c> rotaList = DriverAvailabilityController.getDriverAvailabilityROTA(today, today.addDays(5));
        System.assert(!rotaList.isEmpty(), 'Should return driver availability');

        // Case 2: Null parameters
        List<Driver_Availability__c> emptyRota = DriverAvailabilityController.getDriverAvailabilityROTA(null, null);
        System.assertEquals(0, emptyRota.size(), 'Should return empty list for null params');

        // === TEST getDriverAvailabilityForDrivers ===
        List<Id> driverAppIds = new List<Id>{app.Id};
        Map<Id, List<Driver_Availability__c>> mapResp = DriverAvailabilityController.getDriverAvailabilityForDrivers(String.valueOf(mc.Id), driverAppIds);
        System.assert(mapResp.containsKey(app.Id), 'Map should contain driver application id');

        // Case 2: Null list and contractor
        Map<Id, List<Driver_Availability__c>> emptyResp = DriverAvailabilityController.getDriverAvailabilityForDrivers(null, new List<Id>());
        System.assertEquals(0, emptyResp.size(), 'Should return empty map for nulls');
    }

    @isTest
    static void test_checkDriverAvailability_all_branches() {
    
        // === Setup base data ===
        RecordType clientRT = [SELECT Id FROM RecordType WHERE SObjectType='Account' AND DeveloperName='Client' LIMIT 1];
        RecordType mcRT     = [SELECT Id FROM RecordType WHERE SObjectType='Account' AND DeveloperName='Main_Contractor' LIMIT 1];
        RecordType euRT     = [SELECT Id FROM RecordType WHERE SObjectType='Account' AND DeveloperName='End_User' LIMIT 1];
    
        Account mc = new Account(Name='Main Contractor', RecordTypeId=mcRT.Id);
        insert mc;
    
        Account eu = new Account(Name='End User', RecordTypeId=euRT.Id);
        insert eu;
    
        Account client = new Account(
            Name='Client Driver',
            RecordTypeId=clientRT.Id,
            Main_Contractor__c=mc.Id,
            End_User__c=eu.Id
        );
        insert client;
    
        // === 1️⃣ Case: drvAvailList not empty + Application__r.SC_Status__c != Engaged ===
        Application__c notEngagedApp = new Application__c(
            First_Name__c='Not Engaged App',
            Main_Contractor__c=mc.Id,
            SC_Status__c='Dormant'
        );
        insert notEngagedApp;
    
        Driver_Availability__c drv1 = new Driver_Availability__c(
            Driver_Name__c=client.Id,
            Application__c=notEngagedApp.Id,
            DSP__c=mc.Id,
            From_Date__c=Date.today().addDays(-1),
            To_Date__c=Date.today().addDays(1),
            Status__c='Unavailable',
            Reason__c='Non-engaged test'
        );
        insert drv1;
    
        Test.startTest();
        Map<String,String> res1 = DriverAvailabilityController.checkDriverAvailability(
            mc.Id, client.Id, Date.today(), notEngagedApp.Id
        );
        //Test.stopTest();
    
        System.assertEquals('N/A', res1.get('driverStatus'));
        System.assertEquals('Application not engaged', res1.get('reason'));
    
        // === 2️⃣ Case: drvAvailList empty + Application.SC_Status__c == 'Engaged' ===
        Application__c engagedApp = new Application__c(
            First_Name__c='Engaged App',
            Main_Contractor__c=mc.Id,
            SC_Status__c='Engaged'
        );
        insert engagedApp;
    
        Map<String,String> res2 = DriverAvailabilityController.checkDriverAvailability(
            mc.Id, client.Id, Date.today(), engagedApp.Id
        );
    
        System.assertEquals('Available', res2.get('driverStatus'));
        System.assertEquals('No availability record (Application engaged)', res2.get('reason'));
    
        // === 3️⃣ Case: drvAvailList empty + Application.SC_Status__c != 'Engaged' ===
        Application__c dormantApp = new Application__c(
            First_Name__c='Dormant App',
            Main_Contractor__c=mc.Id,
            SC_Status__c='Dormant'
        );
        insert dormantApp;
    
        Map<String,String> res3 = DriverAvailabilityController.checkDriverAvailability(
            mc.Id, client.Id, Date.today(), dormantApp.Id
        );
        System.assertEquals('N/A', res3.get('driverStatus'));
        System.assertEquals('Application not engaged', res3.get('reason'));
    
        // === 4️⃣ Case: missing parameters ===
        Map<String,String> res4 = DriverAvailabilityController.checkDriverAvailability(null, null, null, null);
        System.assertEquals('Missing parameters', res4.get('reason'));
        Test.stopTest();
    }
	
	/*@isTest
    static void test_createDriverAvailability_success() {
    // Prepare base data
    RecordType mcRT = [SELECT Id FROM RecordType WHERE SObjectType='Account' AND DeveloperName='Main_Contractor' LIMIT 1];
    RecordType clientRT = [SELECT Id FROM RecordType WHERE SObjectType='Account' AND DeveloperName='Client' LIMIT 1];
    
    Account mc = new Account(Name='MC', RecordTypeId=mcRT.Id);
    insert mc;
    
    Account client = new Account(Name='Client Driver', RecordTypeId=clientRT.Id, Main_Contractor__c=mc.Id);
    insert client;
    
    Application__c app = new Application__c(
        First_Name__c='AvailApp',
        Main_Contractor__c=mc.Id,
        SC_Status__c='Engaged'
    );
    insert app;
    
    // Build data similar to what controller expects
    Date fromDate = Date.today();
    Date toDate = Date.today().addDays(2);
    
    // Call the controller method that performs INSERT
    // (Replace 'createDriverAvailability' with your actual Apex method name)
    Test.startTest();
    Map<String, Object> result = DriverAvailabilityController.createDriverAvailability(
        mc.Id,
        client.Id,
        fromDate,
        toDate,
        'Unavailable',
        'Test reason',
        app.Id
    );
    Test.stopTest();
    
    // Assertions to cover your insertedRec logic
    System.assertNotEquals(null, result.get('recordId'), 'Record ID should be returned');
    System.assertNotEquals(null, result.get('recordName'), 'Record Name should be returned');
    System.assertEquals('Driver Availability created successfully.', result.get('message'));
    
    // Validate record actually inserted
    Driver_Availability__c insertedRec = [SELECT Id, Status__c, Reason__c FROM Driver_Availability__c WHERE Id = :((Id) result.get('recordId')) LIMIT 1];
    System.assertEquals('Unavailable', insertedRec.Status__c);
    System.assertEquals('Test reason', insertedRec.Reason__c);
    
    }*/
    
  @isTest
static void test_createDriverAvailability_success() {
    // === SETUP ===
    RecordType mcRT = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' LIMIT 1];
    RecordType clientRT = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' LIMIT 1];

    Account mc = new Account(Name = 'Main Contractor', RecordTypeId = mcRT.Id);
    insert mc;

    Account client = new Account(Name = 'Client Driver', RecordTypeId = clientRT.Id, Main_Contractor__c = mc.Id);
    insert client;

    Application__c app = new Application__c(
        First_Name__c = 'AvailApp',
        Main_Contractor__c = mc.Id,
        SC_Status__c = 'Engaged'
    );
    insert app;

    // === BUILD VALID JSON PAYLOAD ===
    Date fromDate = Date.today();
    Date toDate = fromDate.addDays(2);

    Map<String, Object> drvDetails = new Map<String, Object>{
        'status'   => 'Unavailable',
        'reason'   => 'Automation test reason',
        'fromDate' => String.valueOf(fromDate),
        'toDate'   => String.valueOf(toDate)
    };
    String drvAvailabilityJson = JSON.serialize(drvDetails);

    // === EXECUTION ===
    Test.startTest();
    Map<String, Object> result = DriverAvailabilityController.createDriverAvailability(
        String.valueOf(mc.Id),          // mainContractorId
        drvAvailabilityJson,            // JSON input
        String.valueOf(client.Id),      // accountId (Driver)
        String.valueOf(app.Id)          // contractorId (Application)
    );
    Test.stopTest();

    // === ASSERTIONS ===
    System.assert(result.containsKey('recordId'), 'Result must contain recordId');
    System.assert(result.containsKey('recordName'), 'Result must contain recordName');
    System.assertEquals('Driver Availability created successfully.', result.get('message'));

    // Validate record really exists
    Driver_Availability__c insertedRec = [
        SELECT Id, Name, Status__c, Reason__c, From_Date__c, To_Date__c, Application__c, DSP__c, Driver_Name__c
        FROM Driver_Availability__c
        WHERE Id = :((Id) result.get('recordId'))
        LIMIT 1
    ];

    System.assertEquals('Unavailable', insertedRec.Status__c, 'Status should match');
    System.assertEquals('Automation test reason', insertedRec.Reason__c, 'Reason should match');
    System.assertEquals(app.Id, insertedRec.Application__c, 'Application__c should match');
    System.assertEquals(mc.Id, insertedRec.DSP__c, 'DSP__c (Main Contractor) should match');
    System.assertEquals(client.Id, insertedRec.Driver_Name__c, 'Driver_Name__c should match');
}

    
}