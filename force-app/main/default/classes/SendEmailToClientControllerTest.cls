@isTest
public class SendEmailToClientControllerTest {
	
	@isTest
    public static void testMenthod1(){
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' LIMIT 1];
        Account testAccount = new Account(RecordTypeId = clientRecordType.Id, First_Name__c = 'John', Email__c = 'john.doe@example.com', Name = 'John Doe',Bank_Account_No__c = '12345678',Emergency_Contract_Telephone_Number__c ='01234567891',
                                          Sort_Code__c = '123456');
        insert testAccount;
        
        SendEmailToClientController.FlowInputValues flowInputs = new SendEmailToClientController.FlowInputValues();
        flowInputs.accountIdList = new List<String>{testAccount.Id};
        flowInputs.emailSubject = 'Test Email Subject';
        flowInputs.emailBody = 'This is a test email body.';
        
		Test.startTest();
        	List<SendEmailToClientController.FlowInputValues> flowInputList = new List<SendEmailToClientController.FlowInputValues>{flowInputs};
        	SendEmailToClientController.sendEamil(flowInputList);
        Test.stopTest();
        
		List<EmailMessage> sentEmails = [SELECT Id FROM EmailMessage WHERE Subject = 'Test Email Subject'];
        System.assertEquals(1, sentEmails.size(), 'One email should have been sent.');
    }	

}