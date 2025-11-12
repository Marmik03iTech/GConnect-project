public without sharing class IncidentController {

@AuraEnabled
public static List<AggregateResult> getAssociateEndUserWithApp(String recordId){
    return [
        SELECT End_User__c, End_User__r.Name
        FROM Associate__c
        WHERE Application__c = :recordId AND End_User__c != null
        GROUP BY End_User__c, End_User__r.Name
    ];
}

@AuraEnabled
public static List<AggregateResult> getAssocDepotWithAppEndUser(String recordId, String endUserId){
    return [
        SELECT Depot__c, Depot__r.Name
        FROM Associate__c
        WHERE Application__c = :recordId AND End_User__c = :endUserId
        GROUP BY Depot__c, Depot__r.Name
    ];
}

@AuraEnabled
public static Map<String,String> getDriverAndMCdata(String recordId, String contactId){
    Map<String,String> returnMap = new Map<String,String>();
    List<Contact> con = [SELECT Id, AccountId, Account.Name  FROM Contact  WHERE Id = :contactId  LIMIT 1];
    if (con[0].AccountId != null && con[0].Account != null) {
        returnMap.put('MCAccountName', con[0].Account.Name);
        returnMap.put('MCAccountId', con[0].AccountId);
    }
    Application__c app = [SELECT Id, Client_Name__c, Gconnect_Account__r.Name, Gconnect_Account__c  FROM Application__c  WHERE Id = :recordId  LIMIT 1];
    if (app.Gconnect_Account__c != null ) {
        returnMap.put('AccountName', app.Gconnect_Account__r.Name);
        returnMap.put('AccountId', app.Gconnect_Account__c);
    }else if (app.Client_Name__c != null ) {
        returnMap.put('AccountName', app.Client_Name__c);
        returnMap.put('AccountId', null);
    }
    return returnMap;
}

@AuraEnabled
public static String getEvidenceCount(String recordId, String sectionName){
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
public static Map<String, Object> createIncident(String incidentDetailsJson, String contactId, String recordId, Boolean withDeduction){
    
    Map<String, Object> result = new Map<String, Object>();
    try {
     // Deserialize incident details
        Map<String, Object> incidentDetails = (Map<String, Object>) JSON.deserializeUntyped(incidentDetailsJson);

        // Validate contactId
        List<Contact> contactRecord = [SELECT Id, AccountId FROM Contact WHERE Id = :contactId LIMIT 1];
        if (contactRecord[0].AccountId == null) {
            result.put('error', 'Associated Account not found for the contact.');
            return result;
        }

        Id mcAccountId = contactRecord[0].AccountId;
        // Validate required fields
        if (!incidentDetails.containsKey('endUser') || !incidentDetails.containsKey('depot') ||
            incidentDetails.get('endUser') == null || incidentDetails.get('depot') == null) {
            result.put('error', 'End User and Depot are required.');
            return result;
        }
        Id endUserId = (Id) incidentDetails.get('endUser');
        Id depotId = (Id) incidentDetails.get('depot');
        List<Associate__c> associates = [
            SELECT Id, End_User__c, Depot__c, Account__c, Account__r.SC_Status__c, Application__c, Application__r.Name 
            FROM Associate__c 
            WHERE Account__r.SC_Status__c = 'Engaged' 
              AND End_User__c = :endUserId
              AND Depot__c = :depotId
              AND Application__c =: recordId
            LIMIT 1
        ];
        if (associates.isEmpty()) {
            result.put('error', 'No engaged Associate found for provided End User and Depot.');
            return result;
        }
        Associate__c associate = associates[0];
        if (associate.Account__c == null) {
            result.put('error', 'Associate is missing a linked Account.');
            return result;
        }
        // Construct Incident
        Incident__c newIncident = new Incident__c();
        newIncident.Associate__c = associate.Id;
        newIncident.Driver__c = associate.Account__c;
        newIncident.End_User__c = endUserId;
        newIncident.Depot__c = depotId;
        newIncident.Main_Contractor__c = mcAccountId;
        newIncident.Status__c = 'Requested';
        if (incidentDetails.containsKey('dateOfIncident')) {
            //String dateTimeStr = ((String) incidentDetails.get('dateOfIncident'))
            //                        .replace('T', ' ')
            //                        .replace('Z', '');
            //newIncident.Date_of_Incident__c = DateTime.valueOfGmt(dateTimeStr);
            String dateStr = (String) incidentDetails.get('dateOfIncident');
            if (dateStr != null) {
                if (dateStr.contains('T')) {
                    String dateTimeStr = dateStr.replace('T', ' ').replace('Z', '');
                    newIncident.Date_of_Incident__c = DateTime.valueOfGmt(dateTimeStr);
                } else {
                    Date d = Date.valueOf(dateStr);
                    newIncident.Date_of_Incident__c = DateTime.newInstance(d, Time.newInstance(0, 0, 0, 0));
                }
            }
        }
        if (incidentDetails.containsKey('type')) {
            newIncident.Type__c = (String) incidentDetails.get('type');
        }
        if (incidentDetails.containsKey('comment')) {
            newIncident.Comment__c = (String) incidentDetails.get('comment');
        }

        insert newIncident;

        // Return created incident info
        Incident__c insertedIncident = [SELECT Id,Name FROM Incident__c WHERE Id =: newIncident.Id LIMIT 1];
        result.put('incidentId', insertedIncident.Id);
        result.put('incidentName', insertedIncident.Name);
        return result;
    } catch (Exception ex) {
        result.put('error', 'Unexpected error: ' + ex.getMessage());
        return result;
    }
   
}

@AuraEnabled
public static List<Incident__c> getIncidentLogList(String contractorId, String contactId){
    List<Incident__c> incidentList = new List<Incident__c>();
    List<Contact> contactRecord = [SELECT Id, AccountId FROM Contact WHERE Id = :contactId LIMIT 1];
    if (contactRecord[0].AccountId == null) {
        return null;
    }
    Id mcAccountId = contactRecord[0].AccountId;
    if(mcAccountId != null){
        incidentList = [SELECT Id, Name, Driver__c, Driver__r.Name, 
                                End_User__c, End_User__r.Name,
                                Depot__c, Depot__r.Name,Associate__c,
                                Main_Contractor__c, Main_Contractor__r.Name,
                                Title__c, Date_of_Incident__c, Comment__c, 
                                Type__c, Void__c , Status__c, Accepted_Declined_Date__c, Requested_Date__c
                        FROM Incident__c WHERE Void__c = false AND Main_Contractor__c = :mcAccountId  AND Associate__r.Application__c = :contractorId
                            ORDER BY CreatedDate DESC];
    }
    return incidentList;
}

@AuraEnabled
public static List<Incident__c> getIncidentLogListByStatus(String contractorId, String status){
    List<Incident__c> incidentList = new List<Incident__c>();
    if(contractorId != null){
        incidentList = [SELECT Id, Name, Driver__c, Driver__r.Name, 
                                    End_User__c, End_User__r.Name,
                                    Depot__c, Depot__r.Name,Associate__c,
                                    Main_Contractor__c, Main_Contractor__r.Name,
                                    Title__c, Date_of_Incident__c, Comment__c, 
                                    Type__c, Requested_Date__c, Accepted_Declined_Date__c, 
                                    Status__c 
                        FROM Incident__c WHERE Driver__c = :contractorId OR Status__c = :status];
    }
    if(!incidentList.isEmpty()){
        return incidentList;
    }
    return null;
}

@AuraEnabled
public static String updateIncidents(String incidentIds, String incidentUpdateData, String applicationId) {
    try {
        Map<String, Object> dataMap = (Map<String, Object>) JSON.deserializeUntyped(incidentUpdateData);

        List<Incident__c> incidents = [
            SELECT Id, End_User__c, Depot__c, Associate__c, Date_of_Incident__c, Type__c, Comment__c, Status__c, Accepted_Declined_Date__c
            FROM Incident__c
            WHERE Id = :incidentIds
        ];

        String newType = (String)(dataMap.containsKey('type') ? dataMap.get('type') : null);
        String dateStr = (String)(dataMap.containsKey('incidentDate') ? dataMap.get('incidentDate') : null);
        Id newEndUserId = (Id)(dataMap.containsKey('endUser') ? dataMap.get('endUser') : null);
        Id newDepotId = (Id)(dataMap.containsKey('depot') ? dataMap.get('depot') : null);
        String comment = (String)(dataMap.containsKey('comment') ? dataMap.get('comment') : null);
        String status = (String)(dataMap.containsKey('status') ? dataMap.get('status') : null);
        DateTime incidentDate;
        if (dateStr != null) {
            dateStr = dateStr.replace('T', ' ').replace('Z', '');
            incidentDate = DateTime.valueOfGmt(dateStr);
        }

        Set<String> associateKeys = new Set<String>();
        for (Incident__c inc : incidents) {
            Id finalEndUser = newEndUserId != null ? newEndUserId : inc.End_User__c;
            Id finalDepot = newDepotId != null ? newDepotId : inc.Depot__c;
            if (finalEndUser != null && finalDepot != null) {
                associateKeys.add(finalEndUser + '-' + finalDepot);
            }
        }

        Map<String, Id> associateKeyToId = new Map<String, Id>();
        if (!associateKeys.isEmpty()) {
            for (Associate__c assoc : [
                SELECT Id, End_User__c, Depot__c
                FROM Associate__c
                WHERE Account__r.SC_Status__c = 'Engaged'
                AND Application__c = :applicationId
                AND End_User__c != null
                AND Depot__c != null
            ]) {
                String key = assoc.End_User__c + '-' + assoc.Depot__c;
                if (associateKeys.contains(key)) {
                    associateKeyToId.put(key, assoc.Id);
                }
            }
        }

        for (Incident__c inc : incidents) {
            inc.End_User__c = newEndUserId != null ? newEndUserId : inc.End_User__c;
            inc.Depot__c = newDepotId != null ? newDepotId : inc.Depot__c;
            inc.Date_of_Incident__c = incidentDate != null ? incidentDate : inc.Date_of_Incident__c;
            inc.Type__c = newType != null ? newType : inc.Type__c;
            inc.Comment__c = comment != null ? comment : inc.Comment__c;
            inc.Status__c = status != null ? status : inc.Status__c;
            if(status != null){
                inc.Accepted_Declined_Date__c = DateTime.now();
            }
            Id finalEndUser = inc.End_User__c;
            Id finalDepot = inc.Depot__c;
            if (finalEndUser != null && finalDepot != null) {
                String key = finalEndUser + '-' + finalDepot;
                inc.Associate__c = associateKeyToId.containsKey(key) ? associateKeyToId.get(key) : null;
            }
        }

        if (!incidents.isEmpty()) {
            update incidents;
        }

        return 'SUCCESS';
    } catch (Exception e) {
        throw new AuraHandledException('Error updating incidents: ' + e.getMessage());
    }
}


@AuraEnabled    
public static void createPostFiles(String fileData, String recordId) {
    
    List<ContentVersion> contentVersions = new List<ContentVersion>();
    List<ContentDocumentLink> documentLinks = new List<ContentDocumentLink>();
    Integer counter = 0;
    
    Incident__c incident = [Select Id, Driver__c,Driver__r.Name 
                                from Incident__c where Id =: recordId LIMIT 1];
    
    String contractorname = incident.Driver__r.Name;

    List<ContentDocumentLink> existingDocumentLinks = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :recordId];
    
    if (!existingDocumentLinks.isEmpty()) {
        counter = existingDocumentLinks.size();
    }

    List<FileDataWP> files = (List<FileDataWP>) JSON.deserialize(fileData, List<FileDataWP>.class);
    
    for (FileDataWP file : files) {
        Blob fileBlob;
        try {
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
        Application__c scApplication = [SELECT Id, Email__c, EncryptedKey__c FROM Application__c WHERE Email__c =: email AND EncryptedKey__c =: encryptedKey 
                                LIMIT 1];
        return scApplication.Id;
    } catch (QueryException e) {
        return 'NO_RECORD_FOUND';
    }
    
}

@AuraEnabled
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
            String docId = cdlData.ContentDocumentId;
            String cdlId = cdlData.Id;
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
                'isImage' => isImage,
                'docId' => docId,
                'cdlId' => cdlId
            };
            evidenceMap.add(mapItem);
        }
    }
    if(!evidenceMap.isEmpty()){
        return evidenceMap;
    }
    return null;
}

@AuraEnabled
public static void deleteExistingEvidenceDoc(String recordId, String fileList){ 
    List<FileMetadataWrapper> parsedList = 
                (List<FileMetadataWrapper>) JSON.deserialize(fileList, List<FileMetadataWrapper>.class);
    List<ContentDocumentLink> cdlRecToDeleteList = new List<ContentDocumentLink>();
    List<ContentDocument> cdRecToDeleteList = new List<ContentDocument>();
    for (FileMetadataWrapper file : parsedList) {
        if (file.isDelete == true) {
            if (String.isNotEmpty(file.cdlId)) {
                cdlRecToDeleteList.add(new ContentDocumentLink(Id = file.cdlId));
            }
            if (String.isNotEmpty(file.docId)) {
                cdRecToDeleteList.add(new ContentDocument(Id = file.docId));
            }
        }
    }
    if (!cdlRecToDeleteList.isEmpty()) {
        delete cdlRecToDeleteList;
    }
    if (!cdRecToDeleteList.isEmpty()) {
        delete cdRecToDeleteList;
    }
}

public class FileMetadataWrapper {
    @AuraEnabled public String fileLink;
    @AuraEnabled public Boolean isImage;
    @AuraEnabled public String docId;
    @AuraEnabled public String cdlId;
    @AuraEnabled public Boolean isDelete;
    
}

}