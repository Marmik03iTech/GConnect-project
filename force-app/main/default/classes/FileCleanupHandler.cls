/*---->Anonymous Apex
List<String> nameList = new List<String>{'APP-00181', 'IR00316'};
FileCleanupHandler.deleteFilesByNameList(nameList);*/
      

public with sharing class FileCleanupHandler {

    /* Way to Call ---------------------
    List<String> nameList = new List<String>{'APP-03276', 'IR00316', 'DED-00082'};
	FileCleanupHandler.deleteFilesByNameList(nameList);*/
    public static String deleteFilesByNameList(List<String> nameList) {
        try {
            Set<Id> recordIds = new Set<Id>();
            List<String> applicationNames = new List<String>();
            List<String> incidentNames = new List<String>();
            List<String> deductionNames = new List<String>();
          
            for (String name : nameList) {
                if (name.startsWithIgnoreCase('APP-')) {
                    applicationNames.add(name);
                } else if (name.startsWithIgnoreCase('IR')) {
                    incidentNames.add(name);
                } else if (name.startsWithIgnoreCase('DED-')) {
                    deductionNames.add(name);
                }
            }

            if (!applicationNames.isEmpty()) {
                for (Application__c app : [
                    SELECT Id FROM Application__c WHERE Name IN :applicationNames
                ]) {
                    recordIds.add(app.Id);
                }
            }

            if (!incidentNames.isEmpty()) {
                for (Incident__c incident : [
                    SELECT Id FROM Incident__c WHERE Name IN :incidentNames
                ]) {
                    recordIds.add(incident.Id);
                }
            }
            
            if (!deductionNames.isEmpty()) {
                for (Deduction__c deduction : [
                    SELECT Id FROM Deduction__c WHERE Name IN :deductionNames
                ]) {
                    recordIds.add(deduction.Id);
                }
            }

            if (recordIds.isEmpty()) {
                return 'No matching records found for provided names.';
            }

            List<ContentDocumentLink> linksToDelete = [
                SELECT Id, ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId IN :recordIds
                //AND ContentDocument.LatestPublishedVersion.Document_Type__c IN ('GConnect RTW', 'GConnect DL')
            ];

            Set<Id> docIds = new Set<Id>();
            for (ContentDocumentLink link : linksToDelete) {
                docIds.add(link.ContentDocumentId);
            }
            delete linksToDelete;

            if (!docIds.isEmpty()) {
                List<ContentDocument> docs = [SELECT Id FROM ContentDocument WHERE Id IN :docIds];
                delete docs;
            }
			System.debug('Files deleted successfully for given Application names.');
            return 'Files deleted successfully.';

        } catch (Exception ex) {
            throw new AuraHandledException('Error during deletion: ' + ex.getMessage());
        }
    }
    
    /* Way to Call ---------------------
	FileCleanupHandler.deleteDeductionFiles();*/
    public static String deleteDeductionFiles() {
        try {
            List<ContentDocumentLink> linksToDelete = [
                SELECT Id, ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId IN (SELECT Id FROM Deduction__c)
            ];

            Set<Id> docIds = new Set<Id>();
            for (ContentDocumentLink link : linksToDelete) {
                docIds.add(link.ContentDocumentId);
            }
            delete linksToDelete;

            if (!docIds.isEmpty()) {
                List<ContentDocument> docs = [SELECT Id FROM ContentDocument WHERE Id IN :docIds];
                delete docs;
            }
			System.debug('Files deleted successfully for Deductions.');
            return 'Files deleted successfully.';

        } catch (Exception ex) {
            throw new AuraHandledException('Error during deletion: ' + ex.getMessage());
        }
    }
    
    /* Way to Call ---------------------
	FileCleanupHandler.deleteIncidentFiles();*/
    public static String deleteIncidentFiles() {
        try {
            List<ContentDocumentLink> linksToDelete = [
                SELECT Id, ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId IN (SELECT Id FROM Incident__c)
            ];

            Set<Id> docIds = new Set<Id>();
            for (ContentDocumentLink link : linksToDelete) {
                docIds.add(link.ContentDocumentId);
            }
            delete linksToDelete;

            if (!docIds.isEmpty()) {
                List<ContentDocument> docs = [SELECT Id FROM ContentDocument WHERE Id IN :docIds];
                delete docs;
            }
			System.debug('Files deleted successfully for Incidents.');
            return 'Files deleted successfully.';

        } catch (Exception ex) {
            throw new AuraHandledException('Error during deletion: ' + ex.getMessage());
        }
    }
    
}