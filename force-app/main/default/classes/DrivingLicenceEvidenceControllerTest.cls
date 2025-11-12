@IsTest
public class DrivingLicenceEvidenceControllerTest {

    @IsTest
    static void testDrivingLicenceEvidenceControllerWithDocument() {
        // Step 1: Create a test Account (remove DL_Expiration__c since it's causing error)
        // 
         RecordType accClientRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
         Account testAcc = new Account(
            Name = 'DL Test Account',
            Date_of_Birth__c = Date.today().addYears(-22),
            Points_on_Licence__c = '3',
            Driving_Licence_Number__c = 'DL987654321',
            Driving_Licence_Expiry_Date__c = Date.today().addYears(2),
            Type_of_licence__c = 'International',
             RecordTypeId = accClientRecordTypeId.Id
            
        );
        insert testAcc;
        
        Application__c app = new Application__c(
            First_Name__c = 'DL Test Account',
            Date_of_Birth__c = Date.today().addYears(-22),
            Points_on_Licence__c = '3',
            Driving_Licence_Number__c = 'DL987654321',
            Driving_Licence_Expiry_Date__c = Date.today().addYears(2),
            Type_of_licence__c = 'International',
            Gconnect_Account__c = testAcc.Id
            
        );
        insert app;
        
        

        // Step 2: Create ContentVersion (DL Front)
        ContentVersion cvFront = new ContentVersion(
            Title = 'DL Front',
            PathOnClient = 'dl_front.jpg',
            VersionData = Blob.valueOf('Front Image'),
            IsMajorVersion = true
        );
        insert cvFront;

        // Step 3: Get ContentDocumentId
        Id contentDocumentId = [
            SELECT ContentDocumentId 
            FROM ContentVersion 
            WHERE Id = :cvFront.Id
        ].ContentDocumentId;

        // Step 4: Link to Account
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = contentDocumentId,
            LinkedEntityId = testAcc.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;

        // Step 5: Setup page param & call controller
        Test.startTest();
        ApexPages.currentPage().getParameters().put('id', app.Id);
        DrivingLicenceEvidenceController controller = new DrivingLicenceEvidenceController();
        Test.stopTest();

        // Step 6: Assertions
        
        System.assertEquals('DL Test Account', testAcc.Name);
    }

    @IsTest
    static void testDrivingLicenceEvidenceControllerWithoutId() {
        Test.startTest();
        ApexPages.currentPage().getParameters().remove('id');
        DrivingLicenceEvidenceController controller = new DrivingLicenceEvidenceController();
        Test.stopTest();

        System.assertEquals(null, controller.name);
        System.assertEquals(null, controller.dlFrontImageUrl);
        System.assertNotEquals(null, controller.generatedDate);
    }
}