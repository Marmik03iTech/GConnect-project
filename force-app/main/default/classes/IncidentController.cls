public without sharing class IncidentController {
    
    @AuraEnabled
    Public static String getEvidenceCount(String recordId, String sectionName){
        try {
            if(recordId != null && sectionName != null){
                List<ContentDocumentLink> documentList = [SELECT Id, ContentDocument.LatestPublishedVersion.Document_Type__c, ContentDocument.Title 
                                                            FROM ContentDocumentLink 
                                                            WHERE LinkedEntityId = :recordId 
                                                            AND ContentDocument.LatestPublishedVersion.Document_Type__c = :sectionName];
                if(documentList.size()>0){
                    return String.valueOf(documentList.size());
                }
            }
        }catch (Exception e) {
            System.debug('Error in getEvidenceCount: ' + e.getMessage());
        }
        return null;
    }
    
    
    @AuraEnabled
    public static Map<String, Object> createIncident(String incidentDetailsJson){
        
        Map<String, Object> incidentDetails = (Map<String, Object>) JSON.deserializeUntyped(incidentDetailsJson);
        
        Incident__c newIncident = new Incident__c();
        
        if (incidentDetails.containsKey('accountId')) {
            newIncident.Contractor__c = (String) incidentDetails.get('accountId');
        }
        if (incidentDetails.containsKey('title')) {
            newIncident.Title__c = (String) incidentDetails.get('title');
        }
       
       if (incidentDetails.containsKey('dateOfIncident')) {
            newIncident.Date_of_Incident__c = Date.valueOf((String) incidentDetails.get('dateOfIncident'));
        }
        if (incidentDetails.containsKey('comment')) {
            newIncident.Comment__c = (String) incidentDetails.get('comment');
        }
        if (incidentDetails.containsKey('type')) {
            newIncident.Type__c = (String) incidentDetails.get('type');
        }

        newIncident.Status__c = 'Requested';

        insert newIncident;

        Incident__c insertedIncident = [Select Id,Name,Contractor__c,Contractor__r.Name from Incident__c where Id =: newIncident.Id LIMIT 1];
        Map<String, Object> result = new Map<String, Object>();
        result.put('incidentId', insertedIncident.Id);
        result.put('incidentname', insertedIncident.Name);
    
        return result; 
    }
    
    @AuraEnabled
    public static List<Incident__c> getIncidentLogList(String contractorId){
        List<Incident__c> incidentList = new List<Incident__c>();
        if(contractorId != null){
            incidentList = [SELECT Id, Name, Contractor__c, Contractor__r.Name, Title__c, Date_of_Incident__c, Comment__c, Type__c, Requested_Date__c, Accepted_Date__c, Status__c, Void__c 
                            FROM Incident__c WHERE Void__c = false AND Contractor__c = :contractorId];
        }
        if(!incidentList.isEmpty()){
            return incidentList;
        }
        return null;
    }
    
    @AuraEnabled
    public static List<Incident__c> getIncidentLogListByStatus(String contractorId, String status){
        List<Incident__c> incidentList = new List<Incident__c>();
        if(contractorId != null){
            incidentList = [SELECT Id, Name, Contractor__c, Contractor__r.Name, Title__c, Date_of_Incident__c, Comment__c, Type__c, Requested_Date__c, Accepted_Date__c, Status__c 
                            FROM Incident__c WHERE Contractor__c = :contractorId OR Status__c = :status];
        }
        if(!incidentList.isEmpty()){
            return incidentList;
        }
        return null;
    }
    
    @AuraEnabled
    public static String updateIncidents(List<String> incidentIds, Incident__c incidentUpdateData) {
        try {
            List<Incident__c> incidents = [SELECT Id, Status__c, Name, Title__c, Type__c, Requested_Date__c, Accepted_Date__c, Comment__c FROM Incident__c WHERE Id IN :incidentIds];
    
            for (Incident__c incident : incidents) {
                if (incidentUpdateData != null) {
                    incident.Title__c = incidentUpdateData.Title__c;
                    incident.Type__c = incidentUpdateData.Type__c;
                    incident.Requested_Date__c = incidentUpdateData.Requested_Date__c;
                    incident.Accepted_Date__c = incidentUpdateData.Accepted_Date__c;
                    incident.Comment__c = incidentUpdateData.Comment__c;
                    incident.Status__c = incidentUpdateData.Status__c; 
                    incident.Date_of_Incident__c = incidentUpdateData.Date_of_Incident__c;
                    if(incidentUpdateData.Void__c != null){
                        incident.Void__c = incidentUpdateData.Void__c;
                    }
                } 
                
                
            }
    
            if (!incidents.isEmpty()) {
                update incidents;
            }
    
            return 'SUCCESS';
        } catch (Exception e) {
            throw new AuraHandledException('Error updating the incidents: ' + e.getMessage());
        }
    }
    
    @AuraEnabled	
    public static void createPostFiles(String fileData, String recordId) {
        
        List<ContentVersion> contentVersions = new List<ContentVersion>();
        List<ContentDocumentLink> documentLinks = new List<ContentDocumentLink>();
        Integer counter = 0;
        
        Incident__c incident = [Select Id, Contractor__c,Contractor__r.Name from Incident__c where Id =: recordId LIMIT 1];
        
        String contractorname = incident.Contractor__r.Name;

        List<ContentDocumentLink> existingDocumentLinks = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :recordId];
        
        if (!existingDocumentLinks.isEmpty()) {
            counter = existingDocumentLinks.size();
        }

        List<FileDataWP> files = (List<FileDataWP>) JSON.deserialize(fileData, List<FileDataWP>.class);
        
        for (FileDataWP file : files) {
            Blob fileBlob;
            try {
                System.debug('Error decoding file content: ' + file.fileContent);
                fileBlob = EncodingUtil.base64Decode(file.fileContent);
            } catch (Exception e) {
                System.debug('Error decoding file content: ' + e.getMessage());
                continue;
            }

            if (fileBlob != null) {
                String uniqueFileName = contractorName + ' Incident ' + 
                    (counter < 10 ? '00' + String.valueOf(counter) : 
                     (counter < 100 ? '0' + String.valueOf(counter) : String.valueOf(counter))) + file.fileName;
                
                ContentVersion contentVersion = new ContentVersion();
                contentVersion.Title = uniqueFileName; 
                contentVersion.VersionData = fileBlob;
                contentVersion.PathOnClient = uniqueFileName;  
                contentVersion.OwnerId = UserInfo.getUserId();  
                contentVersions.add(contentVersion);
                counter++;
            }
        }
        
 
        if (!contentVersions.isEmpty()) {
            insert contentVersions;
        }
        
        Set<Id> contentDocumentIds = new Set<Id>();
        if (!contentVersions.isEmpty()) {
            for (ContentVersion cv : [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :contentVersions]) {
                contentDocumentIds.add(cv.ContentDocumentId);
            }
        }

        for (Id contentDocumentId : contentDocumentIds) {
            ContentDocumentLink documentLink = new ContentDocumentLink();
            documentLink.ContentDocumentId = contentDocumentId;
            documentLink.LinkedEntityId = recordId;
            documentLink.ShareType = 'V';
            documentLink.Visibility = 'AllUsers'; 
            documentLinks.add(documentLink);
        }

        if (!documentLinks.isEmpty()) {
            insert documentLinks;
        }
    }
    
    public class FileDataWP {
        public String fileName;
        public String fileContent;
    }
    
    @AuraEnabled
    public static String getContractorDetails(String email , String encryptedKey){
        
        try {
            Account scAccount = [SELECT Id, Email__c, EncryptedKey__c FROM Account WHERE Email__c =: email AND EncryptedKey__c =: encryptedKey 
                                 LIMIT 1];
            return scAccount.Id;
        } catch (QueryException e) {
            return 'NO_RECORD_FOUND';
        }
        
    }
    
    @AuraEnabled(Cacheable=true)
    public static List<Map<String, Object>> getEvidenceViaIncidentId(String incidentId, String docType){
        List<String> evidenceList = new List<String>();
        List<Map<String, Object>> evidenceMap = new List<Map<String, Object>>();
        List<ContentDocumentLink> docList = [SELECT Id, LinkedEntityId, ContentDocumentId, ContentDocument.LatestPublishedVersionId,
                                                 ContentDocument.LatestPublishedVersion.Document_Type__c, ContentDocument.FileType,
                                                 ContentDocument.LatestPublishedVersion.VersionDataUrl,
                                             	 ContentDocument.LatestPublishedVersion.VersionData,
                                                 ContentDocument.Title 
                                             FROM ContentDocumentLink 
                                             WHERE LinkedEntityId =:incidentId
                                             AND ContentDocument.LatestPublishedVersion.Document_Type__c =:docType];
        
        if(!docList.isEmpty()){
            for(ContentDocumentLink cdlData:docList){

                String imageURL = cdlData.ContentDocument.LatestPublishedVersion.VersionDataUrl;
                Boolean isImage;
                if(cdlData.ContentDocument.FileType == 'JPEG' ||
                cdlData.ContentDocument.FileType == 'JPG' ||
                cdlData.ContentDocument.FileType == 'PNG' ){
                    isImage = true;
                }else{
                    isImage = false;
                }

            	evidenceList.add(imageURL);

                Map<String, Object> mapItem = new Map<String, Object>{
                    'fileLink' => imageURL,
                    'isImage' => isImage
                };
                evidenceMap.add(mapItem);
        	}
        }
        if(!evidenceMap.isEmpty()){
            return evidenceMap;
        }
        return null;
    }
}