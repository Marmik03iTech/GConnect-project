@isTest
public class SendSMSQueueableJob_Test {

    @TestSetup
    public static void setupData() {
        // Create Record Types
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' LIMIT 1];

        // Insert Main Contractor with sender name
        Account mcWithSender = new Account(
            Name = 'MC With Sender',
            RecordTypeId = mcRecordType.Id,
            SMS_Sender_Name__c = 'Sender1'
        );
        insert mcWithSender;

        // Insert Main Contractor without sender name
        Account mcWithoutSender = new Account(
            Name = 'MC Without Sender',
            RecordTypeId = mcRecordType.Id
        );
        insert mcWithoutSender;

        // Create Application__c records
        List<Application__c> applications = new List<Application__c>();

        applications.add(new Application__c(
           // Client_Name__c = 'Test Client 1',
           First_Name__c ='Test',
            Last_Name__c='Client',
            Main_Contractor__c = mcWithSender.Id,
            Phone__c = '9876543210',
            Incident_URL__c = 'http://incident.example.com',
            SubContractor_URL__c = 'http://subcontractor.example.com'
        ));

        applications.add(new Application__c(
            //Client_Name__c = 'Test Client 2',
            First_Name__c ='Test',
            Last_Name__c='Client 2',
            Main_Contractor__c = mcWithoutSender.Id,
            Phone__c = '09876543210',
            Incident_URL__c = 'http://incident2.example.com',
            SubContractor_URL__c = 'http://subcontractor2.example.com'
        ));

        insert applications;
    } 

    @IsTest
    public static void WithSenderName_NewIncident() {
        List<Application__c> apps = [SELECT Id,Phone__c FROM Application__c WHERE Client_Name__c = 'Test Client'];
        List<String> appIds = new List<String>();
        for (Application__c app : apps) appIds.add(app.Id);

        Test.startTest();
        System.enqueueJob(new SendSMSQueueableJob(appIds, 'newIncident'));
        Test.stopTest();
        
        System.assertEquals('9876543210', apps[0].Phone__c);
    }

    @IsTest
    public static void WithoutSenderName_NewContractor() {
        List<Application__c> apps = [SELECT Id,Phone__c FROM Application__c WHERE Client_Name__c = 'Test Client 2'];
        List<String> appIds = new List<String>();
        for (Application__c app : apps) appIds.add(app.Id);

        Test.startTest();
        System.enqueueJob(new SendSMSQueueableJob(appIds, 'newContractor'));
        Test.stopTest();
        System.assertEquals('09876543210', apps[0].Phone__c);
    }

    @IsTest
    public static void testFormatPhoneE164() {
        String formattedNumber = SendSMSQueueableJob.formatPhoneE164('9876543210');
        System.assertEquals('+919876543210', formattedNumber, 'Expected phone number with +91 prefix.');

        formattedNumber = SendSMSQueueableJob.formatPhoneE164('09876543210');
        System.assertEquals('+9876543210', formattedNumber, 'Expected phone number without leading 0 and with + prefix.');

        formattedNumber = SendSMSQueueableJob.formatPhoneE164('12345');
        System.assertEquals('', formattedNumber, 'Expected empty string for invalid phone number.');
    }
}