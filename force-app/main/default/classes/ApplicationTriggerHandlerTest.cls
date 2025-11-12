@isTest
public class ApplicationTriggerHandlerTest {
    
    @testSetup
    static void setupData() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
         RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
        
        
        
        
        Account mcAccount = new Account();
        mcAccount.Name = 'mc test';
        mcAccount.RecordTypeId = mcRecordType.Id;
        insert mcAccount;
        
        Contact con = new Contact(LastName = 'Test Contact');
        insert con;
        
        Connect_Product__c product = new Connect_Product__c(Name = Label.productNameForEmailSend);
        insert product;
        
        Application__c app1 = new Application__c(
            Email__c = 'test1@example.com',
            SC_Status__c = 'Engaged',
            Gconnect_Account__c = acc.Id,
            SC_Product__c = product.Id,
            Main_Contractor__c = mcAccount.Id
        );
        
        Application__c app2 = new Application__c(
            Email__c = 'test2@example.com',
            SC_Status__c = 'Documents Completed',
            Gconnect_Account__c = acc.Id,
            Main_Contractor__c = mcAccount.Id
        );
        
        insert new List<Application__c>{ app1, app2 };
            }
    
    @isTest
    static void testAfterInsert() {
        List<Application__c> apps = [SELECT Id,Email__c FROM Application__c];
        Test.startTest();
        //ApplicationTriggerHandler.afterInsert(apps);
        ApplicationTriggerHandler.sendWelcomeEmailDC(apps);
        Test.stopTest();
        apps = [SELECT Id, EncryptedKey__c, SubContractor_URL__c FROM Application__c];
        for (Application__c app : apps) {
            System.assertNotEquals(null, app.EncryptedKey__c);
            System.assert(app.SubContractor_URL__c.contains(app.EncryptedKey__c));
        }
    }
    
    @isTest
    static void testAfterUpdate() {
        List<Application__c> apps = [
            SELECT Id, Email__c, EncryptedKey__c, SC_Status__c,Gconnect_Account__c, SC_Product__c, SubContractor_URL__c 
            FROM Application__c
        ];
        
        Map<Id, Application__c> oldMap = new Map<Id, Application__c>();
        
        for (Application__c app : apps) {
            Application__c oldApp = app.clone(false, false, false, false);
            if (app.SC_Status__c == 'Engaged') {
                oldApp.SC_Status__c = 'Pending';
            } else if (app.SC_Status__c == 'Documents Completed') {
                oldApp.SC_Status__c = 'Pending';
            }
            oldApp.EncryptedKey__c = null;
            oldMap.put(app.Id, oldApp);
            
            app.EncryptedKey__c = 'newkey';
        }
        
        Test.startTest();
        ApplicationTriggerHandler.afterUpdate(apps, oldMap);
        Test.stopTest();
    }
    
    
    @isTest
    static void testGenerateEncryptedKey() {
        Id fakeId = '001000000000001';
        String key = ApplicationTriggerHandler.generateEncryptedKey(fakeId, Datetime.now());
        System.assertNotEquals(null, key);
    }
    
    @isTest
    static void testShareAccountWithAssociateContractor() {
        List<Application__c> apps = [
            SELECT Id, Email__c, EncryptedKey__c, SC_Status__c, SC_Product__c, SubContractor_URL__c, Main_Contractor__c, Gconnect_Account__c
            FROM Application__c
        ];
        
        
        Map<Id, Application__c> oldMap = new Map<Id, Application__c>();
        
        for (Application__c app : apps) {
            Application__c oldApp = app.clone(false);
            oldApp.Gconnect_Account__c = null;
            oldMap.put(app.Id, oldApp);
        }
        
        Test.startTest();
        ApplicationTriggerHandler.shareAccountWithAssociateContractor(apps, oldMap);
        Test.stopTest();
    }
    
}