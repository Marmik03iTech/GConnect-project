@isTest
public class SendSMSQueueableJob_Test {
    @isTest
    Public static void sendSMStoCustomertest(){
        RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' LIMIT 1];
         
        Account acc1 = new Account();
        acc1.Name = 'Test Account';
        acc1.Phone = '12345678902323';
        acc1.SubContractor_URL__c = 'https://example.com';
        acc1.RecordTypeId = rt.Id;
        insert acc1;
        
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.Phone = '1234567890';
        acc.Main_Contractor__c = acc1.Id;
        acc.SubContractor_URL__c = 'https://example.com';
        insert acc;
        
        // Mocking the callout response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator1());
         
        Test.startTest();
        SendSMSQueueableJob.sendSMStoCustomer(new List<String>{acc.Id});
        Test.stopTest();
        
    }
    
    @isTest
    Public static void sendSMStoCustomertest1(){
        RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' LIMIT 1];
         
        Account acc1 = new Account();
        acc1.Name = 'Test Account';
        acc1.Phone = '12345678902323';
        acc1.SubContractor_URL__c = 'https://example.com';
        acc1.RecordTypeId = rt.Id;
        insert acc1;
        
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.Phone = '123456789120';
        acc.Main_Contractor__c = acc1.Id;
        acc.SubContractor_URL__c = 'https://example.com';
        insert acc;
        
        // Mocking the callout response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator1());
        
        Test.startTest();
        SendSMSQueueableJob.sendSMStoCustomer(new List<String>{acc.Id});
        Test.stopTest();
        
    }
    
}