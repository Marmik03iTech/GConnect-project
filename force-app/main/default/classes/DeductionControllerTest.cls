@isTest
public class DeductionControllerTest {

    static Id appId;
    static Id endUserId;
    static Id depotId;
    static Id mcAccountId;
    static Id testAccountId;
    static Id incidentId;
    static Id associateId;
    Static id deductionId;

    @isTest
    static void test_Method1() {
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];

        Account mcAccount = new Account(Name = 'Main Contractor Test', RecordTypeId = mcRecordType.Id, isBackground_Check__c = true, isToxicology_Validate__c = false);
        insert mcAccount;
        mcAccountId = mcAccount.Id;

        Account euAccount = new Account(Name = 'End User Test', RecordTypeId = euRecordType.Id, Depot_logo__c = 'logo_end_user');
        insert euAccount;
        endUserId = euAccount.Id;

        Account testAccount = new Account(Name = 'Test Account', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccount.Id, End_User__c = euAccount.Id, SC_Status__c = 'Engaged');
        insert testAccount;
        testAccountId = testAccount.Id;

        aed0n7__Tax_Legislation__c taxleg = new aed0n7__Tax_Legislation__c(Name = 'test tax', aed0n7__Short_Code__c = 'test');
        insert taxleg;

        aed0n7__Company__c company = new aed0n7__Company__c(
            Name = 'test company',
            aed0n7__Financial_Year_Start_Date__c = Date.today(),
            aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10),
            aed0n7__VAT_Registration_Number__c = 'test111',
            aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly',
            aed0n7__Tax_Legislation__c = taxleg.Id
        );
        insert company;

        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name = 'Depot 1', Main_Contractor__c = mcAccount.Id, aed0n7__Company__c = company.Id);
        insert depot;
        depotId = depot.Id;

        Account acc = new Account(Name = 'Test Driver', SC_Status__c = 'Engaged');
        insert acc;

        Contact contact = new Contact(FirstName = 'John', LastName = 'Doe', AccountId = mcAccount.Id, Email = 'john.doe@test.com');
        insert contact;

        Application__c app = new Application__c(
            Gconnect_Account__c = testAccount.Id,
            First_Name__c = 'Test',
            Main_Contractor__c = mcAccount.Id,
            Last_Name__c = 'Account',
            Email__c = 'john.doe@test.com',
            EncryptedKey__c = 'key123'
        );
        insert app;
        appId = app.Id;

        Associate__c associate = new Associate__c(
            Application__c = app.Id,
            SC_Status__c = 'Contracts Sent',
            End_User__c = euAccount.Id,
            Depot__c = depot.Id,
            Account__c = testAccount.Id
        );
        insert associate;
        associateId = associate.Id;

        Incident__c incident = new Incident__c(
            Driver__c = testAccount.Id,
            End_User__c = euAccount.Id,
            Main_Contractor__c = mcAccount.Id,
            Status__c = 'Requested',
            Type__c = 'Van Damage',
            Date_of_Incident__c = System.now(),
            Depot__c = depot.Id,
            Associate__c = associate.Id,
            Void__c = false
        );
        insert incident;
        incidentId = incident.Id;
        
        Deduction__c deduction = new Deduction__c(
            Driver__c = testAccount.Id,
            DSP__c = mcAccount.Id,
            End_User__c = euAccount.Id,
            Depot__c = depot.Id,
            Incident__c = incident.Id,
            Deduction_Type__c = 'Van Damage',
            Deduction_Amount__c = 100,
            Is_VAT_Applicable__c = true,
            VAT__c = 20,
            Repayment_Percentage__c = 50,
            Minimum_Amount_to_Recover__c = 25,
            Deduct_All_Outstanding__c = true,
            Notes__c = 'Test deduction',
            Pause__c = false,
            Status__c = 'Active',
            Date_of_Deduction__c = DateTime.now(),
            Total_Amount__c = 120
        );
        insert deduction;
        deductionId = deduction.Id;
        
        Map<String, Object> deductionMap = new Map<String, Object>{
            'deductAllOutstanding' => true,
            'deductionAmount'      => 40.0,
            'dedType'              => 'Van Damage',
            'endUser'              => euAccount.Id,
            'depot'                => depot.Id,
            'isVatApplicable'      => true,
            'vatAmount'            => 10.0,
            'totalDeduction'       => 50.0,
            'minAmtToRecover'      => 5.0,
            'repayPercentage'      => 20.0,
            'notes'                => 'Test note',
            'isPaused'             => false,
            'incidentId'           => null,
            'dateOfDeduction'      => '2025-06-30T11:24:00.000Z'
        };
        String jsonStr = JSON.serialize(deductionMap);
        Map<String, Object> deductionMap1 = new Map<String, Object>{
            'deductAllOutstanding' => true,
            'deductionAmount'      => '40',
            'dedType'              => 'Van Damage',
            'endUser'              => euAccount.Id,
            'depot'                => depot.Id,
            'isVatApplicable'      => true,
            'vatAmount'            => 10.0,
            'totalDeduction'       => 50.0,
            'minAmtToRecover'      => 5.0,
            'repayPercentage'      => 20.0,
            'notes'                => 'Test note',
            'isPaused'             => false,
            'incidentId'           => null,
            'dateOfDeduction'      => '2025-11:24:00.0'
        };
        String jsonStr1 = JSON.serialize(deductionMap1);
        
        Map<String, Object> updateMap = new Map<String, Object>{
            'deductAllOutstanding' => false,
            'deductionAmount'      => 60.0,
            'isVatApplicable'      => false,
            'minAmtToRecover'      => 10.0,
            'repayPercentage'      => 30.0,
            'vatAmount'            => 12.0,
            'totalDeduction'       => 72.0,
            'notes'                => 'Updated deduction notes',
            'isPaused'             => true
        };
        String updateJson = JSON.serialize(updateMap);
        Map<String, Object> updateMap1 = new Map<String, Object>{
            'deductAllOutstanding' => false,
            'deductionAmount'      => 60.0,
            'isVatApplicable'      => false,
            'minAmtToRecover'      => 10.0,
            'repayPercentage'      => 30.0,
            'vatAmount'            => 12.0,
            'totalDeduction'       => 72.0,
            'notes'                => 'Updated deduction notes',
            'isPaused'             => false
        };
        String updateJson1 = JSON.serialize(updateMap1);
        Map<String, Object> updateMap2 = new Map<String, Object>{
            'deductAllOutstanding' => false,
            'deductionAmount'      => 60.0,
            'isVatApplicable'      => false,
            'minAmtToRecover'      => 10.0,
            'repayPercentage'      => 30.0,
            'vatAmount'            => 12.0,
            'totalDeduction'       => 72.0,
            'notes'                => 'Updated deduction notes',
            'isPaused'             => false,
            'dateOfDeduction'      => '202511:24:00.00'
        };
        String updateJson2 = JSON.serialize(updateMap2);
        
        
        Deduction_Payment__c dp1 = new  Deduction_Payment__c(
            Deduction__c = deductionId,
            Method__c = 'Auto',
            Payment_Amount__c = 200
        );
        insert dp1;
        Deduction_Payment__c dp2 = new  Deduction_Payment__c(
            Deduction__c = deductionId,
            Method__c = 'Auto',
            Payment_Amount__c = 300
        );
        insert dp2;
        Deduction_Payment__c dp3 = new  Deduction_Payment__c(
            Deduction__c = deductionId,
            Method__c = 'Auto',
            Payment_Amount__c = 150
        );
        insert dp3;
        
        
        Test.startTest();
            List<Deduction_Type_VAT_Setting__mdt> vatList = DeductionController.getStatusWiseVatPercentage();
            List<Associate__c> associateList = DeductionController.getAssociateDataByApplicationId(appId);
            System.assertNotEquals(null, vatList); 
        
            List<Map<String,Object>> dpList = DeductionController.getDeductionPaymentData(deductionId);
            System.assertNotEquals(null, dpList); 
        
            Integer dpIntResult = DeductionController.checkAvaliableIncident(testAccount.Id, mcAccount.Id, incident.Id);
            System.assertEquals(1, dpIntResult); 
        
            Integer dpIntResult2 = DeductionController.checkActiveDeduction(testAccount.Id, mcAccount.Id);
            System.assertEquals(1, dpIntResult2); 
        
            List<Incident__c> incidentList = DeductionController.getIncidentList(appId, mcAccountId, endUserId, depotId);
            System.assertEquals(1, incidentList.size());
     
            List<Deduction__c> result = DeductionController.getDeductionLogList(testAccountId, mcAccountId);
            System.assertEquals(1, result.size());
            System.assertEquals('Van Damage', result[0].Deduction_Type__c);
        
             Map<String, Object> resultCreate = DeductionController.createDeduction(
                jsonStr,
                mcAccountId,
                appId
            );
            Map<String, Object> resultCreateErr2 = DeductionController.createDeduction(
                jsonStr,
                null,
                appId
            );
            Map<String, Object> resultCreateErr3 = DeductionController.createDeduction(
                jsonStr,
                mcAccountId,
                null
            );
            Map<String, Object> resultCreateErr4 = DeductionController.createDeduction(
                null,
                mcAccountId,
                appId
            );
            Map<String, Object> resultCreateErr5 = DeductionController.createDeduction(
                jsonStr1,
                mcAccountId,
                appId
            );
            String deductionId = (String) resultCreate.get('deductionId');
            String deductionName = (String) resultCreate.get('deductionName');
            System.assertNotEquals(null, deductionId, 'deductionId must not be null');
            System.assertNotEquals(null, deductionName, 'deductionName must not be null');
        
            Map<String, Object> updateResult = DeductionController.updateDeduction(deductionId, updateJson);
            Map<String, Object> updateResultErr1 = DeductionController.updateDeduction(null, updateJson);
            Map<String, Object> updateResultErr2 = DeductionController.updateDeduction(deductionId, null);
            Map<String, Object> updateResultErr3 = DeductionController.updateDeduction(deductionId, updateJson1);
            Map<String, Object> updateResultErr4 = DeductionController.updateDeduction(deductionId, updateJson2);
            System.assertEquals('Success', (String)updateResult.get('SUCCESS'));
            
            DeductionController.DeductionResponse amtResult = DeductionController.fetchDeductionRemainAmt(appId, mcAccountId);
            System.assertNotEquals(null, amtResult , 'Response should not be null');
        
            List<Associate__c> assocResult = DeductionController.getAssociateDataByApplicationId(appId);
            System.assertEquals(1, assocResult .size(), 'Should return one Associate record');
        
        Test.stopTest();
        
    }

    
}