@isTest
public class ScFlowFinishProcessTest {
    
    @testSetup
    static void setupData() {
        // Create Application
        Application__c app = new Application__c(
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Phone__c = '1234567890',
            Email__c = 'test@example.com',
            Driving_Licence_Number__c = 'D12345678',
            National_Insurance_Number__c = 'AB123456C',
            SC_Status__c = 'Onboarding',
            Address_Line_1__c = '123 Street',
            Town__c = 'Townsville',
            Country__c = 'Countryland',
            Postcode__c = 'AB12 3CD'
        );
        insert app;

        // Create Associate
        Associate__c associate = new Associate__c(
            Application__c = app.Id,
            SC_Status__c = 'Contracts Pending'
        );
        insert associate;

        // Create ContentVersion & link to application
        ContentVersion cv = new ContentVersion(
            Title = 'TestDoc',
            PathOnClient = 'TestDoc.jpg',
            VersionData = Blob.valueOf('Test content'),
            Document_Type__c = 'Profile Picture'
        );
        insert cv;

        Id contentDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

        ContentDocumentLink cdl = new ContentDocumentLink(
            LinkedEntityId = app.Id,
            ContentDocumentId = contentDocId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;
    }

    @isTest
    static void testCreateAccount() {
        Application__c app = [SELECT Id FROM Application__c LIMIT 1];

        Test.startTest();
        ScFlowFinishProcess.createAccount(app.Id, null);
        Test.stopTest();

        Account acc = [SELECT Id, Name, Phone FROM Account WHERE Phone = '1234567890' LIMIT 1];
        System.assertNotEquals(null, acc, 'Account should be created');

        Associate__c assoc = [SELECT Account__c, SC_Status__c FROM Associate__c WHERE Application__c = :app.Id LIMIT 1];
        System.assertEquals(acc.Id, assoc.Account__c);
        System.assertEquals('Contracts Pending', assoc.SC_Status__c);

        List<ContentDocumentLink> links = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :acc.Id];
        System.assert(!links.isEmpty(), 'ContentDocument should be linked to new account');
    }

    @isTest
    static void testUpdateAssociation() {
        Application__c app = [SELECT Id FROM Application__c LIMIT 1];
         RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        
        Account newAcc = new Account(Name = 'Dummy Account', Phone = '9876543210',RecordTypeId = clientRecordType.Id);
        insert newAcc;

        Test.startTest();
        ScFlowFinishProcess.updateAssociation(app.Id, newAcc.Id);
        Test.stopTest();

        Associate__c assoc = [SELECT Account__c, SC_Status__c FROM Associate__c WHERE Application__c = :app.Id LIMIT 1];
        System.assertEquals(newAcc.Id, assoc.Account__c);
        System.assertEquals('Contracts Pending', assoc.SC_Status__c);

        Application__c updatedApp = [SELECT Gconnect_Account__c FROM Application__c WHERE Id = :app.Id];
        System.assertEquals(newAcc.Id, updatedApp.Gconnect_Account__c);
    }
}