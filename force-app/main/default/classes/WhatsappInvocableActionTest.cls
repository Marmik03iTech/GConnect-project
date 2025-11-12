@isTest
public class WhatsappInvocableActionTest {
    @isTest
    static void testSendWhatsApps() {
        Account testAccount = new Account(Name = 'Test Account', Phone = '1234567890');
        insert testAccount;
        WhatsappInvocableAction.WhatsAppInput input = new WhatsappInvocableAction.WhatsAppInput();
        input.accountId = testAccount.Id;
        input.templateType = 'Tide_Promotion_Template';
        
        List<WhatsappInvocableAction.WhatsAppInput> inputs = new List<WhatsappInvocableAction.WhatsAppInput>{input};

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new WhatsAppMockCallout());

        WhatsappInvocableAction.sendWhatsApps(inputs);
        Test.stopTest();

        Account insertedAccount = [SELECT Name, Phone FROM Account WHERE Id = :testAccount.Id];
        System.assertEquals('Test Account', insertedAccount.Name, 'Account Name does not match');
        System.assertEquals('1234567890', insertedAccount.Phone, 'Account Phone does not match');
    }
    private class WhatsAppMockCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"status": "success", "message": "Mock WhatsApp sent successfully"}');
            return res;
        }
    }
}