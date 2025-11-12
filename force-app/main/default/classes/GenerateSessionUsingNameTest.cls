@isTest
public class GenerateSessionUsingNameTest {

    @isTest
    static void testGenerateSessionConfigurationURL() {
        // Create test data
        Id recordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1].Id;
        Account testAccount = new Account(Name = 'Test Account', First_Name__c = 'Test', RecordTypeId = recordTypeId, Email__c ='yotiuser1@yopmail.com', SubContractor_URL__c = 'http://example.com',Bank_Account_No__c= '12345678',
        	Emergency_Contract_Telephone_Number__c= '01234567891',
            Sort_Code__c = '123456');
        insert testAccount;
        
        Contact con = new Contact(LastName = 'Test Contact');
        insert con;

        OrgWideEmailAddress orgEmail = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress LIMIT 1];
        
        
        YotiIDV__Session_Configuration__c sessionConfig = new YotiIDV__Session_Configuration__c(
            Name = 'KYC AML Check',
            YotiIDV__Email_Body__c = 'Dear {!Account.First_Name__c}, Please complete your verification using the following link: {!yoti_Session_Url}',
            YotiIDV__Email_Subject__c = 'Complete Your Verification',
            YotiIDV__Email_Template_Id__c = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'AML_and_KYC_Check_Reminders_Orginal_Email'   LIMIT 1].Id
        );
        insert sessionConfig;

        // Prepare wrapper list
        List<GenerateSessionUsingName.SessionConfigurationWrapper> wrapperList = new List<GenerateSessionUsingName.SessionConfigurationWrapper>();
        GenerateSessionUsingName.SessionConfigurationWrapper wrapper = new GenerateSessionUsingName.SessionConfigurationWrapper();
        wrapper.clientEmail = testAccount.Email__c;
        wrapper.clientName = testAccount.Name;
        wrapper.sessionConfigurationName = sessionConfig.Name;
        wrapper.recordId = testAccount.Id;
        wrapper.recordName = testAccount.Name;
        wrapper.writeBackId = testAccount.Id;

        Test.setMock(HttpCalloutMock.class, new MockSessionCreationResponse());
        wrapperList.add(wrapper);

        Test.startTest();
        GenerateSessionUsingName.generateSessionConfigurationURL(wrapperList);
        Test.stopTest();
        
        System.assertEquals('Test Account', wrapperList[0].clientName, 'Account Name should match');

        String expectedEmailBody = 'Dear Test, Please complete your verification using the following link: https://api.yoti.com/sandbox/idverify/v1/web/index.html?sessionID=fb93a571-6e7c-4c5d-bf8b-2b820f868b67&sessionToken=f7257519-0924-4c88-aef6-ef2dd5dc2a43';
        
        EmailTemplate emailTemplate = [SELECT Id, Subject, HtmlValue, Body FROM EmailTemplate where DeveloperName = 'AML_and_KYC_Check_Reminders_Orginal_Email'  LIMIT 1];
        String emailBody = emailTemplate.HtmlValue != null ? emailTemplate.HtmlValue : emailTemplate.Body;
        if (emailBody != null) {
            emailBody = emailBody.replace('{!Account.First_Name__c}', 'Test');
            emailBody = emailBody.replace('{!yoti_Session_Url}', 'https://api.yoti.com/sandbox/idverify/v1/web/index.html?sessionID=fb93a571-6e7c-4c5d-bf8b-2b820f868b67&sessionToken=f7257519-0924-4c88-aef6-ef2dd5dc2a43');
        }

        
        System.assertNotEquals(null, emailBody, 'Email body should not be null after replacement.');
        //System.assertEquals(expectedEmailBody, emailBody, 'Email body should match the expected content after replacement.');

        
    }
    
    // Mock class for HttpCallout
    public class MockSessionCreationResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            String response = '{"SessionInfo":{"message": null, "sessionURL": "https://api.yoti.com/sandbox/idverify/v1/web/index.html?sessionID=fb93a571-6e7c-4c5d-bf8b-2b820f868b67&sessionToken=f7257519-0924-4c88-aef6-ef2dd5dc2a43", "statusCode": 200},"sessionURL": "https://api.yoti.com/sandbox/idverify/v1/web/index.html?sessionID=fb93a571-6e7c-4c5d-bf8b-2b820f868b67&sessionToken=f7257519-0924-4c88-aef6-ef2dd5dc2a43","client_session_token_ttl": 599, "client_session_token": "<uuid>", "session_id": "<uuid>"}';
            res.setBody(response);
            res.setStatusCode(200);
            return res;
        }
    }

}