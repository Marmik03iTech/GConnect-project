@isTest
public class ContentDocumentLinkHandlerTest {

    @isTest
    public static void testShareWithAccounts() {
        // Step 1: Create Account
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Step 2: Create Application__c with Gconnect_Account__c
        Application__c app = new Application__c( Gconnect_Account__c = acc.Id);
        insert app;

        // Step 3: Create ContentVersion (creates ContentDocument automatically)
        ContentVersion cv = new ContentVersion(
            Title = 'Driving License Front',
            PathOnClient = 'Driving_License_Front.jpg',
            VersionData = Blob.valueOf('FakeContent'),
            IsMajorVersion = true
        );
        insert cv;

        // Get the ContentDocument Id
        Id docId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

        // Step 4: Add custom fields to latest published version
        ContentDocument doc = [SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE Id = :docId];
        ContentVersion cvUpdate = new ContentVersion(
            Id = doc.LatestPublishedVersionId,
            Document_Type__c = 'Driving License Front',
            Is_Profile_Pic__c = false
        );
        update cvUpdate;

        // Step 5: Create new ContentDocumentLink (simulate uploaded to application)
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = docId,
            LinkedEntityId = app.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;

        // Step 6: Run the handler method
        Test.startTest();
        ContentDocumentLinkHandler.shareWithAccounts(new Set<Id>{ app.Id }, new List<ContentDocumentLink>{ cdl });
        Test.stopTest();

        // Step 7: Assert that the document is now also shared with the account
        List<ContentDocumentLink> links = [
            SELECT Id, LinkedEntityId, ContentDocumentId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId = :acc.Id AND ContentDocumentId = :docId
        ];
        System.assertEquals(1, links.size(), 'Document should be linked to the Account');

        // Step 8: Verify Application flags were updated
        Application__c updatedApp = [SELECT isDriving_License_Verify__c FROM Application__c WHERE Id = :app.Id];
        System.assertEquals(false, updatedApp.isDriving_License_Verify__c, 'Driving License Verify flag should be set to false');
    }
}