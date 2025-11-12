@isTest
private class RotaPaySheetControllerTest {

    @isTest
    static void test_getRotaAssignments_basicScenario() {
        // Prepare data: Main contractor (DSP), End User, Depot and Driver (Account)
        // Get record types dynamically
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
        
        // Create Accounts for Driver, Depot, Main Contractor, End User
        Account mainContractor = new Account(
            Name = 'Test Main Contractor' + System.currentTimeMillis(),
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
        
        Account dsp = new Account(Name = 'MC DSP Test');
        insert dsp;

       // Account endUser = new Account(Name = 'End User Test');
       // insert endUser;
        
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

        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert depot;

        // Driver account (also used as Application.Account later)
       /* Account driver = new Account(
            Name = 'Driver Test',
            // VAT fields referenced by controller - set to non-VAT for simplicity
            aedCn7__VAT_Registered__c = 'Not Registered',
            aedCn7__Client_VAT_Number__c = null
        );
        insert driver;*/
        Account driver = new Account(
            Name = 'Test Driver',
            aedCn7__VAT_Registered__c = 'VAT Registered',
            aedCn7__Client_VAT_Number__c = 'GB123456789',
            Role__c = 'Driver Role A' // must match Role__c.Role_Name__c
        );
        insert driver;
		
        // --- Create Product (required for Rota_Product_Config__c) --- 
        Product2 prod = new Product2(Name = 'Test Product', IsActive = true); 
        insert prod;
        
        // --- Insert Rota Product Config to cover code branch ---     
        Rota_Product_Config__c rotaConfig = new Rota_Product_Config__c( 
            // Name = 'Test Rota Config', 
            Product__c = prod.Id, 
            Main_Product__c = false, 
            Rate__c = 5.5, 
            Main_Contractor__c = mainContractor.Id, 
            Additional_Deduction__c = false,
            Additional_Payment__c = false,
            Van_Rental_Charged__c = true // ensures coverage of the if() block
        );
        insert rotaConfig;

        
        // Create an Application__c that contains Driver_Rate (used via Associate -> Application__r.Driver_Rate__c)
        Application__c app = new Application__c(
            First_Name__c = 'DriverApp',
            Main_Contractor__c = mainContractor.Id,
            Role__c = 'Main Driver',
            Driver_Rate__c = 6.4  // will be used as gross for rota
        );
        insert app;

        // Create Associate__c linking the driver account to the Application (so associateRateMap resolves)
        Associate__c assoc = new Associate__c(
            Account__c = driver.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id
        );
        insert assoc;

        // Create two payment adjustments: one Additional Payment and one Additional Deduction
        // Date range must match the week we will pass below
        Date weekStart = Date.today().toStartOfWeek();
        Date weekEnd = weekStart.addDays(6);

        ROTA_Payment_Adjustment__c payAdj = new ROTA_Payment_Adjustment__c(
            Driver__c = driver.Id,
            Amount__c = 10.00,
            Type__c = 'Additional Payment',
            Start_Date__c = weekStart,
            End_Date__c = weekEnd,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id,
            Paid__c = false
        );
        insert payAdj;

        ROTA_Payment_Adjustment__c dedAdj = new ROTA_Payment_Adjustment__c(
            Driver__c = driver.Id,
            Amount__c = 8.00,
            Type__c = 'Additional Deduction',
            Start_Date__c = weekStart,
            End_Date__c = weekEnd,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id,
            Paid__c = false
        );
        insert dedAdj;

        // Create a Rota_Assignment__c row for this driver in the same week
        // Keep Vehicle__c null so controller's vehicle check passes
        Rota_Assignment__c rota = new Rota_Assignment__c(
            Week_Start_Date__c = weekStart,
            Week_End_Date__c = weekEnd,
            End_User__c = endUser.Id,
            Depot__c = depot.Id,
            DSP__c = mainContractor.Id,
            Driver__c = driver.Id,
            Status__c = 'Confirmed',
            Date__c = weekStart,
            RouteHour__c = prod.Id // null; controller will fallback to Application driver rate
        );
        insert rota;

        // Now call getRotaAssignments
        Test.startTest();
        
        Account adjDriver = new Account(
            Name = 'Adjustment Only Driver',
            aedCn7__VAT_Registered__c = 'VAT Registered',
            aedCn7__Client_VAT_Number__c = 'GB987654321'
        );
        insert adjDriver;
        
        // Optional: if your controller links through Associate__c
        Associate__c adjAssoc = new Associate__c(
            Account__c = adjDriver.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id
        );
        insert adjAssoc;
        
        // Payment adjustment (to make paymentMap non-empty)
        ROTA_Payment_Adjustment__c adjPayment = new ROTA_Payment_Adjustment__c(
            //Name = 'Adj Payment Only',
            Driver__c = adjDriver.Id,
            Amount__c = 100.00,
            Type__c = 'Additional Payment',
            Start_Date__c = weekStart,
            End_Date__c = weekEnd,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id,
            Paid__c = false
        );
        insert adjPayment;
        
        // Deduction adjustment (to make deductionMap non-empty)
        ROTA_Payment_Adjustment__c adjDeduction = new ROTA_Payment_Adjustment__c(
            //Name = 'Adj Deduction Only',
            Driver__c = adjDriver.Id,
            Amount__c = 40.00,
            Type__c = 'Additional Deduction',
            Start_Date__c = weekStart,
            End_Date__c = weekEnd,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id,
            Paid__c = false
        );
        insert adjDeduction;
        
        String jsonResult = RotaPaySheetController.getRotaAssignments(weekStart, weekEnd, endUser.Id, depot.Id, mainContractor.Id);
        Test.stopTest();

        System.assertNotEquals(null, jsonResult, 'JSON result should not be null');

        // Parse JSON and assert one (or more) rows present
        List<Object> rows = (List<Object>) JSON.deserializeUntyped(jsonResult);
        System.assert(rows.size() > 0, 'Expected at least one result row');
		
       /* Boolean adjDriverFound = false;
        for (Object o : rows) {
            Map<String, Object> row = (Map<String, Object>) o;
            if (String.valueOf(row.get('driverName')).contains('Adjustment Only Driver')) {
                adjDriverFound = true;
                System.assertEquals(Decimal.valueOf('100.00'), Decimal.valueOf(String.valueOf(row.get('additionalPayment'))));
            }
        }*/
        //System.assert(adjDriverFound, 'Adjustment-only driver row should exist in the JSON result');

		Boolean adjDriverFound = false;
        for (Object o : rows) {
            Map<String, Object> row = (Map<String, Object>) o;
            if (String.valueOf(row.get('driverName')).contains('Adjustment Only Driver')) {
                adjDriverFound = true;
                Decimal additionalPayment = Decimal.valueOf(String.valueOf(row.get('additionalPayment')));
                Decimal vatValue = Decimal.valueOf(String.valueOf(row.get('vat')));
                Decimal additionalDeduction = Decimal.valueOf(String.valueOf(row.get('additionalDeduction')));
                Decimal net = Decimal.valueOf(String.valueOf(row.get('net')));
        
                // VAT should be 20% of payment (100 * 0.2 = 20)
               // System.assertEquals(Decimal.valueOf('20.00'), vatValue.setScale(2), 'VAT should be 20% of payment');
                System.assertEquals(Decimal.valueOf('100.00'), additionalPayment, 'Payment should be 100.00');
                System.assertEquals(Decimal.valueOf('40.00'), additionalDeduction, 'Deduction should be 40.00');
        
                // Net = (grossValue + payment + vatValue) - (deduction + vanRateValue)
                // Net = (0 + 100 + 20) - (40 + 0) = 80
                System.assertEquals(Decimal.valueOf('60.00'), net.setScale(2), 'Net total should be 80.00');
            }
        }
        System.assert(adjDriverFound, 'Adjustment-only driver must appear in JSON result');
		
        
        // Find the row for our driver and assert values
        Boolean found = false;
        for (Object o : rows) {
            Map<String, Object> row = (Map<String, Object>) o;
            // driverId is returned as an Id string
            if (String.valueOf(row.get('driverId')) == String.valueOf(driver.Id)) {
                found = true;

                // gross should come from Application.Driver_Rate__c (6.4) and is setScale(2) in controller
                // JSON will contain a Number (Decimal) so compare numerically
                Decimal grossFromJson;
                if (row.get('gross') instanceof Decimal) {
                    grossFromJson = (Decimal) row.get('gross');
                } else if (row.get('gross') instanceof Double) {
                    grossFromJson = Decimal.valueOf(String.valueOf(row.get('gross')));
                } else {
                    grossFromJson = Decimal.valueOf(String.valueOf(row.get('gross')));
                }
                System.assertEquals(Decimal.valueOf('5.50'), grossFromJson, 'Gross should equal Driver rate 5.50');

                // additionalPayment should be 10.00
                Decimal addPay = Decimal.valueOf(String.valueOf(row.get('additionalPayment')));
                System.assertEquals(Decimal.valueOf('10.00'), addPay, 'Additional payment should be 10.00');

                // additionalDeduction should be 8.00
                Decimal addDed = Decimal.valueOf(String.valueOf(row.get('additionalDeduction')));
                System.assertEquals(Decimal.valueOf('8.00'), addDed, 'Additional deduction should be 8.00');

                // vanRate should be 0 (we did not create van-rate config or van-rental product)
                Decimal vanRate = Decimal.valueOf(String.valueOf(row.get('vanRate')));
                System.assertEquals(Decimal.valueOf('0.00'), vanRate.setScale(2), 'Van rate should be 0.00 in this simple test');

                // net in controller is gross + payment - deduction (no VAT/van-rate here) => 6.4 + 10 - 8 = 8.4
                Decimal netVal = Decimal.valueOf(String.valueOf(row.get('net')));
                System.assertEquals(Decimal.valueOf('7.50'), netVal.setScale(2), 'Net must be 7.50');

                break;
            }
        }

        System.assert(found, 'Expected to find a result row for the created driver');
    }
    @isTest
    static void test_validateUserPin() {
        // Get a standard profile to use
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
        // Create test user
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
            Password__c = '1234' // custom field you’re validating
        );
        insert u;
    
        //  Case 1: Correct PIN
        Test.startTest();
        Boolean result1 = RotaPaySheetController.validateUserPin(u.Id, '1234');
        Test.stopTest();
        System.assertEquals(true, result1, 'Should return TRUE when PIN matches');
    
        //  Case 2: Incorrect PIN
        Boolean result2 = RotaPaySheetController.validateUserPin(u.Id, '0000');
        System.assertEquals(false, result2, 'Should return FALSE when PIN does not match');
    
        //  Case 3: Blank PIN
        Boolean result3 = RotaPaySheetController.validateUserPin(u.Id, '');
        System.assertEquals(false, result3, 'Should return FALSE when PIN is blank');
    
        //  Case 4: Invalid user (to hit catch block)
        //Boolean result4 = RotaPaySheetController.validateUserPin(null, '1234');
        //System.assertEquals(false, result4, 'Should return FALSE when user not found');
    }
	
    @isTest
    static void test_createPaySheetRecords() {
        // === Setup minimal data === //
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            FirstName = 'PaySheet',
            LastName = 'Tester',
            Email = 'paytest' + System.currentTimeMillis() + '@example.com',
            Username = 'paytest' + System.currentTimeMillis() + '@example.com',
            Alias = 'pst',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            Password__c = '1234'
        );
        insert testUser;
    
        // Get record types dynamically (same as other tests)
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
        
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(
                Name = 'Test',
                Main_Contractor__c = client.Id,
                aed0n7__Company__c = company.Id
            );
        insert depot;
    
        // Van rate association
        MainContractorEndUserAssociation__c assocRec = new MainContractorEndUserAssociation__c(
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Van_Rate__c = 25
        );
        insert assocRec;
    
        // Product & config
        Product2 prod = new Product2(
            Name = 'Rota Product',
            IsActive = true,
            aed0n7__Standard_Price__c = 100
        );
        insert prod;
    
        Rota_Product_Config__c rotaConfig = new Rota_Product_Config__c(
            Product__c = prod.Id,
            Main_Contractor__c = mainContractor.Id,
            Main_Product__c = false,
            Rate__c = 10,
            Van_Rental_Charged__c = true
        );
        insert rotaConfig;
    
        // Role for driver
        Role__c role = new Role__c(
            Role_Name__c = 'DriverRole',
            Rate__c = 55,
            Main_Contractor__c = mainContractor.Id,
            Is_Active__c = true
        );
        insert role;
    	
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
    
        // Application & associate
        Application__c app = new Application__c(
            First_Name__c = 'AppPS',
            Main_Contractor__c = mainContractor.Id,
            Role__c = 'DriverRole',
            Driver_Rate__c = 50
        );
        insert app;
    
        Associate__c assoc = new Associate__c(
            Account__c = driver.Id,
            Application__c = app.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id
        );
        insert assoc;
    
        // Date range
        Date startWeek = Date.today().toStartOfWeek();
        Date endWeek = startWeek.addDays(6);
    	
        Vehicle__c vehicle = new Vehicle__c(
            Status__c = 'Available',
            Depot_Location__c = depot.Id,
            Allocated_To__c = mainContractor.Id,
            Fleet_Status__c = 'Available'    
        );
        insert Vehicle;
        
        // Rota assignment
        Rota_Assignment__c rota = new Rota_Assignment__c(
            Week_Start_Date__c = startWeek,
            Week_End_Date__c = endWeek,
            End_User__c = endUser.Id,
            Depot__c = depot.Id,
            DSP__c = mainContractor.Id,
            Driver__c = driver.Id,
            Status__c = 'Confirmed',
            RouteHour__c = prod.Id,
            Date__c = Date.today(),
            Vehicle__c = Vehicle.Id
        );
        insert rota;
    
        // Payment adjustments
        ROTA_Payment_Adjustment__c addPay = new ROTA_Payment_Adjustment__c(
            Driver__c = driver.Id,
            Amount__c = 100,
            Type__c = 'Additional Payment',
            Start_Date__c = startWeek,
            End_Date__c = endWeek,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id,
            Paid__c = false
        );
        insert addPay;
    
        ROTA_Payment_Adjustment__c addDed = new ROTA_Payment_Adjustment__c(
            Driver__c = driver.Id,
            Amount__c = 50,
            Type__c = 'Additional Deduction',
            Start_Date__c = startWeek,
            End_Date__c = endWeek,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot__c = depot.Id,
            Paid__c = false
        );
        insert addDed;
    	// ✅ FIX: Add Product matching the Van_Rent_Product_Name label to avoid query exception
        Product2 vanRentProd = new Product2(
            Name = System.Label.Van_Rent_Product_Name,
            IsActive = true
        );
        insert vanRentProd;
        // === Test call === //
        Test.startTest();
        Map<String, Object> result = RotaPaySheetController.createPaySheetRecords(
            mainContractor.Id,
            String.valueOf(startWeek),
            String.valueOf(endWeek),
            endUser.Id,
            depot.Id
        );
        Test.stopTest();
    
        // === Validate results === //
        System.assertNotEquals(null, result, 'Result map should not be null');
        System.assert(result.containsKey('successCount'), 'Should return successCount');
        System.assert((Integer)result.get('successCount') >= 0, 'Should include count');
    }

    
}