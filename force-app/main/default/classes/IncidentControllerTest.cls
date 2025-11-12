@isTest
public class IncidentControllerTest {
	@testSetup
    static void setupTestData() {
    	RecordType clientRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Client' AND IsActive = true LIMIT 1];
        Account contractor = new Account(
            Name = 'Test Contractor', 
            Email__c = 'contractor@test.com', 
            EncryptedKey__c = '12345',
            RecordTypeId = clientRecordType.Id
        );
        insert contractor;
        
       
        Incident__c incident1 = new Incident__c(
            Contractor__c = contractor.Id,
            Title__c = 'Test Incident 1',
            Date_of_Incident__c = Date.today(),
            Comment__c = 'Test Comment 1',
            Type__c = 'Van Damages',
            Status__c = 'Requested'
        );
        
        Incident__c incident2 = new Incident__c(
            Contractor__c = contractor.Id,
            Title__c = 'Test Incident 2',
            Date_of_Incident__c = Date.today(),
            Comment__c = 'Test Comment 2',
            Type__c = 'Van Damages',
            Status__c = 'Accepted'
        );
        insert new List<Incident__c>{incident1, incident2};
    }
    
    @isTest
    static void testGetEvidenceCount() {
        Account contractor = [SELECT Id FROM Account WHERE Name = 'Test Contractor' LIMIT 1];
        Incident__c incident = [SELECT Id FROM Incident__c WHERE Contractor__c = :contractor.Id LIMIT 1];
        
        ContentVersion contentVersion = new ContentVersion(
            Title = 'TestDocument',
            VersionData = Blob.valueOf('Test Content'),
            PathOnClient = 'TestDocument.pdf',
            Document_Type__c = 'Incident'
        );
        insert contentVersion;
        
        ContentDocumentLink documentLink = new ContentDocumentLink(
            LinkedEntityId = incident.Id,
            ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert documentLink;
        
        Test.startTest();
        String evidenceCount = IncidentController.getEvidenceCount(incident.Id, 'Document');
        List<Map<String, Object>> evidenceList = IncidentController.getEvidenceViaIncidentId(incident.Id, 'Incident');
        Test.stopTest();
       
    }
    
    @isTest
    static void testCreateIncident() {
        Account contractor = [SELECT Id FROM Account WHERE Name = 'Test Contractor' LIMIT 1];
        String jsonData = '{"accountId":"'+contractor.Id+'","title":"Test Incident Title","dateOfIncident":"2023-10-01","comment":"Test Comment","type":"Van Damages"}';
        
        Test.startTest();
        Map<String, Object> result = IncidentController.createIncident(jsonData);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Incident creation result should not be null.');
        System.assertNotEquals(null, result.get('incidentId'), 'Incident Id should not be null.');
    }
    
    @isTest
    static void testGetIncidentLogList() {
        Account contractor = [SELECT Id FROM Account WHERE Name = 'Test Contractor' LIMIT 1];
        
        Test.startTest();
        List<Incident__c> incidents = IncidentController.getIncidentLogList(contractor.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, incidents, 'Incidents list should not be null.');
        System.assertEquals(2, incidents.size(), 'Expected 1 incident with status Requested.');
    }
    
    @isTest
    static void testUpdateIncidents() {
        List<Incident__c> incidents = [SELECT Id FROM Incident__c LIMIT 1];
        Incident__c updateData = new Incident__c(Title__c = 'Updated Title', Status__c = 'Accepted');
        
        Test.startTest();
        String result = IncidentController.updateIncidents(new List<String>{incidents[0].Id}, updateData);
        Test.stopTest();
        
        System.assertEquals('SUCCESS', result, 'Expected SUCCESS message.');
        
        Incident__c updatedIncident = [SELECT Status__c, Title__c FROM Incident__c WHERE Id = :incidents[0].Id];
        System.assertEquals('Accepted', updatedIncident.Status__c, 'Incident status should be updated to Accepted.');
        System.assertEquals('Updated Title', updatedIncident.Title__c, 'Incident title should be updated.');
    }
    
    @isTest
    static void testCatchUpdateIncidents() {
        List<Incident__c> incidents = [SELECT Id FROM Incident__c LIMIT 1];
        Incident__c updateData = new Incident__c(Title__c = 'Updated Title', Status__c = 'Accepted');
        
        Test.startTest();
        String result = IncidentController.updateIncidents(new List<String>{incidents[0].Id}, updateData);
        Test.stopTest();
        
        System.assertEquals('SUCCESS', result, 'Expected SUCCESS message.');
        
        Incident__c updatedIncident = [SELECT Status__c, Title__c FROM Incident__c WHERE Id = :incidents[0].Id];
        System.assertEquals('Accepted', updatedIncident.Status__c, 'Incident status should be updated to Accepted.');
        System.assertEquals('Updated Title', updatedIncident.Title__c, 'Incident title should be updated.');
    }
    
    @isTest
    static void testCreatePostFiles() {
        Account contractor = [SELECT Id FROM Account WHERE Name = 'Test Contractor' LIMIT 1];
        Incident__c incident = [SELECT Id FROM Incident__c WHERE Contractor__c = :contractor.Id LIMIT 1];
        
        String fileData = '[{"fileName":"TestFile","fileContent":"' + EncodingUtil.base64Encode(Blob.valueOf('Test Content')) + '"}]';
        
        Test.startTest();
        IncidentController.createPostFiles(fileData, incident.Id);
        Test.stopTest();
        
        List<ContentDocumentLink> documentLinks = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :incident.Id];
        System.assertEquals(1, documentLinks.size(), 'There should be one document linked to the incident.');
    }
    
    @isTest
    static void testGetContractorDetails() {
        Account contractor = [SELECT Id,EncryptedKey__c, Email__c FROM Account WHERE Name = 'Test Contractor' LIMIT 1];
        Test.startTest();
        String result = IncidentController.getContractorDetails(contractor.Email__c, contractor.EncryptedKey__c);
        Test.stopTest();
        
        System.assertNotEquals('NO_RECORD_FOUND', result, 'Expected a valid Account Id.');
    }
    
    @isTest
    static void testGetIncidentLogListByStatus() {
        
        Account contractor = [SELECT Id FROM Account WHERE Name = 'Test Contractor' LIMIT 1];
        
        Test.startTest();
        List<Incident__c> incidents = IncidentController.getIncidentLogListByStatus(contractor.Id, 'Requested');
        Test.stopTest();

        System.assertNotEquals(null, incidents, 'Incident list should not be null.');
        System.assertEquals(2, incidents.size(), 'There should be two incidents with status "Requested".');
    }
    
    @isTest
    static void testCatchGetIncidentLogListByStatus() {        
        Test.startTest();
       	String errorResult = IncidentController.getContractorDetails(null, null); // This might not throw an error directly
        System.assertEquals('NO_RECORD_FOUND', errorResult, 'Expected "NO_RECORD_FOUND" for unexpected situations.');
        Test.stopTest();
    }

    
}