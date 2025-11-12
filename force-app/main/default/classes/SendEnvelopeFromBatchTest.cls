@isTest
private class SendEnvelopeFromBatchTest {
    
    /* @isTest
    static void testSendEnvelope_Success() {
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        Id accountId = testAccount.Id;
        String name = 'John Doe';
        String email = 'john.doe@example.com';
        String templateId = 'your_template_id_here';
        
        SendEnvelopeFromBatch.EnvelopeSendResponse response = SendEnvelopeFromBatch.sendEnvelope(accountId, name, email, templateId);
        
        System.assertEquals('Envelope sent successfully', response.message, 'Unexpected success message');
    }
    */
    @isTest
    static void testSendEnvelope_Exception() {
        Account testAccount = new Account(Name = 'Test Account',Bank_Account_No__c = '12345678',Emergency_Contract_Telephone_Number__c ='01234567891',
                                          Sort_Code__c = '123456');
        insert testAccount;
        
        Id accountId = testAccount.Id;
        String name = null; // Invalid name
        String email = 'john.doe@example.com';
        String templateId = '46857a58-ca37-408d-ba97-13024021f58a';
        String myTemplateId = 'testTemplate1';
        
        Test.startTest();
        SendEnvelopeFromBatch.EnvelopeSendResponse response = SendEnvelopeFromBatch.sendEnvelope(accountId, 'Test User', email, templateId);
        Test.stopTest();
        
        System.assertEquals(false, response.status, 'Expected status to be false');
        System.assertNotEquals(null, response.message, 'Expected error message');
    }
}