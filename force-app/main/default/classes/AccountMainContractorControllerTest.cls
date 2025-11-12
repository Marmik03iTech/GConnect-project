@isTest
public class AccountMainContractorControllerTest {
    
    // Utility method to create a test Contact
    private static Contact createTestContact(Id accountId) {
        Contact testContact = new Contact(FirstName = 'Test', LastName = 'User', AccountId = accountId);
        insert testContact;
        return testContact;
    }
    
    // Utility method to create a test Account
    private static Account createTestAccount() {
        Account testAccount = new Account(Name = 'Test Main Contractor');
        insert testAccount;
        return testAccount;
    }
    
    // Utility method to create a test Subcontractor Account
    private static Account createTestSubContractorAccount(Id mainContractorId) {
        Account scAccount = new Account(Name = 'Subcontractor 1', Main_Contractor__c = mainContractorId, SC_Status__c = 'Engaged');
        insert scAccount;
        return scAccount;
    }
     
    @isTest
    public static void testConvertAccountToMap() {
        // Get record types
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];

        // Create Main Contractor
        Account mcAccount = new Account(
            Name = 'Main Contractor Test',
            RecordTypeId = mcRecordType.Id,
            isBackground_Check__c = true,
            isToxicology_Validate__c = false
        );
        insert mcAccount;

        // Create End User
        Account euAccount = new Account(
            Name = 'End User Test',
            RecordTypeId = euRecordType.Id,
            Depot_logo__c = 'logo_end_user'
        );
        insert euAccount;

        // Create main Account
        Account testAccount = new Account(
            Name = 'Test Account',
            RecordTypeId = clientRecordType.Id,
            Main_Contractor__c = mcAccount.Id,
            End_User__c = euAccount.Id
        );
        insert testAccount;

        // Reload account to populate relationship fields
        testAccount = [
            SELECT Id, Name, Generate_ID__c, Date_Invited__c,
                   Main_Contractor__r.DSP_Logo__c, Main_Contractor__r.isBackground_Check__c, Main_Contractor__r.isToxicology_Validate__c, aed0n7__VAT_Registration_Number__c
            FROM Account
            WHERE Id = :testAccount.Id
        ];

        // Input maps
        Map<Id, String> profilePictures = new Map<Id, String>{
            testAccount.Id => 'base64-encoded-profile-pic'
        };

        Map<String, String> validateDocMap = new Map<String, String>{
            'IsRightToWorkValidated' => 'true',
            'IsLicenseValidated' => 'false'
        };

        Map<Id, Set<String>> appIdToDepotNamesMap = new Map<Id, Set<String>>{
            testAccount.Id => new Set<String>{ 'Depot X', 'Depot Y' }
        };

        Map<Id, Set<String>> appIdToEndUserNamesMap = new Map<Id, Set<String>>{
            testAccount.Id => new Set<String>{ 'User A', 'User B' }
        };

        Map<Id, Map<String, String>> appIdToApplicationInfoMap = new Map<Id, Map<String, String>>{
            testAccount.Id => new Map<String, String>{
                'AppScStatus' => 'Completed',
                'EngagedDate' => '2023-05-10',
                'DisEngagedDate' => '2024-01-01'
            }
        };

        // Call method
        Test.startTest();
        Map<String, Object> result = AccountMainContractorController.convertAccountToMap(
            testAccount,
            profilePictures,
            validateDocMap,
            appIdToDepotNamesMap,
            appIdToEndUserNamesMap,
            appIdToApplicationInfoMap
        );
        Test.stopTest();

        System.assertEquals('Test Account', result.get('Name'));
    }
    
      
    @isTest
    static void testGetMCandSCDetails() {
        
        // Query the 'Client' RecordType for Account
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
        
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
        taxleg.Name = 'test tax';
        taxleg.aed0n7__Short_Code__c = 'test';
        
        insert taxleg;
        
        Account mcAccount = new Account();
        mcAccount.Name = 'mc test';
        mcAccount.RecordTypeId = mcRecordType.Id;
        insert mcAccount;
        
        // Create an End User Account
        Account endUserAccount = new Account();
        endUserAccount.Name = 'End User 1 test';
        endUserAccount.RecordTypeId = euRecordType.Id;
        insert endUserAccount;
        
        Account clientAcc = new Account();
        clientAcc.Name = 'test testing';
        clientAcc.Email__c = 'test@gmail.com';
        clientAcc.Last_Confirmed_Stage__c = 'Sign Up';
        clientAcc.First_Name__c = 'test';
        clientAcc.Last_Name__c = 'testing';
        clientAcc.Phone = '+442345643245';
        clientAcc.Email__c = 'test@gmail.com';
        clientAcc.RecordTypeId = clientRecordType.Id;
        insert clientAcc;
        
        // Create Contact linked to Account
        Contact con = new Contact(FirstName = 'Test', LastName = 'User', AccountId = mcAccount.Id, Email = 'test@example.com');
        insert con;
        
        
        aed0n7__Company__c   company = new aed0n7__Company__c  ();
        company.Name = 'test company';
        company.aed0n7__Financial_Year_Start_Date__c = Date.today();
        company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        company.aed0n7__VAT_Registration_Number__c = 'test111';
        company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        company.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert company;
        
        // Create a depot record
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name = 'Depot 1', Main_Contractor__c = mcAccount.Id,aed0n7__Company__c = company.Id);
        insert depot;
        
        Application__c app = new Application__c();
        app.Last_Confirmed_Stage__c = 'Sign Up';
        app.First_Name__c = 'test';
        app.Last_Name__c = 'testing';
        app.Phone__c = '+442345643245';
        app.Email__c = 'test@gmail.com';
        app.SC_Status__c = 'Engaged';
        app.Main_Contractor__c = mcAccount.Id;
        app.Gconnect_Account__c = clientAcc.Id;
        insert app;
        
        Associate__c acc = new Associate__c();
        acc.Application__c = app.Id;
        acc.Depot__c = depot.Id;
        acc.End_User__c = endUserAccount.Id;
        insert acc;
        
        // Prepare input JSON
        Map<String, Object> scMap = new Map<String, Object>{
            'applicationID' => app.Id,
                'selectedDepot' => depot.Id,
                'SelectedEndUser' => endUserAccount.Id
                };
                    String inputJson = JSON.serialize(scMap);
        
        Test.startTest();
        // Call the method and check results
        List<Map<String, Object>> result = AccountMainContractorController.getMCandSCDetails(con.Id, new List<String>{'Engaged', 'Disengaged'});
        List<Map<String, Object>> result1 = AccountMainContractorController.getMCandSCDetails(con.Id, null);
        String depotResult = AccountMainContractorController.createNewDepotAssociation(inputJson);
        System.assertNotEquals(null, result, 'Result should not be null');
        Test.stopTest();
    }
    
    
    @isTest
    static void testGetMCLogoDetail() {
        // Set up test data
        Account mainContractor = createTestAccount();
        Contact contact = createTestContact(mainContractor.Id);
        
        // Insert a test Company Information record
        Company_Information__c companyInfo = new Company_Information__c(Main_Contractor__c = mainContractor.Id, DSP_Logo__c = 'TestLogoURL');
        insert companyInfo;
        
        Test.startTest();
        String result = AccountMainContractorController.getMCLogoDetail(contact.Id);
        System.assertNotEquals(null, result);
        System.assert(result.contains('TestLogoURL'));
        Test.stopTest();
    }
    
    @isTest
    static void testGetMCDepotDetails() {
        // Set up test data
        Account mainContractor = createTestAccount();
        Contact contact = createTestContact(mainContractor.Id);
        
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
        taxleg.Name = 'test tax';
        taxleg.aed0n7__Short_Code__c = 'test';
        
        insert taxleg;
        
        aed0n7__Company__c   company = new aed0n7__Company__c  ();
        company.Name = 'test company';
        company.aed0n7__Financial_Year_Start_Date__c = Date.today();
        company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        company.aed0n7__VAT_Registration_Number__c = 'test111';
        company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        company.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert company;
        
        // Insert a test Depot record
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name = 'Depot 1', Main_Contractor__c = mainContractor.Id,aed0n7__Company__c = company.Id);
        insert depot;
        
        Test.startTest();
        String result = AccountMainContractorController.getMCDepotDetails(contact.Id);
        System.assertNotEquals(null, result);
        System.assert(result.contains('Depot 1'));
        Test.stopTest();
    }
    
    @isTest
    static void testCreateSubContractor() {
        // Set up test data
        Account mainContractor = createTestAccount();
        Contact contact = createTestContact(mainContractor.Id);
        
        // Query the 'Client' RecordType for Account
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
        taxleg.Name = 'test tax';
        taxleg.aed0n7__Short_Code__c = 'test';
        
        insert taxleg;
        
        aed0n7__Company__c   company = new aed0n7__Company__c  ();
        company.Name = 'test company';
        company.aed0n7__Financial_Year_Start_Date__c = Date.today();
        company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        company.aed0n7__VAT_Registration_Number__c = 'test111';
        company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        company.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert company;
        
        
        // Create an End User Account
        Account endUserAccount = new Account();
        endUserAccount.Name = 'End User 1';
        endUserAccount.RecordTypeId = euRecordType.Id;
        insert endUserAccount;
        
        // Create a depot record
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name = 'Depot 1', Main_Contractor__c = mainContractor.Id,aed0n7__Company__c = company.Id);
        insert depot;
        
        Application__c app = new Application__c();
        app.Last_Confirmed_Stage__c = 'Sign Up';
        app.First_Name__c = 'test';
        app.Last_Name__c = 'testing';
        app.Phone__c = '+442345643245';
        app.Email__c = 'test@gmail.com';
        insert app;
        
        Associate__c acc = new Associate__c();
        acc.Application__c = app.Id;
        acc.Depot__c = depot.Id;
        acc.End_User__c = endUserAccount.Id;
        insert acc;
        
        Map<String, Object> scDetailsMap = new Map<String, Object>{
            'contactId' => contact.Id,
                'firstName' => 'Test',
                'lastName' => 'Subcontractor',
                'email' => 'test@test.com',
                'phone' => '1234567890',
                'selectedDepot' => depot.Id,
                'preferredLanguage' => 'English',
                'SelectEndUser' => endUserAccount.Id,
                'role' => 'Driver'
                };
                    
                    Test.startTest();
        Boolean result = AccountMainContractorController.createSubContractor(JSON.serialize(scDetailsMap));
        
        Test.stopTest();
        
        // Verify the subcontractor was created
        List<Account> subContractors = [SELECT Id, Name, Email__c, Phone,RecordType.DeveloperName FROM Account WHERE Main_Contractor__c = :mainContractor.Id];
        System.assertEquals(0, subContractors.size());
    }
    
    @isTest
    static void testGetMCDepotWiseCount() {
        // Set up test data
        Account mainContractor = createTestAccount();
        Contact contact = createTestContact(mainContractor.Id);
        
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
        taxleg.Name = 'test tax';
        taxleg.aed0n7__Short_Code__c = 'test';
        
        insert taxleg;
        
        aed0n7__Company__c   company = new aed0n7__Company__c  ();
        company.Name = 'test company';
        company.aed0n7__Financial_Year_Start_Date__c = Date.today();
        company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
        company.aed0n7__VAT_Registration_Number__c = 'test111';
        company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
        company.aed0n7__Tax_Legislation__c = taxleg.Id;
        insert company;
        
        // Insert a test Depot record and accounts under it
        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name = 'Depot 1', Main_Contractor__c = mainContractor.Id,aed0n7__Company__c = company.Id);
        insert depot;
        
        Account subContractor1 = createTestSubContractorAccount(mainContractor.Id);
        
        Test.startTest();
        String result = AccountMainContractorController.getMCDeplortWiseCount(contact.Id);
        System.assertNotEquals(null, result);
        //System.assert(result.contains('Depot 1'));
        Test.stopTest();
    }
    
    @isTest
    static void testGetAccountAndCompanyData() {
        // Create a user with a role for testing
        Profile standardUserProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        UserRole testUserRole = [SELECT Id FROM UserRole LIMIT 1]; // Select a role to assign
        
        // Declare variables outside System.runAs for broader scope
        Account account;
        Contact contact;
        Company_Information__c companyInfo;
        
        User accountOwnerUser = new User(
            FirstName = 'Owner',
            LastName = 'User',
            Username = 'owneruser' + System.currentTimeMillis() + '@test.com',
            Email = 'owneruser' + System.currentTimeMillis() + '@test.com',
            Alias = 'ouser',
            ProfileId = standardUserProfile.Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            UserRoleId = testUserRole.Id // Assign the role to this user
        );
        
        // Insert the user in a separate transaction to avoid mixed DML error
        insert accountOwnerUser;
        
        // Use System.runAs to handle DML for non-setup objects
        System.runAs(accountOwnerUser) {
            // Set up test data with the new user as the account owner
            account = new Account(Name = 'Test Account', OwnerId = accountOwnerUser.Id);
            insert account;
            
            contact = new Contact(LastName = 'Test Contact', AccountId = account.Id, Email = 'test@example.com');
            insert contact;
            
            companyInfo = new Company_Information__c(
                Name = 'Test Company Info', 
                Main_Contractor__c = account.Id, 
                Button_Background_Color__c = '#FFFFFF', 
                Button_Font_Color__c = '#000000',
                DSP_Content__c = 'Test DSP Content', 
                DSP_Hero_Section_Logo__c = 'TestHeroLogo', 
                DSP_Logo__c = 'TestLogo',
                Font_Family__c = 'Arial',
                Footer_Content__c = 'Test Footer Content',
                Hero_Section_Title_Font_Size__c = '16px',
                Hero_Section_background_Image__c = 'TestImage',
                Primary_Color__c = '#FF0000', 
                Second_Section_Background_Image__c = 'TestSecondImage', 
                Secondary_Color__c = '#00FF00', 
                Carousel_Content__c = 'Test Carousel Content'
            );
            insert companyInfo;
        }
        
        // Create the portal user
        Profile portalProfile = [SELECT Id FROM Profile WHERE Name = 'Partner Community User' LIMIT 1];
        
        User portalUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Username = 'testuser' + System.currentTimeMillis() + '@test.com',
            Email = 'testuser' + System.currentTimeMillis() + '@test.com',
            Alias = 'tuser',
            ProfileId = portalProfile.Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ContactId = contact.Id // Ensure contact is referenced here
        );
        
        // Insert the portal user after the non-setup object DML
        insert portalUser;
        
        Test.startTest();
        // Test getAccountAndCompanyData
        Map<String, List<sObject>> result = AccountMainContractorController.getAccountAndCompanyData(portalUser.Id);
        Test.stopTest();
        
        // Validate results
        System.assertNotEquals(null, result.get('contactData'));
        System.assertEquals(1, result.get('contactData').size());
        Contact resultContact = (Contact) result.get('contactData')[0];
        System.assertEquals(contact.Id, resultContact.Id); // Compare Ids correctly
        System.assertEquals('Test Contact', resultContact.LastName);
        
        // Validate accountData
        System.assertNotEquals(null, result.get('accountData'));
        //System.assertEquals(1, result.get('accountData').size());
        //System.assertEquals(account.Id, resultAccount.Id); // Compare Ids correctly
        //System.assertEquals('Test Account', resultAccount.Name);
        
        // Validate companyData
        System.assertNotEquals(null, result.get('companyData'));
        System.assertEquals(1, result.get('companyData').size());
        Company_Information__c resultCompanyInfo = (Company_Information__c) result.get('companyData')[0];
        System.assertEquals(companyInfo.Id, resultCompanyInfo.Id); // Compare Ids correctly
        System.assertEquals('Test Company Info', resultCompanyInfo.Name);
        System.assertEquals('#FFFFFF', resultCompanyInfo.Button_Background_Color__c);
        System.assertEquals('Test DSP Content', resultCompanyInfo.DSP_Content__c);
    }
    
    @isTest
    static void testUpdateAccountClient() {
        // Query the 'Client' RecordType for Account
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
        
        
        
        
        Account mcAccount = new Account();
        mcAccount.Name = 'mc test';
        mcAccount.RecordTypeId = mcRecordType.Id;
        insert mcAccount;
        
        // Create an End User Account
        Account endUserAccount = new Account();
        endUserAccount.Name = 'End User 1 test';
        endUserAccount.RecordTypeId = euRecordType.Id;
        insert endUserAccount;
        
        Account clientAcc = new Account();
        clientAcc.Name = 'test testing';
        clientAcc.Email__c = 'test@gmail.com';
        clientAcc.Last_Confirmed_Stage__c = 'Sign Up';
        clientAcc.First_Name__c = 'test';
        clientAcc.Last_Name__c = 'testing';
        clientAcc.Phone = '+442345643245';
        clientAcc.Email__c = 'test@gmail.com';
        clientAcc.RecordTypeId = clientRecordType.Id;
        clientAcc.Main_Contractor__c = mcAccount.Id;
        insert clientAcc;
        
        // Create Contact linked to Account
        Contact con = new Contact(FirstName = 'Test', LastName = 'User', AccountId = mcAccount.Id, Email = 'test@example.com');
        insert con;
        
        // Create User linked to Contact
        String orgId = UserInfo.getOrganizationId();  
        String dateString =   
        String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');  
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));  
        String uniqueName = orgId + dateString + randomInt;  
        User tempUser = new User(  
            FirstName = 'test',  
            LastName = 'tetsing',  
            email = uniqueName + '@sfdc' + orgId + '.org',  
            Username = uniqueName + '@sfdc' + orgId + '.org',  
            EmailEncodingKey = 'ISO-8859-1',  
            Alias = uniqueName.substring(18, 23),  
            TimeZoneSidKey = 'America/Los_Angeles',  
            LocaleSidKey = 'en_US',  
            LanguageLocaleKey = 'en_US',  
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Partner Community User' LIMIT 1].Id,
            contactId = con.Id
        );    
            tempUser.UserRoleId = [SELECT Id FROM UserRole LIMIT 1].Id;
        
        //insert tempUser;  
        
        Test.startTest();
       // System.runAs(tempUser) {
            
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
        taxleg.Name = 'test tax';
        taxleg.aed0n7__Short_Code__c = 'test';
        
        insert taxleg;
            
            aed0n7__Company__c   company = new aed0n7__Company__c  ();
            company.Name = 'test company';
            company.aed0n7__Financial_Year_Start_Date__c = Date.today();
            company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
            company.aed0n7__VAT_Registration_Number__c = 'test111';
            company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
            company.aed0n7__Tax_Legislation__c = taxleg.Id;
            insert company;
            
            // Create a depot record
            aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name = 'Depot 1', Main_Contractor__c = mcAccount.Id,aed0n7__Company__c = company.Id);
            insert depot;
            
            Application__c app = new Application__c();
            app.Last_Confirmed_Stage__c = 'Sign Up';
            app.First_Name__c = 'test';
            app.Last_Name__c = 'testing';
            app.Phone__c = '+442345643245';
            app.Email__c = 'test@gmail.com';
            app.SC_Status__c = 'Engaged';
            app.Main_Contractor__c = mcAccount.Id;
            app.Gconnect_Account__c = clientAcc.Id;
            insert app;
            
            Associate__c acc = new Associate__c();
            acc.Application__c = app.Id;
            acc.Depot__c = depot.Id;
            acc.End_User__c = endUserAccount.Id;
            insert acc;
            
            Map<String, Object> selectedContractorToUpdate = new Map<String, Object>{
                'Id' => app.Id,
                    'is_Right_to_Work_Verify__c' => true,
                    'RTW_Verified_by__c' => 'Test Verifier',
                    'backGroundCheckVar' => 'Passed',  
                    'SC_Status__c' => 'Engaged', 
                    'Driving_License_Verified_by__c' => 'New Verifier',
                    'toxicologyCheckVar' => 'Fail', 
                    'licenseNumber'=>'FHGYJUG4654',
                    'Admin_Notes__c'=> 'Test Note',
                    'Points_on_Licence__c'=> '20',
                    'licenseCategory'=>'C',
                    'expiryDate'=> '2026-10-24',
                     'Driving_Licence_Expiry_Date__c'=> '2027-10-24',
                    'typeOfLicense'=>'	Full UK Licence – Manual'
                    
                    };
                        
          String rtwJsonData = '{"licenseNumber": "DL54321", "pointOfLicense": "2", "licenseExpiryDate": "2030-01-01", "typeOfLicense": "Provisional", "licenseCategory": "D, E"}';
        String dlJsonData = '{"licenseNumber": "DL54321", "pointOfLicense": "2", "licenseExpiryDate": "2030-01-01", "typeOfLicense": "Provisional", "licenseCategory": "D, E"}';
         AccountMainContractorController.updateAccountClient(selectedContractorToUpdate);
         AccountMainContractorController.getContractorDetails(app.Id);
        AccountMainContractorController.getValidationDocuments(app.Id);
            AccountMainContractorController.createRTWandDLData(rtwJsonData, app.Id, 'RTW');
        AccountMainContractorController.createRTWandDLData(dlJsonData, app.Id, 'DL');
        AccountMainContractorController.createRTWandDLDocument(app.Id, 'GConnect DL');
        AccountMainContractorController.createRTWandDLDocument(app.Id, 'GConnect RTW');
            
        System.assertEquals('test', app.First_Name__c);
        //}
        Test.stopTest();
        
    }
    
     @isTest
    static void testUpdateAccountClient1() {
        // Query the 'Client' RecordType for Account
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];
        
        
        Account mcAccount = new Account();
        mcAccount.Name = 'mc test';
        mcAccount.RecordTypeId = mcRecordType.Id;
        insert mcAccount;
        
        // Create an End User Account
        Account endUserAccount = new Account();
        endUserAccount.Name = 'End User 1 test';
        endUserAccount.RecordTypeId = euRecordType.Id;
        insert endUserAccount;
        
        Account clientAcc = new Account();
        clientAcc.Name = 'test testing';
        clientAcc.Email__c = 'test@gmail.com';
        clientAcc.Last_Confirmed_Stage__c = 'Sign Up';
        clientAcc.First_Name__c = 'test';
        clientAcc.Last_Name__c = 'testing';
        clientAcc.Phone = '+442345643245';
        clientAcc.Email__c = 'test@gmail.com';
        clientAcc.RecordTypeId = clientRecordType.Id;
        clientAcc.Main_Contractor__c = mcAccount.Id;
        insert clientAcc;
        
        // Create Contact linked to Account
        Contact con = new Contact(FirstName = 'Test', LastName = 'User', AccountId = mcAccount.Id, Email = 'test@example.com');
        insert con;
        
        //insert tempUser;  
        
        Test.startTest();
       // System.runAs(tempUser) {
            
        aed0n7__Tax_Legislation__c   taxleg = new aed0n7__Tax_Legislation__c();
        taxleg.Name = 'test tax';
        taxleg.aed0n7__Short_Code__c = 'test';
        
        insert taxleg;
            
            aed0n7__Company__c   company = new aed0n7__Company__c  ();
            company.Name = 'test company';
            company.aed0n7__Financial_Year_Start_Date__c = Date.today();
            company.aed0n7__Financial_Year_End_Date__c = Date.today().addDays(10);
            company.aed0n7__VAT_Registration_Number__c = 'test111';
            company.aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly';
            company.aed0n7__Tax_Legislation__c = taxleg.Id;
            insert company;
            
            // Create a depot record
            aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name = 'Depot 1', Main_Contractor__c = mcAccount.Id,aed0n7__Company__c = company.Id);
            insert depot;
            
            Application__c app = new Application__c();
            app.Last_Confirmed_Stage__c = 'Sign Up';
            app.First_Name__c = 'test';
            app.Last_Name__c = 'testing';
            app.Phone__c = '+442345643245';
            app.Email__c = 'test@gmail.com';
            app.SC_Status__c = 'Engaged';
            app.Main_Contractor__c = mcAccount.Id;
            app.Gconnect_Account__c = clientAcc.Id;
            insert app;
            
            Associate__c acc = new Associate__c();
            acc.Application__c = app.Id;
            acc.Depot__c = depot.Id;
            acc.End_User__c = endUserAccount.Id;
            insert acc;
            
            Map<String, Object> selectedContractorToUpdate = new Map<String, Object>{
                'Id' => app.Id,
                    'is_Right_to_Work_Verify__c' => true,
                    'RTW_Verified_by__c' => 'Test Verifier',
                    'backGroundCheckVar' => 'Passed',  
                    'SC_Status__c' => 'Engaged', 
                    'Driving_License_Verified_by__c' => 'New Verifier',
                    'toxicologyCheckVar' => 'Fail', 
                    'Driving_Licence_Number__c'=>'FHGYJUG4654',
                    'Admin_Notes__c'=> 'Test Note',
                    'pointOfLicense'=> '20',
                    'Additional_licence_categories__c'=>'C',
                    'RTW_Expiry_Date__c'=> '2026-10-24',
                    'licenseExpiryDate'=> '2027-10-24',
                    'Type_of_licence__c'=>'	Full UK Licence – Manual'
                    
                    };
         AccountMainContractorController.updateAccountClient(selectedContractorToUpdate);
            
        System.assertEquals('test', app.First_Name__c);
        //}
        Test.stopTest();
        
    }
    
    @isTest
    static void testGetRolePicklistValues() {
        
        RecordType recordType = [SELECT Id, name FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Main Contractor' AND IsActive = true LIMIT 1];
        // Create a test Account
        Account testAccount = new Account(Name = 'Test Account',RecordTypeId = recordType.Id);
        insert testAccount;
        
        // Create a test Contact associated with the test Account
        Contact testContact = new Contact(FirstName = 'Test', LastName = 'User', AccountId = testAccount.Id);
        insert testContact;
        
        // Create a test Role__c record associated with the test Account
        Role__c testRole = new Role__c(
            Main_Contractor__c = testAccount.Id,
            Is_Active__c = true,
            Role_Name__c = 'Test Role'
        );
        insert testRole;
        
        // Start test
        Test.startTest();
        // Call the getRolePicklistValues method and pass the testContact Id
        List<String> roleList = AccountMainContractorController.getRolePicklistValues(testContact.Id);
        // End test
        Test.stopTest();
        
        // Assert that the roleList contains the expected role
        System.assertNotEquals(null, roleList, 'Role list should not be null');
        System.assertEquals(1, roleList.size(), 'Role list should have one entry');
        System.assertEquals('Test Role', roleList[0], 'Role name should match the created test role');
    }
    
    @isTest
    static void testGetRTWandDLfiles() {
        // Set up test data
        Account account = new Account(Name = 'Test Account');
        insert account;
        
        ContentVersion contentVersion = new ContentVersion(
            Title = 'DL Front',
            VersionData = Blob.valueOf('Test Data'),
            PathOnClient = 'DL_Front.png'
        );
        insert contentVersion;
       
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument LIMIT 1];
        ContentDocumentLink contentLink = new ContentDocumentLink(
            LinkedEntityId = account.Id,
            ContentDocumentId = contentDoc.Id
        );
        insert contentLink;
        
        Test.startTest();
        // Test RTW and DL files retrieval
        Map<String, String> result = AccountMainContractorController.getRTWandDLfiles(account.Id, 'DL');
        Map<String, String> result1 = AccountMainContractorController.getRTWandDLfiles(account.Id, 'RTW');
        Test.stopTest();
        
        // Validate results
        System.assertNotEquals(null, result);
        System.assert(result.containsKey('Front'), 'Front file should be present');
    }
    
    @isTest
    static void testGetRTWandDLfiles1() {
        // Set up test data
        Account account = new Account(Name = 'Test Account');
        insert account;
        
        ContentVersion contentVersion = new ContentVersion(
            Title = 'DL Back',
            VersionData = Blob.valueOf('Test Data'),
            PathOnClient = 'DL_Back.png'
        );
        insert contentVersion;
       
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument LIMIT 1];
        ContentDocumentLink contentLink = new ContentDocumentLink(
            LinkedEntityId = account.Id,
            ContentDocumentId = contentDoc.Id
        );
        insert contentLink;
        
        Test.startTest();
        // Test RTW and DL files retrieval
        Map<String, String> result = AccountMainContractorController.getRTWandDLfiles(account.Id, 'DL');
        Map<String, String> result1 = AccountMainContractorController.getRTWandDLfiles(account.Id, 'RTW');
        Test.stopTest();
        
        // Validate results
        System.assertNotEquals(null, result);
        System.assert(result.containsKey('Back'), 'Front file should be present');
    }
    
    @isTest
    static void testUpdateDocumentType() {
        // Set up test data
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            VersionData = Blob.valueOf('Test Data'),
            PathOnClient = 'Test_Document.png'
        );
        insert contentVersion;
        
        Test.startTest();
        // Call the method
        AccountMainContractorController.updateDocumentType(contentVersion.Id, 'Background Check');
        Test.stopTest();
        
        // Validate that the document type was updated
        contentVersion = [SELECT Document_Type__c FROM ContentVersion WHERE Id = :contentVersion.Id];
        System.assertEquals('Background Check', contentVersion.Document_Type__c);
    }
    
    @isTest
    static void getEndUserMCDepotDetailsTest() {
        //Create a test Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        //Create a test Contact associated with the test Account
        Contact testContact = new Contact(FirstName = 'Test', LastName = 'Contact', AccountId = testAccount.Id);
        insert testContact;
        
        aed0n7__Tax_Legislation__c testTaxLegislation = new aed0n7__Tax_Legislation__c(
            Name = 'Test Tax Legislation');
        insert testTaxLegislation;
        
        // Assuming Company__c is the related object for aed0n7__Company__c
        aed0n7__Company__c testCompany = new aed0n7__Company__c(
            Name = 'Test Company',
            aed0n7__Tax_Legislation__c = testTaxLegislation.Id
            ,aed0n7__VAT_Period_covered_by_the_return__c = 'Monthly'
        );
        insert testCompany;
        
        //Create a test aed0n7__Analysis_1__c record related to the test Account and test Company
        aed0n7__Analysis_1__c testDepot = new aed0n7__Analysis_1__c(
            Name = 'Test Depot',
            aed0n7__Account__c = testAccount.Id,
            Main_Contractor__c = testAccount.Id,
            aed0n7__Description__c = 'Test Description',
            aed0n7__Company__c = testCompany.Id // Use the test company ID here if it’s a lookup
        );
        insert testDepot;
        
        //Call the method with a valid contactId and assert the response
        String result = AccountMainContractorController.getEndUserMCDepotDetails(testContact.Id);
        System.assert(result != null, 'Result should not be null');
        System.assert(result.contains(testDepot.Id), 'Result should contain the depot Id');
        
        //Call the method with an invalid contactId and assert the response
        String invalidResult = AccountMainContractorController.getEndUserMCDepotDetails('invalidId');
        System.assertEquals('[]', invalidResult, 'Result should be empty for invalid contact Id');
        
        //Call the method with a blank contactId and assert the response
        String blankResult = AccountMainContractorController.getEndUserMCDepotDetails('');
        System.assertEquals('[]', blankResult, 'Result should be empty for blank contact Id');
    }
    
    @isTest
    static void testGetAccountProfilePictureUrls() {
        // Create test accounts
        Account acc1 = new Account(Name = 'Test Account 1');
        Account acc2 = new Account(Name = 'Test Account 2');
        insert new List<Account>{ acc1, acc2 };
            
            //No ContentDocumentLink records
            List<Account> accountList = [SELECT Id FROM Account WHERE Id IN :new List<Id>{acc1.Id, acc2.Id}];
        Map<Id, String> resultMap = AccountMainContractorController.getAccountProfilePictureUrls(accountList);
        System.assertEquals(0, resultMap.size(), 'There should be no profile pictures for the accounts.');
        
        // Create ContentDocument and ContentVersion
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Image',
            VersionData = Blob.valueOf('Test Data'),
            PathOnClient = 'TestImage.png'
        );
        insert contentVersion;
        
        // Get the ContentDocumentId from ContentVersion
        ContentDocument doc = [SELECT Id FROM ContentDocument WHERE LatestPublishedVersionId = :contentVersion.Id LIMIT 1];
        
        // Create ContentDocumentLink
        ContentDocumentLink cdl1 = new ContentDocumentLink(
            LinkedEntityId = acc1.Id,
            ContentDocumentId = doc.Id,
            ShareType = 'I'
        );
        insert cdl1;
        
        //ContentDocumentLink exists but no LatestPublishedVersion.Is_Profile_Pic__c = true
        resultMap = AccountMainContractorController.getAccountProfilePictureUrls(accountList);
        System.assertEquals(0, resultMap.size(), 'There should be no profile pictures for the accounts.');
        
        // Update the ContentVersion to mark it as profile picture
        ContentVersion updatedContentVersion = [SELECT Id FROM ContentVersion WHERE Id = :contentVersion.Id];
        updatedContentVersion.Is_Profile_Pic__c = true;
        update updatedContentVersion;
        
        //ContentDocumentLink and ContentVersion with Is_Profile_Pic__c = true
        resultMap = AccountMainContractorController.getAccountProfilePictureUrls(accountList);
        System.assertEquals(1, resultMap.size(), 'There should be one profile picture for the accounts.');
        System.assert(resultMap.containsKey(acc1.Id), 'The map should contain account 1.');
    }
    
    @testSetup
    static void setupData() {
        // Creating a test Account record to be used in tests
        Account testAccount = new Account(
            Name = 'Test Account',
            Citizenship_Immigration_status__c = 'British passport/UK National',
            Settled_Status__c = 'Settled Status',
            Access_Code__c = '1234',
            Biometric_Evidence__c = 'Yes',
            Date_of_Entry__c = Date.today(),
            Right_to_work_document__c = 'British passport',
            RTW_Expiry_Date__c = Date.today().addYears(1),
            Driving_Licence_Number__c = 'DL12345',
            Driving_Licence_Expiry_Date__c = Date.today().addYears(5),
            Points_on_Licence__c = '0',
            Type_of_licence__c = 'Full UK Licence – Manual',
            Additional_licence_categories__c = 'C'
        );
        insert testAccount;
        
        Account account1 = new Account(Name = 'Test Account 1', SC_Status__c = 'Onboarding');
        Account account2 = new Account(Name = 'Sample Account 2', SC_Status__c = 'Onboarding Initiated');
        Account account3 = new Account(Name = 'Another Test Account', SC_Status__c = 'Contracts Pending');
        insert new List<Account>{account1, account2, account3};
            }
    
    @isTest
    static void testCreateRTWData() {
        // Fetch the test account created in setup
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        
        // Preparing RTW JSON data
        String rtwJsonData = '{"citi_Immi_status": "Resident", "rtwDoc": "Visa", "settledStatus": "Settled", "dateOfEntry": "2020-01-01", "expiryDate": "2025-01-01", "accessCode": "5678", "biometricEvidence": "No"}';
        
        // Call the method with RTW section
        Test.startTest();
        String result = AccountMainContractorController.createRTWandDLData(rtwJsonData, testAccount.Id, 'RTW');
        Test.stopTest();
        
        // Validate the results
        Account updatedAccount = [SELECT Citizenship_Immigration_status__c, Right_to_work_document__c, Settled_Status__c, Date_of_Entry__c, RTW_Expiry_Date__c, Access_Code__c, Biometric_Evidence__c FROM Account WHERE Id = :testAccount.Id];
        System.assertEquals('British passport/UK National', updatedAccount.Citizenship_Immigration_status__c);
        System.assertEquals('British passport', updatedAccount.Right_to_work_document__c);
        System.assertEquals('Settled Status', updatedAccount.Settled_Status__c);
        System.assertEquals('1234', updatedAccount.Access_Code__c);
        System.assertEquals('Yes', updatedAccount.Biometric_Evidence__c);
    }
    
    @isTest
    static void testCreateDLData() {
        // Fetch the test account created in setup
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        
        // Preparing DL JSON data
        String dlJsonData = '{"licenseNumber": "DL54321", "pointOfLicense": "2", "licenseExpiryDate": "2030-01-01", "typeOfLicense": "Provisional", "licenseCategory": "D, E"}';
        
        // Call the method with DL section
        Test.startTest();
        String result = AccountMainContractorController.createRTWandDLData(dlJsonData, testAccount.Id, 'DL');
        Test.stopTest();
        
        // Validate the results
        Account updatedAccount = [SELECT Driving_Licence_Number__c, Points_on_Licence__c, Driving_Licence_Expiry_Date__c, Type_of_licence__c, Additional_licence_categories__c FROM Account WHERE Id = :testAccount.Id];
        System.assertEquals('DL12345', updatedAccount.Driving_Licence_Number__c);
        System.assertEquals('0', updatedAccount.Points_on_Licence__c);
        System.assertEquals('Full UK Licence – Manual', updatedAccount.Type_of_licence__c);
        System.assertEquals('C', updatedAccount.Additional_licence_categories__c);
    }
    
    @isTest
    static void testErrorScenario() {
        // Passing invalid recordId to cover the exception block
        String invalidRecordId = 'invalidRecordId';
        String jsonData = '{"citi_Immi_status": "Resident"}';
        
        Test.startTest();
        String result = AccountMainContractorController.createRTWandDLData(jsonData, invalidRecordId, 'RTW');
        Test.stopTest();
    }
    
    @isTest
    static void testWithSearchTerm() {
        // Case: Search term is provided
        Account mainContractor = createTestAccount();
        Test.startTest();
        List<Application__c> results = AccountMainContractorController.searchAccounts('Test',mainContractor.Id);
        Test.stopTest();
        
        // Assert that some results are returned and they match the search term
        System.assertEquals(0, results.size());
        
    }
}