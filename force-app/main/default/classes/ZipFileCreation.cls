public class ZipFileCreation {
	@AuraEnabled
    public static List<Id> getDocIdviaRecordId(String recordId){
        List<Id> contentDocIdSet = new List<Id>();
        List<Id> contentVersionIdList = new List<Id>();
        
        for(ContentDocumentLink cdl:[SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :recordId]){
            contentDocIdSet.add(cdl.ContentDocumentId);
        }
        return contentDocIdSet;
            
    }
}