@IsTest
private class IncidentTriggerHandlerTest {

    @TestSetup
    static void setupData() {
        // Create a User for runAs context to insert setup objects
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        User u = new User(
            Alias = 'standt',
            Email = 'standarduser' + System.currentTimeMillis() + '@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Testing',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser' + System.currentTimeMillis() + '@test.com'
        );
        insert u;

        // Insert EmailTemplate inside runAs to avoid Mixed DML error
        System.runAs(u) {
            EmailTemplate et = new EmailTemplate(
                DeveloperName = 'Email_to_Subcontractor_when_Incident_created',
                Name = 'Email to Subcontractor when Incident created',
                Subject = 'Test Subject',
                HtmlValue = '<html>Type: {{Type}}, EndUser: {{EndUserName}}, Contractor: {{MainContractorName}}, Client: {{clientName}}, Date: {{Today}}</html>',
                TemplateType = 'custom',
                Encoding = 'UTF-8',
                IsActive = true,
                FolderId = UserInfo.getUserId() // Or use appropriate FolderId for Email Templates
            );
            insert et;
        }

        // Insert non-setup objects (Accounts, Contact) outside runAs block
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];

        Account mainContractor = new Account(Name = 'Main Contractor Inc', RecordTypeId = mcRecordType.Id);
        insert mainContractor;

        Contact c = new Contact(FirstName = 'John', LastName = 'Doe', Email = 'john.doe@test.com');
        insert c;

        Account app = new Account(
            Name = 'Test Application',
            Email__c = 'test@example.com',
            Phone = '1234567890',
            EncryptedKey__c = 'Encrypted123',
            Main_Contractor__c = mainContractor.Id,
            RecordTypeId = clientRecordType.Id
        );
        insert app;
        
        Account euAccount = new Account(Name = 'End User Test', RecordTypeId = euRecordType.Id, Depot_logo__c = 'logo_end_user');
        insert euAccount;
        
        aed0n7__Tax_Legislation__c taxleg = new aed0n7__Tax_Legislation__c(Name = 'test tax', aed0n7__Short_Code__c = 'test');
        insert taxleg;

        aed0n7__Company__c company = new aed0n7__Company__c(
            Name = 'test company',
            aed0n7__Financial_Year_Start_Date__c = Date.today(),
            aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10),
            aed0n7__VAT_Registration_Number__c = 'test111',
            aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly',
            aed0n7__Tax_Legislation__c = taxleg.Id
        );
        insert company;

        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name = 'Depot 1', Main_Contractor__c = mainContractor.Id, aed0n7__Company__c = company.Id);
        insert depot;
    }

    @IsTest
    static void testHandleAfterInsert_SendEmail() {
        // Fetch test data
        Account app = [SELECT Id, Name, Email__c, Main_Contractor__c FROM Account WHERE Name = 'Test Application' LIMIT 1];
        Account mainContractor = [SELECT Id, Name FROM Account WHERE Id = :app.Main_Contractor__c LIMIT 1];
        Account endUser = [SELECT Id, Name FROM Account WHERE Name = 'End User Test' LIMIT 1];
        Contact con = [SELECT Id FROM Contact LIMIT 1];
        EmailTemplate et = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Email_to_Subcontractor_when_Incident_created' LIMIT 1];
        aed0n7__Analysis_1__c depot = [SELECT Id FROM aed0n7__Analysis_1__c LIMIT 1];

        Incident__c incident = new Incident__c(
            Driver__c = app.Id,
            Type__c = 'Vehicle Damage',
            Depot__c = depot.Id,
            Main_Contractor__c = mainContractor.Id,
			End_User__c = 	endUser.Id
        );
        insert incident;

        Test.startTest();
        IncidentTriggerHandler.handleAfterInsert(new List<Incident__c>{incident});
        Test.stopTest();

    }

    
}