public without sharing class ImageUploaderController {
    
    // Method for create the ContentVersion Record of Captured Images \
    @AuraEnabled
    public static void saveCapturedImages(String recordId, List<String> imageDataList) {
        List<ContentVersion> contentVersionList = new List<ContentVersion>();
		
        for (String imageData : imageDataList) {
            String base64EncodedData = imageData.substring(imageData.indexOf(',') + 1);
            Blob imageBlob = EncodingUtil.base64Decode(base64EncodedData);
            
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = 'Captured Image';
            contentVersion.PathOnClient = 'CapturedImage.png';
            contentVersion.VersionData = imageBlob;
            contentVersion.FirstPublishLocationId = recordId;
            contentVersionList.add(contentVersion);
        }
        if(!contentVersionList.isEmpty()){
            insertContentVersionList(contentVersionList,recordId);
        }
    
    }
    
    
    // Method for create the ContentVersion Record for uploded files 
    @AuraEnabled
    public static void saveUplodededFiles(String parentId, String fileName, 
                                          String base64Data, String contentType)
    {
        List<ContentVersion> contentVersionList = new List<ContentVersion>();
		
        Blob fileBlob = EncodingUtil.base64Decode(base64Data);
        if (fileBlob != null) {
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = fileName; 
            contentVersion.VersionData = fileBlob;
            contentVersion.PathOnClient = fileName+'.'+contentType; 
            contentVersionList.add(contentVersion);
        }
        if(!contentVersionList.isEmpty()){
            insertContentVersionList(contentVersionList,parentId);
        }
    
    }
    
    
 	// Method for create the ContentVersion Record for Profile Photo 
    @AuraEnabled
    public static void saveProfilePhoto(String recordId, String base64Data, String contentType) {
        List<ContentVersion> contentVersionList = new List<ContentVersion>();
        List<Account> accDetails = [SELECT Id, Name FROM Account WHERE Id =:recordId LIMIT 1 ];
        Blob fileBlob = EncodingUtil.base64Decode(base64Data);
        if (fileBlob != null) {
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = accDetails[0].Name+'_Profile_Photo'; 
            contentVersion.VersionData = fileBlob;
            contentVersion.PathOnClient = accDetails[0].Name+'_Profile_Photo.'+ contentType; 
            contentVersion.Is_Profile_Pic__c = true;
            contentVersionList.add(contentVersion);
        }
        if(!contentVersionList.isEmpty()){
            insertContentVersionList(contentVersionList,recordId);
        }
    
    }
    
    
    // Insert ContentVersion Records and based on that get the CDI and create the CDL data
    public static void insertContentVersionList(List<ContentVersion> contentVersionList , String recordId){
        
        List<ContentVersion> insertedContentVersionList = new List<ContentVersion>();
        List<String> errorMessages = new List<String>();
        Set<Id> contentDocIdSet = new Set<Id>();
        if(!contentVersionList.isEmpty()){
            Database.SaveResult[] saveResults = Database.insert(contentVersionList, false);
            
            for (Integer i = 0; i < saveResults.size(); i++) {
                if (saveResults[i].isSuccess()) {
                    insertedContentVersionList.add(contentVersionList[i]);
                    System.debug('Successfully inserted ContentVersion with ID: ' + saveResults[i].getId());
                } else {
                    System.debug('Failed to insert ContentVersion.');
                }
        	}
        }
        if(!insertedContentVersionList.isEmpty()){
            contentDocIdSet = getContentDocumentIds(insertedContentVersionList);
        }
        if(!contentDocIdSet.isEmpty()){
            createContentDocumentLinkRecords(contentDocIdSet, recordId);
        }
    }
    
    
    //Get the newly created ContentDocumentId records
    public static Set<Id> getContentDocumentIds(List<ContentVersion> insertedContentVersionList){
        Set<Id> newSetContentDocIds = new Set<Id>();
        Set<Id> setInsertedCV = new Set<Id>();
        List<ContentVersion> insertedCVList = new List<ContentVersion>();
        if(!insertedContentVersionList.isEmpty()){
            for (ContentVersion cvRec : insertedContentVersionList) {
                setInsertedCV.add(cvRec.Id);
            }
            if(!setInsertedCV.isEmpty()){
                insertedCVList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :setInsertedCV];
                if(!insertedCVList.isEmpty()){
                    for(ContentVersion cv: insertedCVList){
                        newSetContentDocIds.add(cv.ContentDocumentId);
                    }
                }
            }
        }
        return newSetContentDocIds;
    }
    
    //Create ContentDocumentLink Records
    public static void createContentDocumentLinkRecords(Set<Id> setContentDocumentIds, String recordId){
        List<ContentDocumentLink> contentDocumentLinkList = new List<ContentDocumentLink>();
        
        List<ContentDocumentLink> existingLinks = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :recordId AND ContentDocumentId IN :setContentDocumentIds];
        Set<Id> existingContentDocumentIds = new Set<Id>();
        for (ContentDocumentLink cdl : existingLinks) {
            existingContentDocumentIds.add(cdl.ContentDocumentId);
        }
        
        
		if(!setContentDocumentIds.isEmpty()){
 			for (Id contentDocumentId : setContentDocumentIds) {
                if (!existingContentDocumentIds.contains(contentDocumentId)) {
                    ContentDocumentLink cDocRec = new ContentDocumentLink();
                    cDocRec.ContentDocumentId = contentDocumentId;
                    cDocRec.LinkedEntityId = recordId;
                    cDocRec.ShareType = 'V';
                    cDocRec.Visibility = 'AllUsers';
                    contentDocumentLinkList.add(cDocRec);
                }
            }
            if (!contentDocumentLinkList.isEmpty()) {
                insert contentDocumentLinkList;
            }           
        }
    }
    
}