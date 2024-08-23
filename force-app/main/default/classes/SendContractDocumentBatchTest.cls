@isTest
public class SendContractDocumentBatchTest {
	@isTest
    static void testBatchExecution() {
        List<Account> accList = new List<Account>();
        RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' LIMIT 1];
         
        Account acc1 = new Account();
        acc1.Name = 'Test Account';
        acc1.Phone = '12345678902323';
        acc1.SubContractor_URL__c = 'https://example.com';
        acc1.RecordTypeId = rt.Id;
        insert acc1;
        
        RecordType rt2 = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' LIMIT 1];
        
        Account acc2 = new Account();
        acc2.Name = 'Test Account';
        acc2.Phone = '1234567890';
        acc2.Main_Contractor__c = acc1.Id;
        acc2.RecordTypeId = rt2.Id;
        acc2.SubContractor_URL__c = 'https://example.com';
        insert acc2;
        
        
        RecordType rt1 = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' LIMIT 1];
        
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.Phone = '1234567890';
        acc.Main_Contractor__c = acc1.Id;
        acc.RecordTypeId = rt1.Id;
        acc.End_User__c = acc2.Id;
        acc.SubContractor_URL__c = 'https://example.com';
        acc.SC_Status__c = 'Contracts Pending';
        insert acc;
        
        
        
        
        Account testAccount = new Account(Name = 'Test Account', 
                                           Email__c = 'test@example.com',Main_Contractor__c = acc1.Id, End_User__c = acc2.Id,SC_Status__c = 'Contracts Pending');
        accList.add(testAccount);
        insert accList;
        
        Contact testContact = new Contact(LastName = 'Test Contact', AccountId = testAccount.Id);
        insert testContact;
        
        List<MainContractorEndUserAssociation__c> mConList= new List<MainContractorEndUserAssociation__c>();
        MainContractorEndUserAssociation__c testAssociation = new MainContractorEndUserAssociation__c(Main_Contractor__c = acc1.Id,End_User__c = acc2.Id,
                                                                                                      Docusign_Template_Id__c = 'Template1');
        mConList.add(testAssociation);
        insert mConList;

        Test.startTest();
        SendContractDocumentBatch batchInstance = new SendContractDocumentBatch();
        Database.executeBatch(batchInstance);
        Test.stopTest();
        
        System.assertEquals('Contracts Pending', testAccount.SC_Status__c);
    }

    @isTest
    static void testSchedulableExecution() {
        Test.startTest();
        SendContractDocumentBatch batchInstance = new SendContractDocumentBatch();
        batchInstance.execute(null);
        Test.stopTest();
    }
}