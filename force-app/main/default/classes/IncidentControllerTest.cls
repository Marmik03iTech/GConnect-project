@isTest
public class IncidentControllerTest {

    static testMethod void testIncidentControllerMethods() {
        // Setup test data
        RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        RecordType mcRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Main_Contractor' AND IsActive = true LIMIT 1];
        RecordType euRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'End_User' AND IsActive = true LIMIT 1];

        Account mcAccount = new Account(Name = 'Main Contractor Test', RecordTypeId = mcRecordType.Id, isBackground_Check__c = true, isToxicology_Validate__c = false);
        insert mcAccount;

        Account euAccount = new Account(Name = 'End User Test', RecordTypeId = euRecordType.Id, Depot_logo__c = 'logo_end_user');
        insert euAccount;

        Account testAccount = new Account(Name = 'Test Account', RecordTypeId = clientRecordType.Id, Main_Contractor__c = mcAccount.Id, End_User__c = euAccount.Id, SC_Status__c = 'Engaged');
        insert testAccount;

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

        aed0n7__Analysis_1__c depot = new aed0n7__Analysis_1__c(Name = 'Depot 1', Main_Contractor__c = mcAccount.Id, aed0n7__Company__c = company.Id);
        insert depot;

        Account acc = new Account(Name = 'Test Account', SC_Status__c = 'Engaged');
        insert acc;

        Contact contact = new Contact(FirstName = 'John', LastName = 'Doe', AccountId = mcAccount.Id, Email = 'john.doe@test.com');
        insert contact;

        Application__c app = new Application__c(Gconnect_Account__c = testAccount.Id, First_Name__c = 'Test', Main_Contractor__c = mcAccount.Id, Last_Name__c = 'Account', Email__c = 'john.doe@test.com', EncryptedKey__c = 'key123');
        insert app;

        Associate__c associate = new Associate__c(Application__c = app.Id, SC_Status__c = 'Contracts Sent', End_User__c = euAccount.Id, Depot__c = depot.Id,  Account__c = testAccount.Id);
        insert associate;

        Incident__c incident = new Incident__c(Driver__c = acc.Id, End_User__c = euAccount.Id, Main_Contractor__c = mcAccount.Id, Status__c = 'Requested', Type__c = 'Vehicle Damage', Date_of_Incident__c = System.now(), Depot__c = depot.Id);
        insert incident;

        ContentVersion contentVersion = new ContentVersion(Title = 'Test File', PathOnClient = 'TestFile.jpg', VersionData = Blob.valueOf('Test Content'));
        insert contentVersion;

        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId,
            LinkedEntityId = incident.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;

        Test.startTest();

        List<AggregateResult> aggResults = IncidentController.getAssociateEndUserWithApp(app.Id);
        System.assertNotEquals(null, aggResults);
        System.assertEquals(1, aggResults.size());
        
        List<AggregateResult> assocDepots = IncidentController.getAssocDepotWithAppEndUser(app.Id, euAccount.Id);
		System.assertNotEquals(0, assocDepots.size(), 'Should return associated depots');

        Map<String, String> driverMCMap = IncidentController.getDriverAndMCdata(app.Id, contact.Id);
        System.assert(driverMCMap.containsKey('MCAccountName'));
        System.assert(driverMCMap.containsKey('AccountName'));
        System.assertEquals(mcAccount.Name, driverMCMap.get('MCAccountName'));
        System.assertEquals(testAccount.Name, driverMCMap.get('AccountName'));

        String count = IncidentController.getEvidenceCount(incident.Id, null);
        System.assertEquals(null, count);

        Map<String, Object> jsonData = new Map<String, Object>{
            'endUser' => euAccount.Id,
            'type' => 'Vehicle Damage',
            'dateOfIncident' => System.now(),
            'depot' => depot.Id
        };
        String jsonInput = JSON.serialize(jsonData);
        Map<String, Object> result = IncidentController.createIncident(jsonInput, contact.Id, app.Id, false);
        System.assert(result != null && result.containsKey('incidentId'), 'createIncident did not return expected keys.');
        //System.assert(result.containsKey('incidentname'));

        List<Incident__c> logs = IncidentController.getIncidentLogList(app.Id, contact.Id);
        System.assertNotEquals(null, logs);

        List<Incident__c> logsByStatus = IncidentController.getIncidentLogListByStatus(testAccount.Id, 'Requested');
        System.assertNotEquals(null, logsByStatus);
        System.assert(logsByStatus.size() > 0);

        Map<String, Object> updateData = new Map<String, Object>{
            'endUser' => euAccount.Id,
            'type' => 'Vehicle Damage',
            'incidentDate' => System.now(),
            'depot' => depot.Id
        };
        String updateJson = JSON.serialize(updateData);
        String updateResult = IncidentController.updateIncidents(incident.Id, updateJson, app.Id);
        System.assertEquals('SUCCESS', updateResult);

        String contractorId = IncidentController.getContractorDetails('john.doe@test.com', 'key123');
        System.assertEquals(app.Id, contractorId);

        List<Map<String, Object>> evidences = IncidentController.getEvidenceViaIncidentId(incident.Id, 'Incident');
        System.assertEquals(null, evidences);

        List<IncidentController.FileMetadataWrapper> fileList = new List<IncidentController.FileMetadataWrapper>();
        IncidentController.FileMetadataWrapper fileMeta = new IncidentController.FileMetadataWrapper();
        fileMeta.fileLink = '';
        fileMeta.isImage = true;
        fileMeta.docId = cdl.ContentDocumentId;
        fileMeta.cdlId = cdl.Id;
        fileMeta.isDelete = true;
        fileList.add(fileMeta);
        IncidentController.deleteExistingEvidenceDoc(incident.Id, JSON.serialize(fileList));

        List<IncidentController.FileDataWP> files = new List<IncidentController.FileDataWP>();
        IncidentController.FileDataWP fileData = new IncidentController.FileDataWP();
        fileData.fileName = 'TestFile.txt';
        fileData.fileContent = EncodingUtil.base64Encode(Blob.valueOf('Hello'));
        files.add(fileData);
        IncidentController.createPostFiles(JSON.serialize(files), incident.Id);

        Test.stopTest();
    }
}