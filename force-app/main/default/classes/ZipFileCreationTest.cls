@IsTest
public class ZipFileCreationTest {
    @IsTest
    static void testGetDocIdviaRecordId() {
        // Create a test Account record
        Account testAccount = new Account(Name = 'Test Account',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert testAccount;

        // Create a test ContentVersion and link it to the Account record
        ContentVersion testContentVersion = new ContentVersion(
            Title = 'Test File',
            PathOnClient = 'TestFile.txt',
            VersionData = Blob.valueOf('Test file content')
        );
        insert testContentVersion;
        
        List<ContentVersion> insertedCV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :testContentVersion.Id];
        // Get the ContentDocumentId from the ContentVersion
        List<ContentDocument> testContentDocument = [SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE LatestPublishedVersionId = :insertedCV[0].Id  ];

        // Link ContentDocument to Account via ContentDocumentLink
        ContentDocumentLink testContentDocumentLink = new ContentDocumentLink(
            LinkedEntityId = testAccount.Id,
            ContentDocumentId = testContentDocument[0].Id,
            ShareType = 'V'
        );
        insert testContentDocumentLink;

        Test.startTest();
        List<Id> docIds = ZipFileCreation.getDocIdviaRecordId(testAccount.Id);
        Test.stopTest();

        System.assertEquals(1, docIds.size(), 'There should be exactly one document linked to the Account');
       
    }
}