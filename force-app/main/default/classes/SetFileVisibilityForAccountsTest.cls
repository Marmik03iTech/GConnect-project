@isTest
private class SetFileVisibilityForAccountsTest {

    static testMethod void testFileVisibilityForAccounts() {
        // Create test Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        // Create test ContentDocumentLink related to the Account
        ContentVersion testContent = new ContentVersion(
            Title = 'Test Content',
            PathOnClient = 'test.pdf',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert testContent;
        
        ContentDocument testDocument = [SELECT Id FROM ContentDocument LIMIT 1];
        
        ContentDocumentLink testLink = new ContentDocumentLink(
            LinkedEntityId = testAccount.Id,
            ContentDocumentId = testDocument.Id,
            ShareType = 'I'
        );
        
        Test.startTest();
        
        // Insert the ContentDocumentLink
        insert testLink;
        
        Test.stopTest();
        
        // Verify if the visibility is set to 'AllUsers'
        testLink = [SELECT Visibility FROM ContentDocumentLink WHERE Id = :testLink.Id];
        System.assertEquals('AllUsers', testLink.Visibility, 'Visibility should be set to AllUsers');
    }
}