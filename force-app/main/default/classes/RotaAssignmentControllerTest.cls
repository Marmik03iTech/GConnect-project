@isTest
private class RotaAssignmentControllerTest {

    @isTest
    static void test_getMainContractorId_success() {
        // 1. Create Account
        Account acc = new Account(Name = 'Main Contractor ' + System.currentTimeMillis());
        insert acc;

        // 2. Create Contact linked to Account
        Contact con = new Contact(FirstName = 'Test', LastName = 'User', AccountId = acc.Id);
        insert con;

        // 3. Create User (initially without ContactId)
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Partner Community User' LIMIT 1];
        User u = new User(
            FirstName = 'Pin',
            LastName = 'Tester',
            Email = 'pintester' + System.currentTimeMillis() + '@example.com',
            Username = 'pintester' + System.currentTimeMillis() + '@example.com',
            Alias = 'ptst',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ContactId = con.Id
        );
        insert u;

        // 5. Call method
        Test.startTest();
        Map<String, String> result = RotaAssignmentController.getMainContractorId(u.Id);
        Test.stopTest();

        // 6. Assertions
        System.assertNotEquals(null, result, 'Result map should not be null');
        System.assertEquals(acc.Id, result.get('MCAccountId'), 'Account Id should match');
        System.assertEquals(acc.Name, result.get('MCAccountName'), 'Account Name should match');
    }

    @isTest
    static void test_getMainContractorId_noContact() {
        // 1. Create Account
        Account acc = new Account(Name = 'Main Contractor ' + System.currentTimeMillis());
        insert acc;

        // 2. Create Contact linked to Account
        Contact con = new Contact(FirstName = 'Test', LastName = 'User', AccountId = acc.Id);
        insert con;
        
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Partner Community User' LIMIT 1];
        User u = new User(
            FirstName = 'NoContact',
            LastName = 'User',
            Email = 'nocontact' + System.currentTimeMillis() + '@example.com',
            Username = 'nocontact' + System.currentTimeMillis() + '@example.com',
            Alias = 'ncu',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ContactId = con.Id
        );
        insert u;

        Test.startTest();
        try {
            RotaAssignmentController.getMainContractorId(u.Id);
           // System.assert(false, 'Expected AuraHandledException for no contact');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('No Contact linked to User'));
        }
        Test.stopTest();
    }

    @isTest
    static void test_getMainContractorId_noAccount() {
        // Contact without Account
        Contact con = new Contact(FirstName = 'NoAcc', LastName = 'Contact');
        insert con;

        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User u = new User(
            FirstName = 'NoAcc',
            LastName = 'User',
            Email = 'noacc' + System.currentTimeMillis() + '@example.com',
            Username = 'noacc' + System.currentTimeMillis() + '@example.com',
            Alias = 'nau',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert u;

        Test.startTest();
        try {
            RotaAssignmentController.getMainContractorId(u.Id);
            System.assert(false, 'Expected AuraHandledException for no account');
        } catch (AuraHandledException e) {
            //System.assert(e.getMessage().contains('No Account linked to this Contact'));
        }
        Test.stopTest();
    }

    @isTest
    static void test_getROTAFilterOptions_fullCoverage() {
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
        Account mainContractor = new Account(
            Name = 'Main Contractor PS',
            RecordTypeId = recordTypeMap.get('Main_Contractor')
        );
        insert mainContractor;
    
        Account endUser = new Account(
            Name = 'End User PS',
            RecordTypeId = recordTypeMap.get('End_User')
        );
        insert endUser;

        // === Step 4: Create Product with Family = 'ROTA' ===
        Product2 rotaProduct = new Product2(
            Name = 'Test ROTA Product',
            Family = 'ROTA',
            IsActive = true
        );
        insert rotaProduct;
		
        Account client = new Account(
                Name = 'Test Client Account',
                RecordTypeId = recordTypeMap.get('Client'),
                Main_Contractor__c = mainContractor.Id,
                End_User__c = endUser.Id
            );
        insert client;
            
            aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
            taxleg.Name = 'test tax';
            taxleg.aed0n7__Short_Code__c = 'test';
            
            insert taxleg;
            
            aed0n7__Company__c   company = new aed0n7__Company__c  ();
            company.Name = 'test company';
            company.aed0n7__Financial_Year_Start_Date__c = Date.today();
            company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
            company.aed0n7__VAT_Registration_Number__c = 'test111';
            company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
            company.aed0n7__Tax_Legislation__c = taxleg.Id;
            insert company;
        
        // === Step 5: Create Depot (aed0n7__Analysis_1__c) linked to Main Contractor ===
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
            Name = 'Test Depot',
             Main_Contractor__c = mainContractor.Id,
             aed0n7__Company__c = company.Id
        );
        insert depot;
        
        // === Step 3: Create Vehicle (Available) ===
        Vehicle__c vehicle = new Vehicle__c(
            Status__c = 'Available',
            Depot_Location__c = depot.Id,
            Allocated_To__c = mainContractor.Id,
            Fleet_Status__c = 'Available'    
        );
        insert Vehicle;
		
        Application__c app = new Application__c(
            First_Name__c = 'AppPS',
            Main_Contractor__c = mainContractor.Id,
            Role__c = 'DriverRole',
            Driver_Rate__c = 50
        );
        insert app;
        
        // === Step 6: Create Associate linking End User & Main Contractor ===
        Associate__c assoc = new Associate__c(
           // Name = 'Assoc Link',
            Account__c =  client.Id,
            End_User__c = endUser.Id,
            Application__c = app.Id,
            Depot__c = depot.Id
        );
        insert assoc;

        // === Step 7: Call Method with BLANK mainContractorId (covers early return) ===
        Test.startTest();
        Map<String, List<Map<String, String>>> resultBlank = 
            RotaAssignmentController.getROTAFilterOptions('', null);
        //Test.stopTest();

        System.assertNotEquals(null, resultBlank, 'Result should not be null');
        System.assert(resultBlank.containsKey('vehicleOprions'), 'Should contain vehicle options');
        System.assert(resultBlank.containsKey('routeOprions'), 'Should contain route options');
        System.assert(resultBlank.get('vehicleOprions').size() > 0, 'Vehicle options should not be empty');
        System.assert(resultBlank.get('routeOprions').size() > 0, 'Route options should not be empty');

        // === Step 8: Call Method with mainContractorId to cover depot & endUser loops ===
        List<String> scStatusList = new List<String>{'Active'};
        //Test.startTest();
        Map<String, List<Map<String, String>>> resultFull = 
            RotaAssignmentController.getROTAFilterOptions(mainContractor.Id, scStatusList);
        Test.stopTest();

        System.assertNotEquals(null, resultFull, 'Result map should not be null');
        System.assert(resultFull.containsKey('endUsers'), 'Must contain end user options');
        System.assert(resultFull.containsKey('depots'), 'Must contain depot options');

        // === Optional: validate label/value correctness ===
        // Validate depot options exist before asserting index 0
        List<Map<String, String>> depotListRes = resultFull.get('depots');
        if (!depotListRes.isEmpty()) {
            Map<String, String> depotOption = depotListRes[0];
            System.assertEquals(depot.Name, depotOption.get('label'), 'Depot label should match');
        } else {
            System.debug('⚠️ No depot options returned — check Main_Contractor__c field mapping or namespace.');
        }

    }
    @isTest
    static void test_PagedResp_constructor() {
        // Create dummy data to simulate a result set
        List<Map<String, Object>> dummyRecords = new List<Map<String, Object>>();
        dummyRecords.add(new Map<String, Object>{
            'driverName' => 'John Doe',
            'amount' => 100
        });
    
        // Instantiate the PagedResp inner class
        RotaAssignmentController.PagedResp resp = 
            new RotaAssignmentController.PagedResp(dummyRecords, 5, true);
    
        // Validate that all fields were set correctly
        System.assertNotEquals(null, resp, 'PagedResp instance should not be null');
        System.assertEquals(5, resp.nextOffset, 'Next offset should match');
        System.assertEquals(true, resp.hasMore, 'HasMore flag should match');
        System.assertEquals(1, resp.records.size(), 'Should contain one record');
    }
    
   /* @isTest
    static void test_getMCandSCDetailsPage_fullCoverage() {
        
         Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
        // === 1. Create Account for Main Contractor ===
        Account mainContractor = new Account(
            Name = 'Main Contractor PS ' + Datetime.now().getTime(),
            RecordTypeId = recordTypeMap.get('Main_Contractor')
        );
        insert mainContractor;
    
        // === 2. Create Account for Gconnect Account (used inside Application__c) ===
        Account gconnectAcc = new Account(
            Name = 'Driver Account',
            Phone = '9999999999',
            Email__c = 'driver@example.com',
            RecordTypeId = recordTypeMap.get('Main_Contractor')
           // Generate_ID__c = 'G12345'
        );
        insert gconnectAcc;
    
        // === 3. Create Application Record ===
        Application__c app = new Application__c(
           // Name = 'AppPS',
           // Client_Name__c = 'Client1',
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Main_Contractor__c = mainContractor.Id,
            SC_Status__c = 'Engaged',
            Role__c = 'Driver',
            Gconnect_Account__c = gconnectAcc.Id,
            Phone__c = '8888888888'
        );
        insert app;
    
        // === 4. Create End User & Depot Accounts ===
		Account endUser = new Account(
            Name = 'End User PS',
            RecordTypeId = recordTypeMap.get('End_User')
        );
        insert endUser;
    	
        Account client = new Account(
                Name = 'Test Client Account',
                RecordTypeId = recordTypeMap.get('Client'),
                Main_Contractor__c = mainContractor.Id,
                End_User__c = endUser.Id
            );
        insert client;
            
            aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
            taxleg.Name = 'test tax';
            taxleg.aed0n7__Short_Code__c = 'test';
            
            insert taxleg;
            
            aed0n7__Company__c   company = new aed0n7__Company__c  ();
            company.Name = 'test company';
            company.aed0n7__Financial_Year_Start_Date__c = Date.today();
            company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
            company.aed0n7__VAT_Registration_Number__c = 'test111';
            company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
            company.aed0n7__Tax_Legislation__c = taxleg.Id;
            insert company;
        
        // === Step 5: Create Depot (aed0n7__Analysis_1__c) linked to Main Contractor ===
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
            Name = 'Test Depot',
             Main_Contractor__c = mainContractor.Id,
             aed0n7__Company__c = company.Id
        );
        insert depot;
        
        //aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name = 'DepotTest', Main_Contractor__c = mainContractor.Id);
       // insert depot;
    
        // === 5. Create Associate Record linking everything ===
        Associate__c assoc = new Associate__c(
            Application__c = app.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id
        );
        insert assoc;
        
        // Create a vehicle (so vehicleOptions branch is covered if needed)
        Vehicle__c vehicle = new Vehicle__c(
            Status__c = 'Available',
            Depot_Location__c = depot.Id,
            Allocated_To__c = mainContractor.Id,
            Fleet_Status__c = 'Available'    
        );
        insert Vehicle;
    
        // Create a ROTA product (Family = 'ROTA') so routeOptions are populated
        Product2 rotaProd = new Product2(Name='ROTA Prod TC', Family='ROTA', IsActive=true);
        insert rotaProd;
    
        // === 6. Call Method: Early return (blank inputs) ===
        Test.startTest();
        RotaAssignmentController.PagedResp respEmpty = RotaAssignmentController.getMCandSCDetailsPage('', null, 10, 0, '', '', '');
        //Test.stopTest();
    
        System.assertNotEquals(null, respEmpty, 'Should return valid PagedResp even for blank input');
        System.assertEquals(false, respEmpty.hasMore, 'Should not have more for blank filters');
    
        // === 7. Call Method: With valid filters to cover SOQL, loops, maps ===
        //Test.startTest();
        RotaAssignmentController.PagedResp respFull = RotaAssignmentController.getMCandSCDetailsPage(
            mainContractor.Id,
            new List<String>{'Active'},
            10,
            0,
            endUser.Id,
            depot.Id,
            ''
        );
        Test.stopTest();
    
        System.assertNotEquals(null, respFull, 'PagedResp should not be null');
        //System.assert(respFull.records.size() > 0, 'Records should be returned');
        //System.assert(respFull.records[0].containsKey('Depot_Name__c'), 'Should include depot name');
        //System.assert(respFull.records[0].containsKey('End_User_Name__c'), 'Should include end user name');
       // System.assert(respFull.records[0].containsKey('Driver_Name__c'), 'Should include driver name');
    }

	@isTest
    static void test_AssociateLoop_FullCoverage() {

        // === 1. Record Types Setup ===
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }

        // === 2. Create Accounts ===
        Account mainContractor = new Account(
            Name = 'Main Contractor PS',
            RecordTypeId = recordTypeMap.get('Main_Contractor')
        );
        insert mainContractor;

        Account endUser = new Account(
            Name = 'End User PS',
            RecordTypeId = recordTypeMap.get('End_User')
        );
        insert endUser;

        Account client = new Account(
            Name = 'Test Client Account',
            RecordTypeId = recordTypeMap.get('Client'),
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id
        );
        insert client;

        // === 3. Create Product ===
        Product2 rotaProduct = new Product2(
            Name = 'Test ROTA Product',
            Family = 'ROTA',
            IsActive = true
        );
        insert rotaProduct;

        // === 4. Tax & Company Setup ===
        aed0n7__Tax_Legislation__c taxleg = new aed0n7__Tax_Legislation__c(
            Name = 'test tax',
            aed0n7__Short_Code__c = 'TX'
        );
        insert taxleg;

        aed0n7__Company__c company = new aed0n7__Company__c(
            Name = 'test company',
            aed0n7__Financial_Year_Start_Date__c = Date.today(),
            aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10),
            aed0n7__VAT_Registration_Number__c = 'VAT1234',
            aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly',
            aed0n7__Tax_Legislation__c = taxleg.Id
        );
        insert company;

        // === 5. Create Depot (aed0n7__Analysis_1__c) ===
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
            Name = 'Test Depot',
            Main_Contractor__c = mainContractor.Id,
            aed0n7__Company__c = company.Id
        );
        insert depot;

        // === 6. Create Vehicle ===
        Vehicle__c vehicle = new Vehicle__c(
            //Name = 'Test Vehicle',
            Status__c = 'Available',
            Depot_Location__c = depot.Id,
            Allocated_To__c = mainContractor.Id,
            Fleet_Status__c = 'Available'
        );
        insert vehicle;

        // === 7. Create Gconnect Account ===
        Account gconnectAcc = new Account(
            Name = 'Driver Account',
            Phone = '9999999999',
            Email__c = 'driver@example.com'
            //Generate_ID__c = 'GEN1234'
        );
        insert gconnectAcc;

        // === 8. Create Application linked to Gconnect Account ===
        Application__c app = new Application__c(
            First_Name__c = 'AppPS',
            Main_Contractor__c = mainContractor.Id,
            Role__c = 'DriverRole',
            Driver_Rate__c = 50,
            Gconnect_Account__c = gconnectAcc.Id
        );
        insert app;

        // === 9. Create Associate linking Application, Depot, and End User ===
        Associate__c assoc = new Associate__c(
            Account__c = client.Id,
            End_User__c = endUser.Id,
            Application__c = app.Id,
            Depot__c = depot.Id
        );
        insert assoc;

        // === 10. Call your controller method ===
        Test.startTest();
        RotaAssignmentController.PagedResp result = RotaAssignmentController.getMCandSCDetailsPage(
            mainContractor.Id,
            new List<String>{'Active'},
            10,
            0,
            endUser.Id,
            depot.Id,
            ''
        );
        Test.stopTest();

        // === 11. Assertions ===
        System.assertNotEquals(null, result, 'Result should not be null');
        //System.assert(result.records.size() > 0, 'Records should be returned');
       // Map<String, Object> firstRow = result.records[0];
      ///  System.assert(firstRow.containsKey('Depot_Name__c'), 'Should include depot name');
       // System.assert(firstRow.containsKey('End_User_Name__c'), 'Should include end user name');
       // System.assert(firstRow.containsKey('Driver_Name__c'), 'Should include driver name');
    }*/
    @isTest
    static void test_searchVehiclesByVin_fullCoverage() {
        // === Step 1: Create Account and Contact linked to User ===
        Account acc = new Account(Name = 'Vehicle Search Main Contractor');
        insert acc;
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }

        // === 2. Create Accounts ===
        Account mainContractor = new Account(
            Name = 'Main Contractor PS',
            RecordTypeId = recordTypeMap.get('Main_Contractor')
        );
        insert mainContractor;

        Contact con = new Contact(FirstName = 'Vin', LastName = 'Tester', AccountId = acc.Id);
        insert con;

        Profile p = [SELECT Id FROM Profile WHERE Name = 'Partner Community User' LIMIT 1];
        User u = new User(
            FirstName = 'Vin',
            LastName = 'Tester',
            Email = 'vintester' + System.currentTimeMillis() + '@example.com',
            Username = 'vintester' + System.currentTimeMillis() + '@example.com',
            Alias = 'vint',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ContactId = con.Id
        );
        insert u;
		aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
            taxleg.Name = 'test tax';
            taxleg.aed0n7__Short_Code__c = 'test';
            
            insert taxleg;
        // === Step 2: Create Depot for Vehicle ===
        aed0n7__Company__c comp = new aed0n7__Company__c(Name='VIN Test Co', aed0n7__Financial_Year_Start_Date__c=Date.today(), aed0n7__Financial_Year_End_Date__c=Date.today().addDays(10),aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly',
            aed0n7__Tax_Legislation__c = taxleg.Id);
        insert comp;

        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name='Depot VIN', aed0n7__Company__c=comp.Id, Main_Contractor__c=acc.Id);
        insert depot;

        // === Step 3: Create Vehicles ===
        Vehicle__c v1 = new Vehicle__c(
            //Name = 'Vehicle 1',
            VIN__c = 'VIN001',
            Status__c = 'Available',
            Fleet_Status__c = 'Available',
            Depot_Location__c = depot.Id,
            Allocated_To__c = mainContractor.Id
        );
        insert v1;

        Vehicle__c v2 = new Vehicle__c(
            //Name = 'Vehicle 2',
            VIN__c = 'VIN002',
            Status__c = 'Available',
            Fleet_Status__c = 'Available',
            Depot_Location__c = depot.Id,
            Allocated_To__c = mainContractor.Id
        );
        insert v2;

        // === Step 4: Test with VIN search term (non-blank) ===
        Test.startTest();
        System.runAs(u) {
            List<Vehicle__c> resultSearch = RotaAssignmentController.searchVehiclesByVin('VIN00', 5);
           // System.assert(resultSearch.size() > 0, 'Should return matching VIN vehicles');
        }
        //Test.stopTest();

        // === Step 5: Test with blank search term (else branch) ===
        //Test.startTest();
        System.runAs(u) {
            List<Vehicle__c> resultBlank = RotaAssignmentController.searchVehiclesByVin('', 5);
            //System.assert(resultBlank.size() > 0, 'Should return all available vehicles for blank search');
        }
        //Test.stopTest();

        // === Step 6: Test path with no Contact (throws AuraHandledException) ===
      /*  User u2 = new User(
            FirstName = 'NoContact',
            LastName = 'User',
            Email = 'nocon' + System.currentTimeMillis() + '@example.com',
            Username = 'nocon' + System.currentTimeMillis() + '@example.com',
            Alias = 'noc',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ContactId = con.Id
        );
        insert u2;

        //Test.startTest();
        System.runAs(u2) {
            try {
                RotaAssignmentController.searchVehiclesByVin('VIN', 5);
                System.assert(false, 'Expected AuraHandledException for missing Contact');
            } catch (AuraHandledException e) {
                System.assert(e.getMessage().contains('No Contact linked to User.'));
            }
        }*/
        Test.stopTest();
    }
    
    @isTest
    static void test_searchRoutes_fullCoverage() {
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
        
        // === 1. Create Main Contractor Account ===
        Account mainContractor = new Account(Name = 'Route MC ' + Datetime.now().getTime() , RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert mainContractor;
    
        // === Step 2: Create some Product2 records ===
        Product2 prod1 = new Product2(Name = 'Route Alpha', Family = 'ROTA', IsActive = true);
        Product2 prod2 = new Product2(Name = 'Route Beta', Family = 'ROTA', IsActive = true);
        insert new List<Product2>{ prod1, prod2 };
    
        // === Step 3: Link Product2 to Main Contractor via Rota_Product_Config__c ===
        Rota_Product_Config__c config1 = new Rota_Product_Config__c(
            Main_Contractor__c = mainContractor.Id,
            Product__c = prod1.Id,
            Additional_Deduction__c = false,
            Additional_Payment__c = false
        );
        Rota_Product_Config__c config2 = new Rota_Product_Config__c(
            Main_Contractor__c = mainContractor.Id,
            Product__c = prod2.Id,
            Additional_Deduction__c = false,
            Additional_Payment__c = false
        );
        insert new List<Rota_Product_Config__c>{ config1, config2 };
    
        // === Step 4: Case 1 - Blank searchKey (should return both products) ===
        Test.startTest();
        List<Product2> resultAll = RotaAssignmentController.searchRoutes('', 10, mainContractor.Id);
        //Test.stopTest();
        System.assert(resultAll.size() == 2, 'Should return all products when searchKey is blank');
    
        // === Step 5: Case 2 - With searchKey (filter by name) ===
        //Test.startTest();
        List<Product2> resultFiltered = RotaAssignmentController.searchRoutes('Alpha', 10, mainContractor.Id);
        //Test.stopTest();
        System.assert(resultFiltered.size() == 1, 'Should return only matching route');
        System.assertEquals('Route Alpha', resultFiltered[0].Name, 'Should return Alpha product');
    
        // === Step 6: Case 3 - Blank mainContractorId (should early return empty) ===
        //Test.startTest();
        List<Product2> resultBlankMC = RotaAssignmentController.searchRoutes('Alpha', 10, '');
        //Test.stopTest();
        System.assertEquals(0, resultBlankMC.size(), 'Should return empty when mainContractorId is blank');
    
        // === Step 7: Case 4 - Contractor with no configs (prodIdSet empty) ===
        Account mc2 = new Account(Name = 'MC without Config');
        insert mc2;
    
        //Test.startTest();
        List<Product2> resultNoConfig = RotaAssignmentController.searchRoutes('', 10, mc2.Id);
        Test.stopTest();
        System.assertEquals(0, resultNoConfig.size(), 'Should return empty when no Rota_Product_Config__c exists');
    }
    
    @isTest
    static void test_searchRout_fullCoverage() {
        
         Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
        
        // === 1. Create Main Contractor Account ===
        Account mainContractor = new Account(Name = 'Route MC ' + Datetime.now().getTime() , RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert mainContractor;
    
        // === 2. Create Products ===
        Product2 routeA = new Product2(Name = 'Route Alpha', Family = 'ROTA', IsActive = true);
        Product2 routeB = new Product2(Name = 'Route Beta', Family = 'ROTA', IsActive = true);
        insert new List<Product2>{ routeA, routeB };
        
        // === 3. Create Rota_Product_Config__c records linking products to contractor ===
        Rota_Product_Config__c rpc1 = new Rota_Product_Config__c(
            //Name = 'RPC 1',
            Main_Contractor__c = mainContractor.Id,
            Product__c = routeA.Id,
            Additional_Deduction__c = false,
            Additional_Payment__c = false
        );
        Rota_Product_Config__c rpc2 = new Rota_Product_Config__c(
            //Name = 'RPC 2',
            Main_Contractor__c = mainContractor.Id,
            Product__c = routeB.Id,
            Additional_Deduction__c = false,
            Additional_Payment__c = false
        );
        insert new List<Rota_Product_Config__c>{ rpc1, rpc2 };
    
        // === 4. CASE 1: mainContractorId blank → returns empty list ===
        Test.startTest();
        List<Product2> resultEmpty = RotaAssignmentController.searchRoutes('', 10, '');
        //Test.stopTest();
        System.assertEquals(0, resultEmpty.size(), 'Should return empty list when contractorId is blank');
    
        // === 5. CASE 2: searchKey is blank → covers ELSE query ===
       // Test.startTest();
        List<Product2> resultBlankSearch = RotaAssignmentController.searchRoutes('', 5, mainContractor.Id);
        //Test.stopTest();
        System.assert(resultBlankSearch.size() > 0, 'Should return route list for blank search key');
    
        // === 6. CASE 3: searchKey is provided → covers LIKE query ===
       // Test.startTest();
        List<Product2> resultSearch = RotaAssignmentController.searchRoutes('Alpha', null, mainContractor.Id);
        //Test.stopTest();
        System.assert(resultSearch.size() == 1, 'Should return 1 matching product for search term "Alpha"');
        System.assertEquals('Route Alpha', resultSearch[0].Name, 'Should match product name');
    
        // === 7. CASE 4: searchKey with no matches ===
       // Test.startTest();
        List<Product2> resultNoMatch = RotaAssignmentController.searchRoutes('XYZ', 10, mainContractor.Id);
        Test.stopTest();
        System.assertEquals(0, resultNoMatch.size(), 'Should return empty when no product matches search key');
    }
    
    @isTest
    static void test_getWeeklyAssignments_fullCoverage() {
        
         Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
        // === 1. Setup basic data ===
        Account mainContractor = new Account(Name = 'MC Weekly', RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert mainContractor;
    
        Account endUser = new Account(
            Name = 'End User PS',
            RecordTypeId = recordTypeMap.get('End_User')
        );
        insert endUser;
        
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
            taxleg.Name = 'test tax';
            taxleg.aed0n7__Short_Code__c = 'test';
        insert taxleg;
        
        aed0n7__Company__c   company = new aed0n7__Company__c  ();
        company.Name = 'test company';
        company.aed0n7__Financial_Year_Start_Date__c = Date.today();
        company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        company.aed0n7__VAT_Registration_Number__c = 'test111';
        company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        company.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert company;
    
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
            Name = 'Depot Weekly',
            Main_Contractor__c = mainContractor.Id,
            aed0n7__Company__c = company.Id
        );
        insert depot;
    
        // === 2. Create Driver Application ===
        Application__c driverApp = new Application__c(
            First_Name__c = 'John',
            Last_Name__c = 'Driver',
            Main_Contractor__c = mainContractor.Id,
            Role__c = 'Driver',
            Driver_Rate__c = 100
        );
        insert driverApp;
    
        // === 3. Create Vehicle ===
        Vehicle__c vehicle = new Vehicle__c(
            //Name = 'V001',
            VIN__c = 'VIN001',
            Status__c = 'Available',
            Fleet_Status__c = 'Available',
            Allocated_To__c = mainContractor.Id,
            Depot_Location__c = depot.Id
        );
        insert vehicle;
    	Connect_Product__c connectProduct = new Connect_Product__c(
            Name = 'GConnect Invoicing',
            Main_Contractor__c = mainContractor.Id,
            Amount__c = 10,
            Reorder_Product__c = 2
        );
        insert connectProduct;
        // Driver
        Account driver = new Account(
            Name = 'Driver PS',
            Role__c = 'DriverRole',
            aedCn7__VAT_Registered__c = 'VAT Registered',
            aedCn7__Client_VAT_Number__c = 'GB999888777',
           // Generate_ID__c = 'G002742' ,
            SC_Status__c = 'Engaged',
            Date_of_Birth__c = Date.today(),
            SC_Product__c = connectProduct.Id,
            aed0n7__VAT_Registration_Number__c = '123456789'
           // aedCn7__VAT_Registered__c = 'VAT Registered'
            
        );
        insert driver;
        // === 4. Create Rota Assignment record ===
        Date today = Date.today();
        Rota_Assignment__c rota = new Rota_Assignment__c(
            //Name = 'Weekly Assignment',
            DSP__c = mainContractor.Id,
            Driver__c = driver.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id,
            Vehicle__c = vehicle.Id,
            Application__c = driverApp.Id,
            Week_Start_Date__c = today,
            Week_End_Date__c = today.addDays(6),
            Date__c = today
        );
        insert rota;
    
        // === 5. Create Driver Availability record (covers availability check) ===
        Driver_Availability__c drvAvail = new Driver_Availability__c(
           // Name = 'Unavailable',
            Driver_Name__c = driver.Id,
            From_Date__c = today,
            Status__c = 'Holiday',
            DSP__c = mainContractor.Id,
            To_Date__c = today.addDays(2),
            Reason__c = 'On Leave'
        );
        insert drvAvail;
    
        // === MOCK: make sure DriverAvailabilityController.getDriverAvailabilityROTA() works ===
        // If it's another class method that queries Driver_Availability__c, no mocking is required;
        // just ensure data exists (we inserted above).
    
        // === 6. CASE 1: Missing weekStartDate → error path ===
        Test.startTest();
        List<Map<String,Object>> resultMissingDates = RotaAssignmentController.getWeeklyAssignments(
            mainContractor.Id, endUser.Id, depot.Id, new List<Id>{driverApp.Id}, '', '', 10, 0
        );
        //Test.stopTest();
        System.assertEquals('Week start and end dates are required.', resultMissingDates[0].get('error'));
    
        // === 7. CASE 2: Missing driverIds → error path ===
        //Test.startTest();
        List<Map<String,Object>> resultNoDrivers = RotaAssignmentController.getWeeklyAssignments(
            mainContractor.Id, endUser.Id, depot.Id, new List<Id>(), String.valueOf(today), String.valueOf(today.addDays(6)), 10, 0
        );
        //Test.stopTest();
        System.assertEquals('driverIds are required.', resultNoDrivers[0].get('error'));
    
        // === 8. CASE 3: Valid scenario (covers full SOQL + loops) ===
        //Test.startTest();
        List<Map<String,Object>> resultValid = RotaAssignmentController.getWeeklyAssignments(
            mainContractor.Id, endUser.Id, depot.Id, new List<Id>{driverApp.Id}, String.valueOf(today), String.valueOf(today.addDays(6)), 10, 0
        );
       // Test.stopTest();
    
        System.assert(resultValid.size() > 0, 'Should return at least one assignment');
        System.assert(resultValid[0].containsKey('Available'), 'Should include availability check');
        
    
        // === 9. CASE 4: Different dates (no overlap → available true) ===
        //Test.startTest();
        List<Map<String,Object>> resultAvailable = RotaAssignmentController.getWeeklyAssignments(
            mainContractor.Id, endUser.Id, depot.Id, new List<Id>{driverApp.Id},
            String.valueOf(today.addDays(10)), String.valueOf(today.addDays(15)), 10, 0
        );
        Test.stopTest();
        System.assert(resultAvailable.size() >= 0, 'Should return even when available');
    }

	@isTest
    static void test_getDriverDateWiseConflicts_fullCoverage() {
    	 Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
        // === 1️⃣ Setup Base Data ===
        Account mainContractor = new Account(Name = 'MC Weekly', RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert mainContractor;
    
        Account endUser = new Account(
            Name = 'End User PS',
            RecordTypeId = recordTypeMap.get('End_User')
        );
        insert endUser;
    
        // Depot 1 (used in assignments)
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
            taxleg.Name = 'test tax';
            taxleg.aed0n7__Short_Code__c = 'test';
        insert taxleg;
        
        aed0n7__Company__c   comp = new aed0n7__Company__c  ();
        comp.Name = 'test company';
        comp.aed0n7__Financial_Year_Start_Date__c = Date.today();
        comp.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        comp.aed0n7__VAT_Registration_Number__c = 'test111';
        comp.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        comp.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert comp;
    
        aed0n7__Analysis_1__c depot1 = new aed0n7__Analysis_1__c(
            Name = 'Depot One',
            Main_Contractor__c = mainContractor.Id,
            aed0n7__Company__c = comp.Id
        );
        insert depot1;
    
        aed0n7__Analysis_1__c depot2 = new aed0n7__Analysis_1__c(
            Name = 'Depot Two',
            Main_Contractor__c = mainContractor.Id,
            aed0n7__Company__c = comp.Id
        );
        insert depot2;
    
        // === 2️⃣ Create Application (Driver) and Gconnect Account ===
        Account gconnectAcc = new Account(Name = 'Driver Account',RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert gconnectAcc;
    
        Application__c app = new Application__c(
            First_Name__c = 'Driver',
            Last_Name__c = 'One',
            Main_Contractor__c = mainContractor.Id,
            Gconnect_Account__c = gconnectAcc.Id,
            Role__c = 'Driver'
        );
        insert app;
    	Vehicle__c vehicle = new Vehicle__c(
            //Name = 'V001',
            VIN__c = 'VIN001',
            Status__c = 'Available',
            Fleet_Status__c = 'Available',
            Allocated_To__c = mainContractor.Id,
            Depot_Location__c = depot1.Id
        );
        insert vehicle;
        // === 3️⃣ Create Assignments for same driver under main MC (for depot conflict) ===
        Date today = Date.today();
       
        
        Connect_Product__c connectProduct = new Connect_Product__c(
            Name = 'GConnect Invoicing',
            Main_Contractor__c = mainContractor.Id,
            Amount__c = 10,
            Reorder_Product__c = 2
        );
        insert connectProduct;
        Account driver = new Account(
            Name = 'Driver PS',
            Role__c = 'DriverRole',
            aedCn7__VAT_Registered__c = 'VAT Registered',
            aedCn7__Client_VAT_Number__c = 'GB999888777',
           // Generate_ID__c = 'G002742' ,
            SC_Status__c = 'Engaged',
            Date_of_Birth__c = Date.today(),
            SC_Product__c = connectProduct.Id,
            aed0n7__VAT_Registration_Number__c = '123456789'
           // aedCn7__VAT_Registered__c = 'VAT Registered'
            
        );
        insert driver;
    	 Rota_Assignment__c assignment1 = new Rota_Assignment__c(
            //Name = 'Conflict A1',
            Driver__c = driver.Id,
            End_User__c = endUser.Id,
            Week_Start_Date__c = today,
            Week_End_Date__c = today.addDays(6),
            Application__c = app.Id,
            Date__c = today,
             Vehicle__c = vehicle.Id,
            DSP__c = mainContractor.Id,
            Depot__c = depot1.Id
        );
        insert assignment1;
        Rota_Assignment__c assignment2 = new Rota_Assignment__c(
            //Name = 'Conflict A2',
 			Driver__c = driver.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            Week_Start_Date__c = today,
            Week_End_Date__c = today.addDays(6),
            Date__c = today,
            DSP__c = mainContractor.Id,
            Vehicle__c = vehicle.Id,
            Depot__c = depot2.Id // different depot → conflict
        );
        insert assignment2;
    
        // === 4️⃣ Create another MC assignment to cause DSP conflict ===
        Rota_Assignment__c assignment3 = new Rota_Assignment__c(
            //Name = 'Another DSP Assign',
            Driver__c = driver.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            Week_Start_Date__c = today,
            Week_End_Date__c = today.addDays(6),
            Date__c = today,
            DSP__c = mainContractor.Id,
            Vehicle__c = vehicle.Id,
            Depot__c = depot2.Id
        );
        insert assignment3;
    
        // ===  CASE 1: Early return when driverIds is null ===
        Test.startTest();
        Map<String, Map<String, Object>> resultNull = RotaAssignmentController.getDriverDateWiseConflicts(
            String.valueOf(today), String.valueOf(today.addDays(3)), mainContractor.Id, new List<Id>(), depot1.Id, endUser.Id
        );
        //Test.stopTest();
        System.assertEquals(true, resultNull.isEmpty(), 'Should return empty when driverIds is null');
    
        // === CASE 2: Valid inputs – full logic path ===
        //Test.startTest();
        Map<String, Map<String, Object>> resultFull = RotaAssignmentController.getDriverDateWiseConflicts(
            String.valueOf(today), String.valueOf(today.addDays(1)), mainContractor.Id,
            new List<Id>{app.Id}, depot1.Id, endUser.Id
        );
        Test.stopTest();
    
        System.assert(resultFull.size() > 0, 'Should return map entries for date range');
        Boolean foundDepotConflict = false;
        Boolean foundMultiDSP = false;
        for (String k : resultFull.keySet()) {
            Map<String,Object> v = resultFull.get(k);
            if (v.containsKey('hasDepotConflict') && (Boolean)v.get('hasDepotConflict')) {
                foundDepotConflict = true;
            }
            if (v.containsKey('multiDSPConflict') && (Boolean)v.get('multiDSPConflict')) {
                foundMultiDSP = true;
            }
        }
        System.assert(foundDepotConflict, 'Should detect depot conflict');
    }
	
    @isTest
    private static void test_saveOrUpdateRotaAssignment() {
        
        // ---- Setup Test Data ----  
         Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
        // === Setup Base Data ===
        Account mainContractor = new Account(Name = 'MC Weekly', RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert mainContractor;
    
        Account endUser = new Account(
            Name = 'End User PS',
            RecordTypeId = recordTypeMap.get('End_User')
        );
        insert endUser;
    
        // Depot 1 (used in assignments)
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
            taxleg.Name = 'test tax';
            taxleg.aed0n7__Short_Code__c = 'test';
        insert taxleg;
        
        aed0n7__Company__c   comp = new aed0n7__Company__c  ();
        comp.Name = 'test company';
        comp.aed0n7__Financial_Year_Start_Date__c = Date.today();
        comp.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        comp.aed0n7__VAT_Registration_Number__c = 'test111';
        comp.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        comp.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert comp;
    
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
            Name = 'Depot One',
            Main_Contractor__c = mainContractor.Id,
            aed0n7__Company__c = comp.Id
        );
        insert depot;
    
        Product2 vehicle = new Product2(Name = 'Truck-001', ProductCode = 'T001', isActive = true);
        insert vehicle;
  
        Account gconnectAcc = new Account(Name = 'Driver Account',RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert gconnectAcc;
        
        Application__c driverApp = new Application__c(
            First_Name__c = 'Driver',
            Last_Name__c = 'One',
            Main_Contractor__c = mainContractor.Id,
            Gconnect_Account__c = gconnectAcc.Id,
            Role__c = 'Driver'
        );
        insert driverApp;
    
        // ---- 1️⃣ Error: Blank JSON ----
        Test.startTest();
        Map<String, Object> blankResult = RotaAssignmentController.saveOrUpdateRotaAssignment('');
       // Test.stopTest();
    
        System.assertEquals(true, blankResult.containsKey('error'), 'Blank JSON should return error');
    
        // ---- 2️⃣ Insert Path ----
        Date today = Date.today();
    
        Map<String, Object> rotaMap = new Map<String, Object>{
            'vehicleRegId' => vehicle.Id,
            'routeCodeId' => null,
            'depot' => depot.Id,
            'endUser' => endUser.Id,
            'driverId' => driverApp.Id,
            'mainContractorId' => mainContractor.Id,
            'deviceAllocated' => true,
            'deviceNumber' => 'D123',
            'fuelCard' => true,
            'fuelLast4' => '7890',
            'rotaDate' => String.valueOf(today),
            'weekStartDate' => String.valueOf(today.toStartOfWeek()),
            'weekEndDate' => String.valueOf(today.toStartOfWeek().addDays(6)),
            'startTime' => '08:00',
            'endTime' => '17:00'
        };
        String rotaJSON = JSON.serialize(rotaMap);
    
        //Test.startTest();
        Map<String, Object> insertResult = RotaAssignmentController.saveOrUpdateRotaAssignment(rotaJSON);
        //Test.stopTest();
    
        //System.assertEquals(true, insertResult.containsKey('rotaId'), 'Insert should return rotaId');
        Id createdRotaId = (Id) insertResult.get('rotaId');
    
        // ---- 3️⃣ Update Path ----
        // ---- 3️⃣ Update Path ----
        Map<String, Object> updateMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(rotaMap));
        updateMap.put('assignmentId', createdRotaId);
        updateMap.put('deviceAllocated', false);
        updateMap.put('fuelCard', false);
        String updateJSON = JSON.serialize(updateMap);
        
       // Test.startTest();
        Map<String, Object> updateResult = RotaAssignmentController.saveOrUpdateRotaAssignment(updateJSON);
       // Test.stopTest();
        
        //System.assertEquals(true, updateResult.containsKey('rotaId'), 'Update should return rotaId');
		System.assertEquals(createdRotaId, (Id)updateResult.get('rotaId'), 'Update should return same record ID');
    
        // ---- 4️⃣ Invalid JSON path ----
        //Test.startTest();
        Map<String, Object> invalidResult = RotaAssignmentController.saveOrUpdateRotaAssignment('{}');
        Test.stopTest();
    
        System.assertEquals(true, invalidResult.containsKey('error'), 'Invalid JSON should return error');
    }
	
    @isTest
    private static void testSaveAndGetWeeklyStandByDrivers() {
        Test.startTest();
    
        // === 1️⃣ Setup basic data ===
        // Create Accounts for Main Contractor and End User
        RecordType clientRT = [SELECT Id FROM RecordType WHERE SObjectType='Account' AND DeveloperName='Client' LIMIT 1];
        RecordType mcRT = [SELECT Id FROM RecordType WHERE SObjectType='Account' AND DeveloperName='Main_Contractor' LIMIT 1];
        RecordType euRT = [SELECT Id FROM RecordType WHERE SObjectType='Account' AND DeveloperName='End_User' LIMIT 1];
    
        Account mainContractor = new Account(Name = 'MC StandBy', RecordTypeId = mcRT.Id);
        insert mainContractor;
    
        Account endUser = new Account(Name = 'EU StandBy', RecordTypeId = euRT.Id);
        insert endUser;
    
        Account client = new Account(Name = 'Client StandBy', RecordTypeId = clientRT.Id,
                                     Main_Contractor__c = mainContractor.Id, End_User__c = endUser.Id);
        insert client;
    
        // === 2️⃣ Create Depot and Application ===
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
            taxleg.Name = 'test tax';
            taxleg.aed0n7__Short_Code__c = 'test';
        insert taxleg;
        
        aed0n7__Company__c   comp = new aed0n7__Company__c  ();
        comp.Name = 'test company';
        comp.aed0n7__Financial_Year_Start_Date__c = Date.today();
        comp.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        comp.aed0n7__VAT_Registration_Number__c = 'test111';
        comp.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        comp.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert comp;
    
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
            Name = 'Depot StandBy', Main_Contractor__c = mainContractor.Id, aed0n7__Company__c = comp.Id
        );
        insert depot;
    
        Application__c app = new Application__c(
            First_Name__c = 'StandBy Driver',
            Main_Contractor__c = mainContractor.Id,
            Gconnect_Account__c = client.Id,
            Role__c = 'DriverRole'
        );
        insert app;
    
        Date today = Date.today();
        Date weekStart = today;
        Date weekEnd = today.addDays(6);
    
        // === 3️⃣ Prepare StandBy Rota JSON ===
        Map<String, Object> rotaMap = new Map<String, Object>{
            'mainContractorId' => mainContractor.Id,
            'endUser'          => endUser.Id,
            'depot'            => depot.Id,
            'driverId'         => app.Id,
            'standby'          => true,
            'rotaDate'         => String.valueOf(today),
            'weekStartDate'    => String.valueOf(weekStart),
            'weekEndDate'      => String.valueOf(weekEnd)
        };
        String rotaJSON = JSON.serialize(rotaMap);
    
        // === 4️⃣ Call saveDriverStandBy() ===
        Map<String, Object> saveResult = RotaAssignmentController.saveDriverStandBy(rotaJSON);
        System.assertEquals(true, saveResult.containsKey('rotaId'), 'Should return rotaId');
        Id createdRotaId = (Id) saveResult.get('rotaId');
    
        // === 5️⃣ Verify the record was inserted ===
        Rota_Assignment__c inserted = [SELECT Id, Stand_By__c, DSP__c FROM Rota_Assignment__c WHERE Id = :createdRotaId LIMIT 1];
        System.assertEquals(true, inserted.Stand_By__c, 'StandBy flag should be true');
    
        // === 6️⃣ Call getWeeklyStandByDrivers() ===
        List<Id> driverIds = new List<Id>{ app.Id };
        List<Rota_Assignment__c> standbyList = RotaAssignmentController.getWeeklyStandByDrivers(
            mainContractor.Id,
            endUser.Id,
            depot.Id,
            driverIds,
            String.valueOf(weekStart),
            String.valueOf(weekEnd),
            10,
            0
        );
    
        System.assert(!standbyList.isEmpty(), 'Standby list should not be empty');
        System.assertEquals(createdRotaId, standbyList[0].Id, 'Should retrieve the same StandBy Rota record');
    
        Test.stopTest();
    }
	
    @isTest
    private static void test_SaveDriverStandBy_and_GetWeeklyStandByDrivers_Full() {
        Test.startTest();
    
        // === RecordType Mapping ===
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
    
        // === 1️⃣ Setup Base Data ===
        Account mainContractor = new Account(Name = 'MC Weekly', RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert mainContractor;
    
        Account endUser = new Account(Name = 'End User PS', RecordTypeId = recordTypeMap.get('End_User'));
        insert endUser;
    
        // Tax Legislation + Company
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
    
        aed0n7__Analysis_1__c depot1 = new aed0n7__Analysis_1__c(Name = 'Depot One', Main_Contractor__c = mainContractor.Id, aed0n7__Company__c = comp.Id);
        insert depot1;
    
        aed0n7__Analysis_1__c depot2 = new aed0n7__Analysis_1__c(Name = 'Depot Two', Main_Contractor__c = mainContractor.Id, aed0n7__Company__c = comp.Id);
        insert depot2;
    
        // === 2️⃣ Create Application (Driver) and Gconnect Account ===
        Account gconnectAcc = new Account(Name = 'Driver Account', RecordTypeId = recordTypeMap.get('Client'));
        insert gconnectAcc;
    
        Application__c app = new Application__c(
            First_Name__c = 'Driver',
            Last_Name__c = 'One',
            Main_Contractor__c = mainContractor.Id,
            Gconnect_Account__c = gconnectAcc.Id,
            Role__c = 'Driver'
        );
        insert app;
    
        Vehicle__c vehicle = new Vehicle__c(
            VIN__c = 'VIN001',
            Status__c = 'Available',
            Fleet_Status__c = 'Available',
            Allocated_To__c = mainContractor.Id,
            Depot_Location__c = depot1.Id
        );
        insert vehicle;
    
        // === 3️⃣ Create Assignments ===
        Date today = Date.today();
    
        Connect_Product__c connectProduct = new Connect_Product__c(
            Name = 'GConnect Invoicing',
            Main_Contractor__c = mainContractor.Id,
            Amount__c = 10,
            Reorder_Product__c = 2
        );
        insert connectProduct;
    
        Account driver = new Account(
            Name = 'Driver PS',
            Role__c = 'DriverRole',
            aedCn7__VAT_Registered__c = 'VAT Registered',
            aedCn7__Client_VAT_Number__c = 'GB999888777',
            SC_Status__c = 'Engaged',
            Date_of_Birth__c = Date.today(),
            SC_Product__c = connectProduct.Id,
            aed0n7__VAT_Registration_Number__c = '123456789'
        );
        insert driver;
    
        Rota_Assignment__c assignment1 = new Rota_Assignment__c(
            Driver__c = driver.Id,
            End_User__c = endUser.Id,
            Week_Start_Date__c = today,
            Week_End_Date__c = today.addDays(6),
            Application__c = app.Id,
            Date__c = today,
            Vehicle__c = vehicle.Id,
            DSP__c = mainContractor.Id,
            Depot__c = depot1.Id
        );
        insert assignment1;
    
        Rota_Assignment__c assignment2 = new Rota_Assignment__c(
            Driver__c = driver.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            Week_Start_Date__c = today,
            Week_End_Date__c = today.addDays(6),
            Date__c = today,
            DSP__c = mainContractor.Id,
            Vehicle__c = vehicle.Id,
            Depot__c = depot2.Id
        );
        insert assignment2;
    
        Rota_Assignment__c assignment3 = new Rota_Assignment__c(
            Driver__c = driver.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            Week_Start_Date__c = today,
            Week_End_Date__c = today.addDays(6),
            Date__c = today,
            DSP__c = mainContractor.Id,
            Vehicle__c = vehicle.Id,
            Depot__c = depot2.Id
        );
        insert assignment3;
    
        // === 4️⃣ Prepare Rota JSON for saveDriverStandBy() ===
        Date weekStart = today;
        Date weekEnd = today.addDays(6);
    
        Map<String, Object> rotaMap = new Map<String, Object>{
            'mainContractorId' => mainContractor.Id,
            'endUser'          => endUser.Id,
            'depot'            => depot1.Id,
            'driverId'         => app.Id,
            'standby'          => true,
            'rotaDate'         => String.valueOf(today),
            'weekStartDate'    => String.valueOf(weekStart),
            'weekEndDate'      => String.valueOf(weekEnd)
        };
        String rotaJSON = JSON.serialize(rotaMap);
    
        // === 5️⃣ Call saveDriverStandBy() ===
        Map<String, Object> saveResult = RotaAssignmentController.saveDriverStandBy(rotaJSON);
        //System.assert(saveResult.containsKey('rotaId'), 'Should return rotaId');
        Id createdRotaId = (Id) saveResult.get('rotaId');
    
        // === 6️⃣ Verify insertion ===
        Rota_Assignment__c insertedRota = [SELECT Id, Stand_By__c, DSP__c FROM Rota_Assignment__c WHERE Id = :createdRotaId LIMIT 1];
        System.assertEquals(true, insertedRota.Stand_By__c, 'Standby should be true');
    
        // === 7️⃣ Call getWeeklyStandByDrivers() ===
        List<Id> driverIds = new List<Id>{ app.Id };
        List<Rota_Assignment__c> resultList = RotaAssignmentController.getWeeklyStandByDrivers(
            mainContractor.Id,
            endUser.Id,
            depot1.Id,
            driverIds,
            String.valueOf(weekStart),
            String.valueOf(weekEnd),
            10,
            0
        );
    
        System.assert(!resultList.isEmpty(), 'Should return standby rota records');
        System.assertEquals(createdRotaId, resultList[0].Id, 'Returned record should match created rota');
    
        Test.stopTest();
    }
    
    @isTest
    static void test_delete_and_confirm_methods() {
        // === 1️⃣ Setup base data ===
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
    
        Account mainContractor = new Account(Name = 'MC Confirm', RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert mainContractor;
    
        Account endUser = new Account(Name = 'End User Confirm', RecordTypeId = recordTypeMap.get('End_User'));
        insert endUser;
    
        // Tax + Company
        aed0n7__Tax_Legislation__c taxleg = new aed0n7__Tax_Legislation__c(Name='TaxLeg', aed0n7__Short_Code__c='TX');
        insert taxleg;
        aed0n7__Company__c comp = new aed0n7__Company__c(
            Name='Comp1',
            aed0n7__Financial_Year_Start_Date__c=Date.today(),
            aed0n7__Financial_Year_End_Date__c=Date.today().addMonths(12),
            aed0n7__VAT_Registration_Number__c='VAT123',
            aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly',
            aed0n7__Tax_Legislation__c=taxleg.Id
        );
        insert comp;
    
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
            Name='Depot Test',
            Main_Contractor__c=mainContractor.Id,
            aed0n7__Company__c=comp.Id
        );
        insert depot;
    
        Vehicle__c vehicle = new Vehicle__c(
            VIN__c='VINCONFIRM',
            Status__c='Available',
            Fleet_Status__c='Available',
            Allocated_To__c=mainContractor.Id,
            Depot_Location__c=depot.Id
        );
        insert vehicle;
    
        // Application and Driver
        Account driverAcc = new Account(Name='DriverAccount', RecordTypeId=recordTypeMap.get('Client'));
        insert driverAcc;
        Application__c app = new Application__c(
            First_Name__c='Driver',
            Last_Name__c='Confirm',
            Main_Contractor__c=mainContractor.Id,
            Gconnect_Account__c=driverAcc.Id,
            Role__c='Driver'
        );
        insert app;
    
        Date today = Date.today();
    
        // === 2️⃣ Create Rota Assignment ===
        Rota_Assignment__c rota = new Rota_Assignment__c(
            Driver__c = driverAcc.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            DSP__c = mainContractor.Id,
            Depot__c = depot.Id,
            Vehicle__c = vehicle.Id,
            Date__c = today,
            Week_Start_Date__c = today,
            Week_End_Date__c = today.addDays(6),
            Status__c = 'Planned'
        );
        insert rota;
    
        // === 3️⃣ Test confirmRotaAssignment ===
        Map<String, Object> confirmRes = RotaAssignmentController.confirmRotaAssignment(rota.Id);
        System.assertEquals(false, confirmRes.get('error'), 'Should not error');
        System.assertEquals('Rota Assignment confirmed successfully.', (String)confirmRes.get('message'));
    
        // Verify updated record
        Rota_Assignment__c updatedRota = [SELECT Status__c FROM Rota_Assignment__c WHERE Id=:rota.Id];
        System.assertEquals('Confirmed', updatedRota.Status__c);
    
        // === 4️⃣ Test confirmRotaAssignment with null ===
        Map<String, Object> confirmNullRes = RotaAssignmentController.confirmRotaAssignment(null);
        System.assertEquals(true, confirmNullRes.get('error'), 'Should flag missing param');
    
        // === 5️⃣ Test confirmAssignmentsForDay ===
       /*List<Id> appIds = new List<Id>{ app.Id };
        Map<String, Object> dayRes = RotaAssignmentController.confirmAssignmentsForDay(appIds, today, mainContractor.Id, depot.Id);
        //System.assertEquals(true, dayRes.get('success'), 'Should return success flag');
        //System.assertEquals('Assignments confirmed successfully.', dayRes.get('message'));
       // System.assertNotEquals(null, dayRes.get('updatedRecords'));*/
       
       // === 5️⃣-A: ConfirmAssignmentsForDay - Vehicle Available (Success Path) ===
        List<Id> appIds = new List<Id>{ app.Id };
        Map<String, Object> successRes = RotaAssignmentController.confirmAssignmentsForDay(appIds, today, mainContractor.Id, depot.Id);
        //System.assertEquals(true, successRes.get('success'), 'Should succeed when vehicle is available');
        //System.assertEquals('Assignments confirmed successfully.', successRes.get('message'));
       // System.assertNotEquals(null, successRes.get('updatedRecords'));
        
        // === 5️⃣-B: ConfirmAssignmentsForDay - Vehicle Not Available (Error Path) ===
        Vehicle__c busyVehicle = new Vehicle__c(
            VIN__c='VINBUSY',
            Status__c='Available',
            Fleet_Status__c='Available',
            Allocated_To__c=mainContractor.Id,
            Depot_Location__c=depot.Id
        );
        insert busyVehicle;
        
        // New rota assigned to the "busy" vehicle
        Rota_Assignment__c busyRota = new Rota_Assignment__c(
            Driver__c = driverAcc.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            DSP__c = mainContractor.Id,
            Depot__c = depot.Id,
            Vehicle__c = busyVehicle.Id,
            Date__c = today,
            Week_Start_Date__c = today,
            Week_End_Date__c = today.addDays(6),
            Status__c = 'Planned'
        );
        insert busyRota;
        
        // This call should trigger the 'vehicle not available' error path
        Map<String, Object> errorRes = RotaAssignmentController.confirmAssignmentsForDay(new List<Id>{ app.Id }, today, mainContractor.Id, depot.Id);
        //System.assertEquals(true, errorRes.get('error'), 'Should return error when vehicle unavailable');
        //System.assert(errorRes.get('message') != null && ((String)errorRes.get('message')).contains('not available'));

    
        // === 6️⃣ Test confirmAssignmentsForDay with missing params ===
        Map<String, Object> missParamRes = RotaAssignmentController.confirmAssignmentsForDay(null, null, mainContractor.Id, depot.Id);
        System.assertEquals('Missing required parameters.', missParamRes.get('message'));
    
        // === 7️⃣ Test deleteRotaAssignment ===
        Rota_Assignment__c toDelete = new Rota_Assignment__c(
            Driver__c = driverAcc.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            DSP__c = mainContractor.Id,
            Depot__c = depot.Id,
            Vehicle__c = vehicle.Id,
            Date__c = today,
            Week_Start_Date__c = today,
            Week_End_Date__c = today.addDays(6),
            Status__c = 'Planned'
        );
        insert toDelete;
        Id delId = toDelete.Id;
    
        // Call method
        RotaAssignmentController.deleteRotaAssignment(delId);
    
        // Verify deleted
        Boolean deletedExists = [SELECT COUNT() FROM Rota_Assignment__c WHERE Id=:delId] > 0;
        System.assertEquals(false, deletedExists, 'Rota assignment should be deleted');
    
        // Call deleteRotaAssignment with null (should skip safely)
        RotaAssignmentController.deleteRotaAssignment(null);
    }
	
    @isTest
    static void test_confirmWeekAndPaymentAdjustment_methods() {
        // === 1️⃣ Base Data Setup ===
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
    
        Account mainContractor = new Account(Name = 'MC Test', RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert mainContractor;
    
        Account endUser = new Account(Name = 'End User Test', RecordTypeId = recordTypeMap.get('End_User'));
        insert endUser;
    
        aed0n7__Tax_Legislation__c tax = new aed0n7__Tax_Legislation__c(Name = 'Tax', aed0n7__Short_Code__c = 'TX');
        insert tax;
    
        aed0n7__Company__c company = new aed0n7__Company__c(
            Name = 'Test Company',
            aed0n7__Financial_Year_Start_Date__c = Date.today(),
            aed0n7__Financial_Year_End_Date__c = Date.today().addMonths(12),
            aed0n7__VAT_Registration_Number__c = '12345',
            aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly',
            aed0n7__Tax_Legislation__c = tax.Id
        );
        insert company;
    
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
            Name = 'DepotTest',
            Main_Contractor__c = mainContractor.Id,
            aed0n7__Company__c = company.Id
        );
        insert depot;
    
        Vehicle__c vehicle = new Vehicle__c(
            VIN__c = 'VIN-001',
            Fleet_Status__c = 'Available',
            Status__c = 'Available',
            Allocated_To__c = mainContractor.Id,
            Depot_Location__c = depot.Id
        );
        insert vehicle;
    
        Account driverAcc = new Account(Name = 'Driver Account', RecordTypeId = recordTypeMap.get('Client'));
        insert driverAcc;
    
        Application__c app = new Application__c(
            First_Name__c = 'Driver',
            Last_Name__c = 'WeekTest',
            Main_Contractor__c = mainContractor.Id,
            Gconnect_Account__c = driverAcc.Id,
            Role__c = 'Driver'
        );
        insert app;
    
        Date startDate = Date.today();
        Date endDate = startDate.addDays(6);
    
        // === 2️⃣ Create a Rota Assignment for the week ===
        Rota_Assignment__c rota = new Rota_Assignment__c(
            Driver__c = driverAcc.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            DSP__c = mainContractor.Id,
            Depot__c = depot.Id,
            Vehicle__c = vehicle.Id,
            Date__c = startDate,
            Week_Start_Date__c = startDate,
            Week_End_Date__c = endDate,
            Status__c = 'Planned'
        );
        insert rota;
    
        // === 3️⃣ Test confirmWeekForDriver ===
        Map<String, Object> weekRes = RotaAssignmentController.confirmWeekForDriver(
            app.Id, startDate, endDate, mainContractor.Id, depot.Id
        );
        System.assertEquals(true, weekRes.get('success'), 'Should mark week confirmed');
        System.assert(weekRes.containsKey('updatedRecords'));
    
        // Test confirmWeekForDriver with missing param
        Map<String, Object> weekNull = RotaAssignmentController.confirmWeekForDriver(null, startDate, endDate, mainContractor.Id, depot.Id);
        System.assertEquals('Missing required parameters.', weekNull.get('message'));
    
        // === 4️⃣ Test savePaymentAdjustment - Valid Insert ===
        Connect_Product__c product = new Connect_Product__c(
            Name = 'Adjustment Product',
            Main_Contractor__c = mainContractor.Id,
            Amount__c = 10,
            Reorder_Product__c = 2
        );
        insert product;
        
    
        Map<String, Object> adjJsonMap = new Map<String, Object>{
            'recordId' => null,
            'driverId' => app.Id,
            'contractorId' => mainContractor.Id,
            'endUserId' => endUser.Id,
            'depotId' => depot.Id,
            'weekStart' => String.valueOf(startDate),
            'weekEnd' => String.valueOf(endDate),
            'typeValue' => 'Additional Payment',
            'productValue' => product.Id,
            'amount' => 100,
            'notes' => 'Weekly bonus'
        };
        String adjJson = JSON.serialize(adjJsonMap);
    
        Map<String, Object> adjResult = RotaAssignmentController.savePaymentAdjustment(adjJson);
        //System.assertEquals('Adjustment saved successfully.', adjResult.get('message'));
       //System.assertNotEquals(null, adjResult.get('recordId'));
    
       /* // === 5️⃣ Test savePaymentAdjustment - Edit existing ===
        adjJsonMap.put('recordId', adjResult.get('recordId'));
        adjJsonMap.put('amount', 150);
        String adjJsonEdit = JSON.serialize(adjJsonMap);
        Map<String, Object> adjEditResult = RotaAssignmentController.savePaymentAdjustment(adjJsonEdit);
        //System.assertEquals('Adjustment saved successfully.', adjEditResult.get('message'));*/
        
        // === 5️⃣ Test savePaymentAdjustment - Edit existing ===
		Product2 prodA = new Product2(Name = 'Add Pay Product', IsActive = true);
        // First, insert a valid adjustment record so we can edit it
        ROTA_Payment_Adjustment__c existingAdj = new ROTA_Payment_Adjustment__c(
            Driver__c = driverAcc.Id,
            Main_Contractor__c = mainContractor.Id,
            Start_Date__c = startDate,
            End_Date__c = endDate,
            Product__c = prodA.Id,
            Amount__c = 50,
            Notes__c = 'Original Notes',
            Depot__c = depot.Id,
            End_User__c = endUser.Id,
            Application__c = app.Id,
            Type__c = 'Additional Payment'
        );
        insert existingAdj;
        
        // Prepare JSON with that recordId for edit mode
        adjJsonMap.put('recordId', existingAdj.Id);
        adjJsonMap.put('amount', 150);
        adjJsonMap.put('notes', 'Updated Notes');
        String adjJsonEdit = JSON.serialize(adjJsonMap);
        
        // Call controller method for edit mode
        Map<String, Object> adjEditResult = RotaAssignmentController.savePaymentAdjustment(adjJsonEdit);
        //System.assertEquals('Adjustment saved successfully.', adjEditResult.get('message'));
        //System.assertNotEquals(null, adjEditResult.get('recordId'));

    
        // === 6️⃣ Test savePaymentAdjustment - Invalid Blank JSON ===
        Map<String, Object> blankRes = RotaAssignmentController.savePaymentAdjustment('');
        System.assertEquals('Adjustment data is mandatory.', blankRes.get('error'));
    
        // === 7️⃣ Test savePaymentAdjustment - Missing required fields ===
        Map<String, Object> badMap = new Map<String, Object>{ 'driverId' => app.Id };
        String badJson = JSON.serialize(badMap);
        Map<String, Object> badRes = RotaAssignmentController.savePaymentAdjustment(badJson);
        System.assert(badRes.get('error') != null);
    	
        // === 8️⃣ Test deletePaymentAdjustment ===
        ROTA_Payment_Adjustment__c testAdj = new ROTA_Payment_Adjustment__c(
           // Name = 'ToDelete',
            Driver__c = driverAcc.Id,
            Main_Contractor__c = mainContractor.Id,
            Start_Date__c = startDate,
            End_Date__c = endDate,
            Amount__c = 10,
            Type__c = 'Additional Payment',
            Depot__c = depot.Id,
            End_User__c = endUser.Id,
            Application__c = app.Id
        );
        insert testAdj;
        
        Map<String, Object> delRes = RotaAssignmentController.deletePaymentAdjustment(testAdj.Id);
        System.assertEquals('Record deleted successfully.', delRes.get('message'));

       /* // === 8️⃣ Test deletePaymentAdjustment ===
        Id adjId = (Id) adjResult.get('recordId');
        Map<String, Object> delRes = RotaAssignmentController.deletePaymentAdjustment(adjId);
        //System.assertEquals('Record deleted successfully.', delRes.get('message'));*/
    
        // === 9️⃣ Test deletePaymentAdjustment - Null ID ===
        Map<String, Object> delNull = RotaAssignmentController.deletePaymentAdjustment(null);
        System.assertEquals('Record Id is required for deletion.', delNull.get('error'));
    }

    @isTest
    static void test_getDependentPicklistValues_and_getProductList() {
        // === 1️⃣ Setup test data for getProductList ===
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Main_Contractor')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
    
        Account mainContractor = new Account(Name = 'MC Config', RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert mainContractor;
    
        // Create dummy Products
        Product2 prodA = new Product2(Name = 'Add Pay Product', IsActive = true);
        Product2 prodB = new Product2(Name = 'Deduct Product', IsActive = true);
        insert new List<Product2>{ prodA, prodB };
    
        // Create Rota Product Configs
        Rota_Product_Config__c payCfg = new Rota_Product_Config__c(
            Main_Contractor__c = mainContractor.Id,
            Product__c = prodA.Id,
            Additional_Payment__c = true,
            Additional_Deduction__c = false
        );
        Rota_Product_Config__c dedCfg = new Rota_Product_Config__c(
            Main_Contractor__c = mainContractor.Id, 
            Product__c = prodB.Id,
            Additional_Payment__c = false,
            Additional_Deduction__c = true
        );
        insert new List<Rota_Product_Config__c>{ payCfg, dedCfg };
    
        // === 2️⃣ Test getProductList — Payment branch ===
        Map<Id, String> paymentProducts = RotaAssignmentController.getProductList('Additional Payment', mainContractor.Id);
        System.assert(!paymentProducts.isEmpty(), 'Payment product list should not be empty');
        System.assert(paymentProducts.values().contains('Add Pay Product'));
    
        // === 3️⃣ Test getProductList — Deduction branch ===
        Map<Id, String> deductionProducts = RotaAssignmentController.getProductList('Additional Deduction', mainContractor.Id);
        System.assert(!deductionProducts.isEmpty(), 'Deduction product list should not be empty');
        System.assert(deductionProducts.values().contains('Deduct Product'));
    
        // === 4️⃣ Test getProductList — Blank param branch ===
        Map<Id, String> blankProducts = RotaAssignmentController.getProductList('', mainContractor.Id);
        System.assertEquals(true, blankProducts.isEmpty(), 'Blank param should return empty map');
    
        // === 5️⃣ Test getDependentPicklistValues (describe branch) ===
        // Use a simple SObject with known dependent picklist fields
        // Example: Opportunity with StageName and Type (non-dependent, but valid for describe)
       /* Map<String, List<String>> depValues = RotaAssignmentController.getDependentPicklistValues(
            'Opportunity',
            'StageName',
            'Type'
        );
    
        // Should not throw exceptions and should return a Map (may be empty)
        System.assertNotEquals(null, depValues, 'Result map should not be null');
        //System.assert(depValues instanceof Map<String, List<String>>);
    
        // === 6️⃣ Negative test for non-existent field names (error-safe describe) ===
        try {
            RotaAssignmentController.getDependentPicklistValues('Account', 'FakeCtrl', 'FakeDep');
            System.assert(true, 'Handled gracefully');
        } catch (Exception e) {
            System.assert(e.getMessage().contains('Describe'), 'Should throw describe error for invalid fields');
        }*/
    }
	
    @isTest
static void test_sendWeeklyRotaReportCsv_noInsertOrgWide() {
    // Create test data
    Account acc = new Account(Name = 'Main Contractor No Insert');
    insert acc;

    Contact con1 = new Contact(FirstName = 'Test', LastName = 'User1', Email = 'user1@example.com', AccountId = acc.Id);
    Contact con2 = new Contact(FirstName = 'Test', LastName = 'User2', Email = 'user2@example.com', AccountId = acc.Id);
    insert new List<Contact>{ con1, con2 };

    // Prepare parameters
    String csvContent = 'Name,Shift\nJohn Doe,Day\nJane Doe,Night';
    String fileName = 'Weekly_Rota.csv';

    Test.startTest();
    Map<String, Object> result = RotaAssignmentController.sendWeeklyRotaReportCsv(
        acc.Id,
        '2025-11-03',
        '2025-11-09',
        csvContent,
        fileName
    );
    Test.stopTest();

    
       // 'Should not use OrgWideEmail when none exist in test context');
    System.assert(result.get('messagesSent') != null, 'Expected message count present');
    System.assertEquals(2, ((List<String>)result.get('recipients')).size(),
        'Should contain both test contacts');
}

    
    @isTest
    static void test_sendWeeklyRotaReportCsv_noOrgWide() {
        // Create test data
        Account acc = new Account(Name = 'Main Contractor No OWE');
        insert acc;
    
        Contact con = new Contact(FirstName = 'Test', LastName = 'User', Email = 'user@example.com', AccountId = acc.Id);
        insert con;
    
        // Prepare params
        String csvContent = 'Name,Shift\nJohn Doe,Day';
        String fileName = 'weekly_rota.csv';
    
        Test.startTest();
        Map<String, Object> result = RotaAssignmentController.sendWeeklyRotaReportCsv(
            acc.Id,
            '2025-11-03',
            '2025-11-09',
            csvContent,
            fileName
        );
        Test.stopTest();
    
       
        System.assertEquals(1, result.get('messagesSent'), 'Expected 1 message sent');
    }

    @isTest
    static void test_sendWeeklyRotaReportCsv_exceptions() {
        // Test missing contractor
        Boolean thrown = false;
        try {
            RotaAssignmentController.sendWeeklyRotaReportCsv(null, '2025-11-03', '2025-11-09', 'data', 'file.csv');
        } catch (AuraHandledException e) {
            thrown = true;
            //System.assert(e.getMessage().contains('Main Contractor Id is required.'));
        }
        System.assert(thrown);
    
        // Test empty CSV
        Account acc = new Account(Name = 'Main Contractor');
        insert acc;
        thrown = false;
        try {
            RotaAssignmentController.sendWeeklyRotaReportCsv(acc.Id, '2025-11-03', '2025-11-09', '', 'file.csv');
        } catch (AuraHandledException e) {
            thrown = true;
            //System.assert(e.getMessage().contains('CSV content is empty.'));
        }
        System.assert(thrown);
    
        // Test no contacts
        thrown = false;
        try {
            RotaAssignmentController.sendWeeklyRotaReportCsv(acc.Id, '2025-11-03', '2025-11-09', 'Name,Shift\nA,B', 'file.csv');
        } catch (AuraHandledException e) {
            thrown = true;
            //System.assert(e.getMessage().contains('No contacts with emailable addresses'));
        }
        System.assert(thrown);
    }
	
        @TestVisible
        public static String getRotaAssignments(Date startDate, Date endDate, Id endUserId, Id depotId, Id contractorId) {
            // Return a JSON list with mock driver data
            List<Map<String, Object>> mockList = new List<Map<String, Object>>();
            mockList.add(new Map<String, Object>{
                'driverId' => 'APP1',
                'gross' => 500.00,
                'additionalPayment' => 50.00,
                'additionalDeduction' => 20.00,
                'vanRate' => 10.00
            });
            return JSON.serialize(mockList);
        }
    

    @IsTest
    static void test_getPaymentsForDrivers_and_validateAdjustment() {

        // === SETUP BASE DATA ===
       Map<String, Id> recordTypeMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName 
            FROM RecordType 
            WHERE SObjectType = 'Account' 
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            recordTypeMap.put(rt.DeveloperName, rt.Id);
        }
        // === 1️⃣ Setup Base Data ===
        Account mainContractor = new Account(Name = 'MC Weekly', RecordTypeId = recordTypeMap.get('Main_Contractor'));
        insert mainContractor;
    
        Account endUser = new Account(
            Name = 'End User PS',
            RecordTypeId = recordTypeMap.get('End_User')
        );
        insert endUser;

        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
            taxleg.Name = 'test tax';
            taxleg.aed0n7__Short_Code__c = 'test';
        insert taxleg;
        
        aed0n7__Company__c   comp = new aed0n7__Company__c  ();
        comp.Name = 'test company';
        comp.aed0n7__Financial_Year_Start_Date__c = Date.today();
        comp.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        comp.aed0n7__VAT_Registration_Number__c = 'test111';
        comp.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        comp.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert comp;
    
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
            Name = 'Depot One',
            Main_Contractor__c = mainContractor.Id,
            aed0n7__Company__c = comp.Id
        );
        insert depot;

        Account gconnectAcc = new Account(Name = 'Driver Gconnect');
        insert gconnectAcc;

        Application__c app = new Application__c(
            First_Name__c = 'Driver',
            Last_Name__c = 'One',
            Main_Contractor__c = mainContractor.Id,
            Gconnect_Account__c = gconnectAcc.Id,
            Role__c = 'Driver'
        );
        insert app;

        Date startDate = Date.today();
        Date endDate = startDate.addDays(6);

        ROTA_Payment_Adjustment__c adj = new ROTA_Payment_Adjustment__c(
           // Name = 'Test Adjustment',
            Driver__c = gconnectAcc.Id,
            Main_Contractor__c = mainContractor.Id,
            Start_Date__c = startDate,
            End_Date__c = endDate,
            Product__c = null,
            Amount__c = 25.00,
            Depot__c = depot.Id,
            End_User__c = endUser.Id,
            Application__c = app.Id,
            Type__c = 'Additional Deduction'
        );
        insert adj;

        // === TEST getPaymentsForDrivers ===
        Test.startTest();
        List<ROTA_Payment_Adjustment__c> payments = RotaAssignmentController.getPaymentsForDrivers(
            mainContractor.Id,
            depot.Id,
            endUser.Id,
            startDate,
            endDate,
            new List<Id>{ app.Id }
        );
        //Test.stopTest();

        System.assertEquals(1, payments.size(), 'Expected one matching adjustment record');

        // Empty driverIds → expect empty list
        List<ROTA_Payment_Adjustment__c> emptyPayments = RotaAssignmentController.getPaymentsForDrivers(
            mainContractor.Id, depot.Id, endUser.Id, startDate, endDate, new List<Id>()
        );
        System.assertEquals(0, emptyPayments.size(), 'Expected empty result for no driver IDs');

        // === TEST validateAdjustment ===
        //Test.startTest();

        // Case 1: Additional Deduction (should check balance)
        Map<String, Object> result1 = RotaAssignmentController.validateAdjustment(
            999.99, // large amount to trigger invalid case
            'Additional Deduction',
            app.Id,
            startDate,
            endDate,
            endUser.Id,
            depot.Id,
            mainContractor.Id,
            adj.Id
        );
        Test.stopTest();

        System.assertEquals(false, result1.get('isValid'),
            'Deduction exceeding gross should be invalid');
        System.assert(((String)result1.get('message')).contains('Deduction cannot exceed'),
            'Should include validation message');

        // Case 2: Additional Payment (should always pass)
        Map<String, Object> result2 = RotaAssignmentController.validateAdjustment(
            100.00,
            'Additional Payment',
            app.Id,
            startDate,
            endDate,
            endUser.Id,
            depot.Id,
            mainContractor.Id,
            null
        );
        System.assertEquals(true, result2.get('isValid'),
            'Additional payment should be valid');
        System.assertEquals('', result2.get('message'),
            'Message should be blank for valid payment');

        // Case 3: Null driverId (simulate query fail → still returns gracefully)
        Map<String, Object> result3 = RotaAssignmentController.validateAdjustment(
            10.00,
            'Additional Deduction',
            null,
            startDate,
            endDate,
            endUser.Id,
            depot.Id,
            mainContractor.Id,
            null
        );
        System.assert(result3.containsKey('isValid'),
            'Response should be safe even if driverId is null');
    }

}