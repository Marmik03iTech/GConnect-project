@isTest
public class FileZipDownloadButtonControllerTest {

    @testSetup
    static void setupTestData() {
        // Create an Account
        Account acc = new Account(
            Name = 'Test Account',
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Citizenship_Immigration_status__c = 'British passport/UK National',
            Driving_Licence_Number__c = 'DL123456'
        );
        insert acc;

        // Create an Application__c record
        Application__c app = new Application__c(
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Citizenship_Immigration_status__c = 'British passport/UK National',
            Driving_Licence_Number__c = 'DL123456',
            Gconnect_Account__c = acc.Id,
            Biometric_Evidence__c = 'No',
            Access_Code__c = 'TestCode'
        );


        insert app;

        // Create a dummy ContentVersion (RTW Front Image)

        // Now link documents to Application__c (NOT Account)
        List<ContentVersion> contentVersions = new List<ContentVersion>{
            new ContentVersion(
                Title = 'RTW Front Image',
                PathOnClient = 'RTW_Front.jpg',
                VersionData = Blob.valueOf('Test Data'),
                IsMajorVersion = true
            ),
                new ContentVersion(
                    Title = 'DL Front',
                    PathOnClient = 'DL_Front.jpg',
                    VersionData = Blob.valueOf('Test Data'),
                    IsMajorVersion = true
                ),
                new ContentVersion(
                    Title = 'DL Back',
                    PathOnClient = 'DL_Back.jpg',
                    VersionData = Blob.valueOf('Test Data'),
                    IsMajorVersion = true
                )
                };
                    insert contentVersions;
        
        // Link to Application__c record (app.Id)
        List<ContentDocumentLink> links = new List<ContentDocumentLink>();
        for (ContentVersion cv : [
            SELECT ContentDocumentId FROM ContentVersion
            WHERE Title IN ('RTW Front Image', 'DL Front', 'DL Back')
        ]) {
            links.add(new ContentDocumentLink(
                ContentDocumentId = cv.ContentDocumentId,
                LinkedEntityId = app.Id, // <--- Corrected here
                ShareType = 'V',
                Visibility = 'AllUsers'
            ));
        }
        insert links;
    }
    @isTest
    static void testGetDocDataViaRecordId() {
        Application__c acc = [SELECT Id FROM Application__c LIMIT 1];
        Test.startTest();
        List<ContentDocumentLink> links = FileZipDownloadButtonController.getDocDataviaRecordId(acc.Id);
        Test.stopTest();

        System.assertNotEquals(0, links.size(), 'Expected linked documents to be returned');
    }

    @isTest
    static void testGenerateComplianceBundle() {
        Application__c app = [SELECT Id FROM Application__c LIMIT 1];

        Test.startTest();
        List<String> docIds = FileZipDownloadButtonController.generateComplianceBundle(app.Id);
        Test.stopTest();

        System.assert(docIds.size() >= 2, 'Expected at least 2 documents generated (DL + RTW)');
    }

    @isTest
    static void testDeleteSpecificDocuments() {
        Application__c app = [SELECT Id FROM Application__c LIMIT 1];

        // Call generation first to ensure deletable docs exist
        FileZipDownloadButtonController.generateComplianceBundle(app.Id);

        Test.startTest();
        String result = FileZipDownloadButtonController.deleteSpecificDocuments(app.Id);
        Test.stopTest();

        System.assertEquals('Deleted successfully', result, 'Expected successful deletion message');
    }
}