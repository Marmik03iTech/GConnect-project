@isTest
private class TimePeriodMappingControllerTest {

    @testSetup
    static void setupData() {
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
        

        List<aed0n7__Analysis_2__c> weekDays = new List<aed0n7__Analysis_2__c>();
        weekDays.add(new aed0n7__Analysis_2__c(Name = 'Monday', aed0n7__Company__c = comp.Id));
        weekDays.add(new aed0n7__Analysis_2__c(Name = 'Tuesday', aed0n7__Company__c = comp.Id));
        insert weekDays;
        

        List<Pay_Sheet__c> paySheets = new List<Pay_Sheet__c>();
        

        for (Integer i = 1; i <= 2; i++) {
            paySheets.add(new Pay_Sheet__c(
                From_Date__c = Date.today(),
                To_Date__c = Date.today().addDays(6),
                Time_Period__c = null
            ));
        }
        

        paySheets.add(new Pay_Sheet__c(
            From_Date__c = Date.today().addDays(7),
            To_Date__c = Date.today().addDays(13),
            Time_Period__c = null
        ));
        

        paySheets.add(new Pay_Sheet__c(
            From_Date__c = Date.today(),
            To_Date__c = Date.today().addDays(6),
            Time_Period__c = weekDays[0].Id
        ));
        

        paySheets.add(new Pay_Sheet__c(
            From_Date__c = null,
            To_Date__c = Date.today().addDays(6),
            Time_Period__c = null
        ));
        
        insert paySheets;
    }

    @isTest
    static void testControllerComplete() {
        List<Pay_Sheet__c> paySheets = [SELECT Id FROM Pay_Sheet__c WHERE Time_Period__c = null AND From_Date__c != null];
        List<aed0n7__Analysis_2__c> weekDays = [SELECT Id FROM aed0n7__Analysis_2__c LIMIT 2];
        
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(paySheets);
        ssc.setSelected(paySheets);


        TimePeriodMappingController ctrl = new TimePeriodMappingController(ssc);
        

        for (TimePeriodMappingController.GroupWrapper gw : ctrl.groupList) {
            String formattedFrom = gw.getFromDateFormatted();
            String formattedTo = gw.getToDateFormatted();
            System.assertNotEquals(null, formattedFrom);
            System.assertNotEquals(null, formattedTo);
        }
        

        List<SelectOption> options = ctrl.getWeekDayOptions();
        System.assert(options.size() > 0, 'Should have week day options');
        

        if (!ctrl.groupList.isEmpty() && !weekDays.isEmpty()) {
            ctrl.groupList[0].selectedWeekDay = weekDays[0].Id;
        }
        
        Test.startTest();
        String result = ctrl.updatePaySheets();
        Test.stopTest();
        
        System.assertEquals(null, result, 'Should return null');
        System.assertEquals(true, TimePeriodMappingController.isSuccessReturn, 'Should be successful');
        

        for (TimePeriodMappingController.GroupWrapper gw : ctrl.groupList) {
            gw.selectedWeekDay = null;
        }
        ctrl.updatePaySheets();
        

        Boolean errorFlag = TimePeriodMappingController.isErrorReturn;
        String errorMsg = TimePeriodMappingController.errorMessageReturn;
        Boolean successFlag = TimePeriodMappingController.isSuccessReturn;
        String successMsg = TimePeriodMappingController.successMessageReturn;
        
        System.assertNotEquals(null, errorFlag);
        System.assertNotEquals(null, successFlag);
    }
    
  
}