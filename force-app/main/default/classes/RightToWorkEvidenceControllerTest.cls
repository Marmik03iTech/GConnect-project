@IsTest
public class RightToWorkEvidenceControllerTest {

    @IsTest
    static void testRightToWorkEvidenceControllerWithDocument() {
        Account testAccount = new Account(
            First_Name__c = 'Test RTW Account',
            Last_Name__c = 'Test',
            Name = 'Test RTW Account Test',
            Date_of_Birth__c = Date.newInstance(1990, 1, 1),
            RTW_Expiry_Date__c = Date.today().addDays(365),
            Citizenship_Immigration_status__c = 'British passport/UK National'
        );
        insert testAccount;
        
        // Step 1: Create test Application
        Application__c testAcc = new Application__c(
            First_Name__c = 'Test RTW Account',
            Last_Name__c = 'Test',
            Date_of_Birth__c = Date.newInstance(1990, 1, 1),
            RTW_Expiry_Date__c = Date.today().addDays(365),
            Citizenship_Immigration_status__c = 'British passport/UK National',
            Gconnect_Account__c = testAccount.Id
        );
        insert testAcc;
        
        Application__c testAcc2 = new Application__c(
            First_Name__c = 'Test RTW Account',
            Last_Name__c = 'Test',
            Date_of_Birth__c = Date.newInstance(1990, 1, 1),
            RTW_Expiry_Date__c = Date.today().addDays(365),
            Citizenship_Immigration_status__c = 'British passport/UK National'
        );
        insert testAcc2;

        // Step 2: Insert ContentVersion properly (with all required fields)
        ContentVersion cv = new ContentVersion(
            Title = 'RTW Front Image',
            PathOnClient = 'RTW_Front.jpg',
            VersionData = Blob.valueOf('Dummy content'),
            IsMajorVersion = true
        );
        insert cv;

        // Step 3: Get ContentDocumentId from inserted ContentVersion
        Id contentDocumentId = [
            SELECT ContentDocumentId 
            FROM ContentVersion 
            WHERE Id = :cv.Id
        ].ContentDocumentId;

        // Step 4: Link the document to the Account using ContentDocumentLink
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = contentDocumentId,
            LinkedEntityId = testAcc.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;
        
        ContentDocumentLink cdl2 = new ContentDocumentLink(
            ContentDocumentId = contentDocumentId,
            LinkedEntityId = testAcc2.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl2;

        // Step 5: Simulate page parameter
        Test.startTest();
        ApexPages.currentPage().getParameters().put('id', testAcc.Id);
        RightToWorkEvidenceController ctrl = new RightToWorkEvidenceController();
        
        ApexPages.currentPage().getParameters().put('id', testAcc2.Id);
        RightToWorkEvidenceController ctrl2 = new RightToWorkEvidenceController();
        Test.stopTest();

        // Step 6: Assertions
       // System.assertEquals('Test RTW Account', ctrl.name);
        System.assertNotEquals(null, ctrl.birthDateStr);
        System.assertNotEquals(null, ctrl.expiryDateStr);
        System.assertEquals('British passport/UK National', ctrl.docStatus);
        System.assertNotEquals(null, ctrl.generatedDate);
    }

    @IsTest
    static void testRightToWorkEvidenceControllerWithoutId() {
        Test.startTest();
        ApexPages.currentPage().getParameters().remove('id');
        RightToWorkEvidenceController ctrl = new RightToWorkEvidenceController();
        Test.stopTest();

        System.assertEquals(null, ctrl.name);
        System.assertEquals(null, ctrl.passportFrontImageUrl);
        System.assertNotEquals(null, ctrl.generatedDate);
    }
}