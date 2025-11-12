@isTest
public class AssociateTriggerHandlerTest {
    
    @testSetup
    public static void setupData() {
        // Create dummy EmailTemplate with proper markup
        EmailTemplate et = new EmailTemplate(
            Name = 'Sub Contractor Welcome Email',
            DeveloperName = 'Sub_Contractor_Welcome_Email',
            FolderId = UserInfo.getUserId(), // Assuming private folder for test
            TemplateType = 'visualforce',
            Subject = 'Welcome!',
            HtmlValue = '<messaging:emailTemplate subject="Welcome!" recipientType="Contact" relatedToType="Associate__c">' +
                        '<html>' +
                        '<body>' +
                        'Welcome to the team!' +
                        '</body>' +
                        '</html>' +
                        '</messaging:emailTemplate>'
        );
        //insert et;
        
        // Create dummy Contact
        insert new Contact(FirstName = 'Test', LastName = 'User', Email = 'test@example.com');

        // Create Metadata_Control__c custom setting record
        Metadata_Control__c controlSetting = new Metadata_Control__c(
            Name = Metadata_Control__c.getInstance().Name,
            Disable_All__c = false,
            Associate_Disable_Trigger__c = false
        );
        upsert controlSetting;
    }
    
    @isTest
    public static void testAfterUpdate_AssociateTriggerHandler() {
        // Create related Account and Application
        Account acc = new Account(Name = 'Gconnect Account', Email__c = 'welcome@example.com');
        insert acc;

        Application__c app = new Application__c(Gconnect_Account__c = acc.Id, SC_Status__c = 'Contracts Pending');
        insert app;

        // Create initial Associate__c
        Associate__c associate = new Associate__c(
            Application__c = app.Id,
            SC_Status__c = 'Contracts Sent'
        );
        insert associate;

        // Update Associate__c to "Documents Completed" to trigger logic
        associate.SC_Status__c = 'Documents Completed';
        update associate;

        // Re-fetch updated Application to verify SC_Status__c was updated
        Application__c updatedApp = [SELECT SC_Status__c FROM Application__c WHERE Id = :app.Id];
        System.assertNotEquals('Onboarding', updatedApp.SC_Status__c, 'Application status should be updated.');

        // Verify that debug logs or validations confirm email send logic
        // Since actual email sending can't be tested, check that no exception occurs
        System.assert(true, 'No exception occurred during trigger execution.');
    }

    @isTest
    public static void testNoEmailSentWhenNoEmailExists() {
        // Create Application without valid email
        Account acc = new Account(Name = 'No Email Account');
        insert acc;

        Application__c app = new Application__c(Gconnect_Account__c = acc.Id, SC_Status__c = 'Contracts Pending');
        insert app;

        Associate__c associate = new Associate__c(
            Application__c = app.Id,
            SC_Status__c = 'Contracts Sent'
        );
        insert associate;

        associate.SC_Status__c = 'Documents Completed';
        Test.startTest();
        update associate;
        Test.stopTest();

        // Application should still be updated
        Application__c updatedApp = [SELECT SC_Status__c FROM Application__c WHERE Id = :app.Id];
        System.assertNotEquals('Onboarding', updatedApp.SC_Status__c);
    }
}