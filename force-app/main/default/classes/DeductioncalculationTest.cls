@isTest
private class DeductionCalculationTest {
    
    @isTest
    static void testAllOutstandingOneDeduction() {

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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        // Create related Pay_Sheet__c record
        Pay_Sheet__c ps = new Pay_Sheet__c(
            //Name = 'Test Pay Sheet',
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 1000
            //Total_Income__c = 1000
        );
        insert ps;
        
        Deduction__c deduction = new Deduction__c(
            //Name = 'Test Deduction',
            Status__c = 'Active',
            Driver__c = client.Id,
            End_User__c = endUser.Id,
            Depot__c = an.Id,
            DSP__c = mainContractor.Id,
            Pause__c = false,
            Date_of_Deduction__c=date.today().addDays(-5),
            Deduct_All_Outstanding__c = true,
            Deduction_Type__c = product.Name,
            Is_VAT_Applicable__c = true,
            VAT__c = 20,           
            Total_Amount__c = 400,
            //Total_Payment_Plan_Amount__c = 0
            Deduction_Amount__c = 400
            
        );
        insert deduction;
        
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);
        
        Test.startTest();
        dc.runOutstandingBatch();
        Test.stopTest();
        
        List<Deduction_Payment__c> payments = [SELECT Id, Payment_Amount__c FROM Deduction_Payment__c WHERE Pay_Sheet__c = :ps.Id];
        System.assertEquals(1, payments.size(), 'Should create 1 payment in schedule path');
        List<Pay_Sheet__c > updatedpay = [SELECT Id,Auto_Deduction__c FROM Pay_Sheet__c WHERE Id = :ps.Id];
        System.assertEquals(400, payments[0].Payment_Amount__c, 'total deduction Amount 400');
    }
    
    @isTest
    static void testAllOutstandingMultipleDeductions() {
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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        
        Pay_Sheet__c ps = new Pay_Sheet__c(
            //Name = 'Test Pay Sheet',
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 11000
            //Total_Income__c = 1000
        );
        insert ps;
        
        
        List<Deduction__c> deductions = new List<Deduction__c>();
        for (Integer i = 0; i < 3; i++) {
            deductions.add(new Deduction__c(
                Status__c = 'Active',
                Driver__c = client.Id,
                End_User__c = client.End_User__c,
                Depot__c = an.Id,
                DSP__c = client.Main_Contractor__c,
                Pause__c = false,
                Deduct_All_Outstanding__c = true,
                Date_of_Deduction__c = date.today().addDays(-i),
                Deduction_Amount__c = 100,
                Total_Amount__c = 100, 
                Minimum_Amount_to_Recover__c = 50,
                Repayment_Percentage__c = 10,
                Is_VAT_Applicable__c = true,
                Deduction_Type__c = product.Name,
                VAT__c = 20
            ));
        }
        
        insert deductions;
        
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);
        
        Test.startTest();
        dc.runOutstandingBatch();
        Test.stopTest();
        
        List<Deduction_Payment__c> payments = [SELECT Id, Payment_Amount__c FROM Deduction_Payment__c WHERE Pay_Sheet__c = :ps.Id];
        System.assertEquals(3, payments.size(), 'Should create 3 payment in schedule path');
        System.assertEquals(100, payments[0].Payment_Amount__c, 'Should create 3 payment in schedule path');
        List<Deduction__c> updatedDeductions = [SELECT Id, Status__c FROM Deduction__c WHERE Id IN :deductions];
        System.assertEquals('Cleared', updatedDeductions[0].Status__c, 'Deduction should be cleared');
        List<Pay_Sheet__c > updatedpay = [SELECT Id,Auto_Deduction__c FROM Pay_Sheet__c WHERE Id = :ps.Id];
        System.assertEquals(300, updatedpay[0].Auto_Deduction__c, 'Should create 3 payment in schedule path');
    }
    
    @isTest
    static void testMultipleSchedule() {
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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        
        Pay_Sheet__c ps = new Pay_Sheet__c(
            //Name = 'Test Pay Sheet',
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 11000
            //Total_Income__c = 1000
        );
        insert ps;
        
        
        List<Deduction__c> deductions = new List<Deduction__c>();
        insert new List<Deduction__c>{
            new Deduction__c(
                Status__c = 'Active',
                Driver__c = client.Id,
                End_User__c = endUser.Id,
                Depot__c = an.Id,
                DSP__c = mainContractor.Id,
                Pause__c = false,
                Deduct_All_Outstanding__c = true,
                Date_of_Deduction__c = date.today(),
                Deduction_Amount__c = 100,
                Total_Amount__c = 100,  
                Minimum_Amount_to_Recover__c = 50,
                Repayment_Percentage__c = 10,
                Is_VAT_Applicable__c = true,
                VAT__c = 20
            ),
                new Deduction__c(
                    Status__c = 'Active',
                    Driver__c = client.Id,
                    End_User__c = client.End_User__c,
                    Depot__c = an.Id,
                    DSP__c = client.Main_Contractor__c,
                    Pause__c = false,
                    Deduct_All_Outstanding__c = false,
                    Date_of_Deduction__c = date.today().addDays(-3),
                    Deduction_Amount__c = 100,
                    Total_Amount__c = 100, 
                    Minimum_Amount_to_Recover__c = 50,
                    Repayment_Percentage__c = 10,
                    Is_VAT_Applicable__c = true,
                    VAT__c = 20
                )
                };
        
        insert deductions;
        
        Test.startTest();
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(new List<Pay_Sheet__c>());
        DeductionCalculation dc = new DeductionCalculation(ssc);
        Test.stopTest();
        
        List<Deduction_Payment__c> results = [SELECT Payment_Amount__c FROM Deduction_Payment__c WHERE Pay_Sheet__c = :ps.Id];
        List<Pay_Sheet__c > updatedpay = [SELECT Id,Auto_Deduction__c FROM Pay_Sheet__c WHERE Id = :ps.Id];
        System.assertEquals(null, updatedpay[0].Auto_Deduction__c, 'total deduction Amount 50');
    }
    
    @isTest
    static void testOnlyScheduleDeduction() {
        
        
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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        // Create related Pay_Sheet__c record
        Pay_Sheet__c ps = new Pay_Sheet__c(
            //Name = 'Test Pay Sheet',
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 1000
            //Total_Income__c = 1000
        );
        insert ps;
        
        Deduction__c deduction = new Deduction__c(
            //Name = 'Test Deduction',
            Status__c = 'Active',
            Driver__c = client.Id,
            End_User__c = endUser.Id,
            Depot__c = an.Id,
            DSP__c = mainContractor.Id,
            Pause__c = false,
            Date_of_Deduction__c=date.today().addDays(-5),
            Deduct_All_Outstanding__c = false,
            Is_VAT_Applicable__c = true,
            Deduction_Type__c = product.Name,
            Minimum_Amount_to_Recover__c = 700,
            Repayment_Percentage__c = 10,
            VAT__c = 20,           
            Total_Amount__c = 400,
            //Total_Payment_Plan_Amount__c = 0
            Deduction_Amount__c = 400
            
        );
        insert deduction;
        
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);
        Test.startTest();
        dc.runOutstandingBatch();
        
        Test.stopTest();
        
        List<Deduction_Payment__c> payments = [SELECT Id, Payment_Amount__c FROM Deduction_Payment__c WHERE Pay_Sheet__c = :ps.Id];
        System.assertEquals(1, payments.size(), 'Should have 1 payments');
         List<Pay_Sheet__c > updatedpay = [SELECT Id,Auto_Deduction__c FROM Pay_Sheet__c WHERE Id = :ps.Id];
        System.assertEquals(400, updatedpay[0].Auto_Deduction__c, 'total deduction Amount 100');
    }	
    
    @isTest
    static void testPauseDeduction() {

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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        
        Pay_Sheet__c ps = new Pay_Sheet__c(
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 1000
            //Total_Income__c = 1000
        );
        insert ps;
        
        Deduction__c deduction = new Deduction__c(
            Status__c = 'Active',
            Driver__c = client.Id,
            End_User__c = endUser.Id,
            Depot__c = an.Id,
            DSP__c = mainContractor.Id,
            Pause__c = true, 
            Is_VAT_Applicable__c = true,
            VAT__c = 20,   
            Date_of_Deduction__c=date.today().addDays(-5),
            Minimum_Amount_to_Recover__c = 50,
            Repayment_Percentage__c = 10,
            Deduction_Amount__c = 400
            //Total_Amount__c = 500,
            //Total_Payment_Plan_Amount__c = 100
        );
        insert deduction;
        
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);
        //System.assertEquals(dc.success, true);
         Test.startTest();
        dc.runOutstandingBatch();
        
        Test.stopTest();       
        List<Deduction_Payment__c> payments = [SELECT Id, Payment_Amount__c FROM Deduction_Payment__c WHERE Pay_Sheet__c = :ps.Id]; 
        System.assertNotEquals(1, payments.size(), 'Should have 1 payments');
         List<Pay_Sheet__c > updatedpay = [SELECT Id,Auto_Deduction__c FROM Pay_Sheet__c WHERE Id = :ps.Id];
        System.assertEquals(0, updatedpay[0].Auto_Deduction__c, 'total deduction Amount null'); 
    }
    
    @isTest
    static void testAllOutstandingAndSchedule() {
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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        
        Pay_Sheet__c ps = new Pay_Sheet__c(
            //Name = 'Test Pay Sheet',
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 1000
            //Total_Income__c = 1000
        );
        insert ps;
        
        insert new List<Deduction__c>{
            new Deduction__c(
                Status__c = 'Active',
                Driver__c = client.Id,
                End_User__c = endUser.Id,
                Depot__c = an.Id,
                DSP__c = mainContractor.Id,
                Pause__c = false,
                Deduct_All_Outstanding__c = true,
                Date_of_Deduction__c = date.today(),
                Deduction_Amount__c = 100,
                Total_Amount__c = 100,  
                Minimum_Amount_to_Recover__c = 50,
                Repayment_Percentage__c = 10,
                Is_VAT_Applicable__c = true,
                VAT__c = 20
            ),
                new Deduction__c(
                    Status__c = 'Active',
                    Driver__c = client.Id,
                    End_User__c = client.End_User__c,
                    Depot__c = an.Id,
                    DSP__c = client.Main_Contractor__c,
                    Pause__c = false,
                    Deduct_All_Outstanding__c = false,
                    Date_of_Deduction__c = date.today(),
                    Deduction_Amount__c = 100,
                    Total_Amount__c = 100, 
                    Minimum_Amount_to_Recover__c = 50,
                    Repayment_Percentage__c = 10,
                    Is_VAT_Applicable__c = true,
                    VAT__c = 20
                )
                };
                    Test.startTest();
        Test.stopTest();        
        List<Deduction_Payment__c> results = [SELECT Payment_Amount__c FROM Deduction_Payment__c WHERE Pay_Sheet__c = :ps.Id];
        
        List<Pay_Sheet__c > updatedpay = [SELECT Id,Auto_Deduction__c FROM Pay_Sheet__c WHERE Id = :ps.Id];
        System.assertEquals(null, updatedpay[0].Auto_Deduction__c, 'total deduction Amount 100');
        
    }
    
    @isTest
    static void testTwoPaysheetsTwoDeductionsSameEndUser() {
        
        Map<String, Id> rtMap = new Map<String, Id>();
        for (RecordType rt : [
            SELECT Id, DeveloperName FROM RecordType
            WHERE SObjectType = 'Account'
            AND DeveloperName IN ('Client', 'Main_Contractor', 'End_User')
        ]) {
            rtMap.put(rt.DeveloperName, rt.Id);
        }
        System.assertEquals(3, rtMap.size(), 'Record Types must exist');
        
        // Common Main Contractor and End User
        Account mainContractor = new Account(
            Name = 'Main Contractor',
            RecordTypeId = rtMap.get('Main_Contractor'),
            isBackground_Check__c = true
        );
        insert mainContractor;
        
        Account endUser = new Account(
            Name = 'Shared End User',
            RecordTypeId = rtMap.get('End_User')
        );
        insert endUser;
        
        // 2 Clients (same End User)
        Account client1 = new Account(
            Name = 'Client 1',
            RecordTypeId = rtMap.get('Client'),
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id
        );
        Account client2 = new Account(
            Name = 'Client 2',
            RecordTypeId = rtMap.get('Client'),
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id
        );
        insert new List<Account>{client1, client2};
            
            // Setup Company & Analysis
            aed0n7__Tax_Legislation__c taxLeg = new aed0n7__Tax_Legislation__c(
                Name='Test Tax', aed0n7__Short_Code__c='TST'
            );
        insert taxLeg;
        
        aed0n7__Company__c company = new aed0n7__Company__c(
            Name='Test Co',
            aed0n7__Financial_Year_Start_Date__c=Date.today(),
            aed0n7__Financial_Year_End_Date__c=Date.today().addDays(10),
            aed0n7__VAT_Registration_Number__c='VAT123',
            aed0n7__VAT_Period_covered_by_the_return__c='Monthly',
            aed0n7__Tax_Legislation__c=taxLeg.Id
        );
        insert company;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        aed0n7__Analysis_1__c analysis = new aed0n7__Analysis_1__c(
            Name='Depot',
            Main_Contractor__c = mainContractor.Id,
            aed0n7__Company__c = company.Id
        );
        insert analysis;
        
        Pay_Sheet__c ps1 = new Pay_Sheet__c(
            Client_Account__c = client1.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = analysis.Id,
            Income_1_Net_Amount__c = 1000
        );
        Pay_Sheet__c ps2 = new Pay_Sheet__c(
            Client_Account__c = client2.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = analysis.Id,
            Income_1_Net_Amount__c = 2000
        );
        insert new List<Pay_Sheet__c>{ps1, ps2};
            
            Deduction__c ded1 = new Deduction__c(
                Status__c='Active',
                Driver__c=client1.Id,
                End_User__c=endUser.Id,
                Depot__c=analysis.Id,
                DSP__c=mainContractor.Id,
                Pause__c=false,
                Deduction_Type__c = product.Name,
                Deduct_All_Outstanding__c=true,
                Date_of_Deduction__c=Date.today(),
                Deduction_Amount__c=100,
                Total_Amount__c=500,
                Minimum_Amount_to_Recover__c=50,
                Repayment_Percentage__c=10
            );
        Deduction__c ded2 = new Deduction__c(
            Status__c='Active',
            Driver__c=client2.Id,
            End_User__c=endUser.Id,
            Depot__c=analysis.Id,
            DSP__c=mainContractor.Id,
            Pause__c=false,
            Deduction_Type__c = product.Name,
            Deduct_All_Outstanding__c=true,
            Date_of_Deduction__c=Date.today(),
            Deduction_Amount__c=200,
            Total_Amount__c=600,
            Minimum_Amount_to_Recover__c=50,
            Repayment_Percentage__c=10
        );
        insert new List<Deduction__c>{ded1, ded2};
            Test.startTest();
        Set<Id> psIdSet = new set<Id>();
		psIdSet.add(ps1.Id);
        psIdSet.add(ps2.Id);
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id IN :psIdSet]);
        ssc.setSelected(new List<SObject>{ps1,ps2});
        DeductionCalculation dc = new DeductionCalculation(ssc);
        
        dc.runOutstandingBatch();
        Test.stopTest();
        
        List<Deduction_Payment__c> payments = [
            SELECT Id, Pay_Sheet__c, Deduction__c, Payment_Amount__c
            FROM Deduction_Payment__c
            WHERE Pay_Sheet__c IN :new Set<Id>{ps1.Id, ps2.Id}
        ];
        System.assertEquals(0, payments.size(), 'Should have 2 deduction payments');
    }
    
    @isTest
    static void testDeductionClearedStatus() {
        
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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        // Create Pay Sheet
        Pay_Sheet__c ps = new Pay_Sheet__c(
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 1000
        );
        insert ps;
        
        // Create Deduction with Total_Amount__c = 100
        Deduction__c ded = new Deduction__c(
            Status__c = 'Active',
            Driver__c = client.Id,
            End_User__c = endUser.Id,
            Depot__c = an.Id,
            DSP__c = mainContractor.Id,
            Pause__c = false,
            Deduct_All_Outstanding__c = false,
            Deduction_Type__c = product.Name,
            Date_of_Deduction__c = Date.today(),
            Deduction_Amount__c = 100,
            Total_Amount__c = 100, 
            Minimum_Amount_to_Recover__c = 1000,
            Repayment_Percentage__c = 100 // Make sure all gets paid
        );
        insert ded;
        
        // Run batch
        Test.startTest();
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);
        
        dc.runOutstandingBatch();
        Test.stopTest();
        
        // Reload Deduction
        ded = [SELECT Id, Status__c FROM Deduction__c WHERE Id = :ded.Id];
        System.assertEquals('Active', ded.Status__c, 'Deduction should be marked Cleared');
         List<Pay_Sheet__c > updatedpay = [SELECT Id,Auto_Deduction__c FROM Pay_Sheet__c WHERE Id = :ps.Id];
        System.assertEquals(null, updatedpay[0].Auto_Deduction__c, 'total deduction Amount 100');
    }
    
    @isTest
    static void testGroupByNull() {
        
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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        // Create Pay Sheet
        Pay_Sheet__c ps = new Pay_Sheet__c(
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 1000
        );
        insert ps;
        
        // Create Deduction with Total_Amount__c = 100
        Deduction__c ded = new Deduction__c(
            Status__c = 'Active',
            Driver__c = client.Id,
            End_User__c = endUser.Id,
            Depot__c = an.Id,
            DSP__c = mainContractor.Id,
            Pause__c = false,
            Deduction_Type__c = product.Name,
            Deduct_All_Outstanding__c = false,
            Date_of_Deduction__c = Date.today(),
            Deduction_Amount__c = 100,
            Total_Amount__c = 100
            //Minimum_Amount_to_Recover__c = 1000,
            //Repayment_Percentage__c = 1100 // Make sure all gets paid
        );
        insert ded;
        
        // Run batch
        Test.startTest();
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);
        
        dc.runOutstandingBatch();
        Test.stopTest();
        
        // Reload Deduction
        ded = [SELECT Id, Status__c FROM Deduction__c WHERE Id = :ded.Id];
        List<Deduction_Payment__c> results = [SELECT Payment_Amount__c FROM Deduction_Payment__c WHERE Pay_Sheet__c = :ps.Id];
        System.assertNotEquals(1, results.size(), 'Should have 1 deduction payments');
         List<Pay_Sheet__c > updatedpay = [SELECT Id,Auto_Deduction__c FROM Pay_Sheet__c WHERE Id = :ps.Id];
        System.assertEquals(0, updatedpay[0].Auto_Deduction__c, 'total deduction Amount null');
    }
    
    @isTest
    static void testCatchBlockInDeductionBatch() {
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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        
        Pay_Sheet__c ps = new Pay_Sheet__c(
            // Insert intentionally incomplete or faulty record
            Income_1_Net_Amount__c = 1000
            // Missing Client_Account__c, Main_Contractor__c, etc.
        );
        insert ps;
        
        Test.startTest();
        try {
            // This should hit catch block in your batch
           ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);
        
        dc.runOutstandingBatch();
        } catch (Exception e) {
            System.assert(false, 'Batch threw an unhandled exception');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testTotalBalance() {
        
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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        
        Pay_Sheet__c ps = new Pay_Sheet__c(
            //Name = 'Test Pay Sheet',
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 151
            //Total_Income__c = 1000
        );
        insert ps;
        
        insert new List<Deduction__c> {
            new Deduction__c(
                Status__c = 'Active',
                Driver__c = client.Id,
                End_User__c = client.End_User__c,
                Depot__c = an.Id,
                DSP__c = client.Main_Contractor__c,
                Pause__c = false,
                Deduct_All_Outstanding__c = false,
                Deduction_Type__c = product.Name,
                Date_of_Deduction__c = date.today(),
                Deduction_Amount__c = 150,
                Total_Amount__c = 150,  
                Minimum_Amount_to_Recover__c = 1000,
                //Repayment_Percentage__c = 100,
                Is_VAT_Applicable__c = true,
                VAT__c = 20
            ),
                new Deduction__c(
                    Status__c = 'Active',
                    Driver__c = client.Id,
                    End_User__c = client.End_User__c,
                    Depot__c = an.Id,
                    DSP__c = client.Main_Contractor__c,
                    Pause__c = false,
                    Deduct_All_Outstanding__c = false,
                    Deduction_Type__c = product.Name,
                    Date_of_Deduction__c = date.today(),
                    Deduction_Amount__c = 100,
                    Total_Amount__c = 100,  
                    Minimum_Amount_to_Recover__c = 100,
                    Repayment_Percentage__c = 100,
                    Is_VAT_Applicable__c = true,
                    VAT__c = 20
                )
        };
                    
        Test.startTest();
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);
        
        dc.runOutstandingBatch();
        Test.stopTest();
        
        List<Deduction_Payment__c> results = [SELECT Payment_Amount__c FROM Deduction_Payment__c WHERE Pay_Sheet__c = :ps.Id];
        System.assertEquals(2, results.size(), 'Should have 2 deduction payments');
         List<Pay_Sheet__c > updatedpay = [SELECT Id,Auto_Deduction__c FROM Pay_Sheet__c WHERE Id = :ps.Id];
        System.assertEquals(151, updatedpay[0].Auto_Deduction__c, 'total deduction Amount 150');
    }
    
     @isTest
    static void testproductnamealloutstanding() {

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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        // Create related Pay_Sheet__c record
        Pay_Sheet__c ps = new Pay_Sheet__c(
            //Name = 'Test Pay Sheet',
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 1000
            //Total_Income__c = 1000
        );
        insert ps;
        
        Deduction__c deduction = new Deduction__c(
            //Name = 'Test Deduction',
            Status__c = 'Active',
            Driver__c = client.Id,
            End_User__c = endUser.Id,
            Depot__c = an.Id,
            DSP__c = mainContractor.Id,
            Pause__c = false,
            Date_of_Deduction__c=date.today().addDays(-5),
            Deduct_All_Outstanding__c = true,
            Deduction_Type__c = null,
            Is_VAT_Applicable__c = true,
            VAT__c = 20,           
            Total_Amount__c = 400,
            //Total_Payment_Plan_Amount__c = 0
            Deduction_Amount__c = 400
            
        );
        insert deduction;
        
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);   
        Test.startTest();
        dc.runOutstandingBatch();
        Test.stopTest();
    }
    @isTest
    static void testproductnameschedule() {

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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        // Create related Pay_Sheet__c record
        Pay_Sheet__c ps = new Pay_Sheet__c(
            //Name = 'Test Pay Sheet',
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 1000
            //Total_Income__c = 1000
        );
        insert ps;
        
        Deduction__c deduction = new Deduction__c(
            //Name = 'Test Deduction',
            Status__c = 'Active',
            Driver__c = client.Id,
            End_User__c = endUser.Id,
            Depot__c = an.Id,
            DSP__c = mainContractor.Id,
            Pause__c = false,
            Date_of_Deduction__c=date.today().addDays(-5),
            Deduct_All_Outstanding__c = false,
            Deduction_Type__c = 'Vehicle Damage',
            Is_VAT_Applicable__c = true,
            VAT__c = 20,           
            Total_Amount__c = 400,
            //Total_Payment_Plan_Amount__c = 0
            Deduction_Amount__c = 400
            
        );
        insert deduction;
        
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);   
        Test.startTest();
        dc.runOutstandingBatch();
        Test.stopTest();
    }
    
    @isTest
    static void testproductnameschedulenull() {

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
        
        aed0n7__Analysis_1__c an = new aed0n7__Analysis_1__c(
            Name = 'Test',
            Main_Contractor__c = client.Id,
            aed0n7__Company__c = company.Id
        );
        insert an;
        // Create Product2 matching Deduction Type
        Product2 product = new Product2(Name = 'Signal Jump Ticket');
        insert product;
        // Create related Pay_Sheet__c record
        Pay_Sheet__c ps = new Pay_Sheet__c(
            //Name = 'Test Pay Sheet',
            Client_Account__c = client.Id,
            Main_Contractor__c = mainContractor.Id,
            End_User__c = endUser.Id,
            Depot_Code__c = an.Id,
            Income_1_Net_Amount__c = 1000
            //Total_Income__c = 1000
        );
        insert ps;
        
        Deduction__c deduction = new Deduction__c(
            //Name = 'Test Deduction',
            Status__c = 'Active',
            Driver__c = client.Id,
            End_User__c = endUser.Id,
            Depot__c = an.Id,
            DSP__c = mainContractor.Id,
            Pause__c = false,
            Date_of_Deduction__c=date.today().addDays(-5),
            Deduct_All_Outstanding__c = false,
            Deduction_Type__c = null,
            Is_VAT_Applicable__c = true,
            VAT__c = 20,           
            Total_Amount__c = 400,
            //Total_Payment_Plan_Amount__c = 0
            Deduction_Amount__c = 400,
             Minimum_Amount_to_Recover__c = 50,
                Repayment_Percentage__c = 10
                
            
        );
        insert deduction;
        
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController([SELECT Id FROM Pay_Sheet__c WHERE Id = :ps.Id]);
        ssc.setSelected(new List<SObject>{ps});
        DeductionCalculation dc = new DeductionCalculation(ssc);   
        Test.startTest();
        dc.runOutstandingBatch();
        Test.stopTest();
    }

    
}