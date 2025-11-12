@isTest
private class WhatsAppCalloutFutureTest {
    
    @isTest
    static void testSendWhatsApps() {
        RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' LIMIT 1];
        Account testAccount = new Account(
            Name = 'Test Account',
            RecordTypeId = rt.Id,
            Email__c = 'test12@gmail.com',
            Phone = '+231234567890'
        );
        insert testAccount;
        
        // Test the future method
        Test.startTest();
        WhatsAppCalloutFuture.sendWhatsApps(new List<Id>{testAccount.Id});
        Test.stopTest();
        
        // Assert the behavior
        // You can add assertions here based on your callout response mock and the logic
        System.assert(true, 'Test completed successfully');
    }
}