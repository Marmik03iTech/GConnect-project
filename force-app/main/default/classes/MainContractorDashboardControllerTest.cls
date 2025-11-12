@isTest
public class MainContractorDashboardControllerTest {

    @testSetup
    public static void setupData() {
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        
        Account mainContractor = new Account();
        mainContractor.Name = 'Main Contractor';
        mainContractor.RecordTypeId = mcRecordType.Id;
        insert mainContractor;

        // Create contact linked to that account
        Contact contact = new Contact(FirstName = 'Main', LastName = 'User', AccountId = mainContractor.Id, Email = 'main@contractor.com');
        insert contact;

        // Create Subcontractor Applications with Engaged Status
        List<Application__c> apps = new List<Application__c>{
            new Application__c(
                Main_Contractor__c = mainContractor.Id,
                SC_Status__c = 'Engaged',
                isDriving_License_Verify__c = true,
                Driving_Licence_Expiry_Date__c = Date.today().addDays(180),
                is_Right_to_Work_Verify__c = true,
                RTW_Expiry_Date__c = Date.today().addDays(100),
                Background_Check_Status__c = 'Passed',
                Toxicology_Status__c = 'Passed'
            ),
            new Application__c(
                Main_Contractor__c = mainContractor.Id,
                SC_Status__c = 'Engaged',
                isDriving_License_Verify__c = true,
                Driving_Licence_Expiry_Date__c = Date.today().addDays(45),
                is_Right_to_Work_Verify__c = true,
                RTW_Expiry_Date__c = Date.today().addDays(30),
                Background_Check_Status__c = 'Passed',
                Toxicology_Status__c = 'Fail' // toxicology failed
            ),
            new Application__c(
                Main_Contractor__c = mainContractor.Id,
                SC_Status__c = 'Engaged',
                isDriving_License_Verify__c = false,
                is_Right_to_Work_Verify__c = false,
                Background_Check_Status__c = 'Fail',
                Toxicology_Status__c = 'Fail'
            )
        };
        insert apps;
    }

    @isTest
    public static void testGetContractorScoreGroups() {
        Contact contact = [SELECT Id FROM Contact LIMIT 1];

        Test.startTest();
        Map<String, Object> result = MainContractorDashboardController.getContractorScoreGroups(contact.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
    }

    @isTest
    public static void testGetMCandSCDetails() {
        Contact contact = [SELECT Id FROM Contact LIMIT 1];

        Test.startTest();
        List<Map<String, Object>> result = MainContractorDashboardController.getMCandSCDetails(contact.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
    }


}