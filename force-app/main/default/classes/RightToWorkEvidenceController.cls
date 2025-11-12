public without sharing class RightToWorkEvidenceController {
    
    public String name { get; set; }
    public String birthDateStr { get; set; }
    public String expiryDateStr { get; set; }
    public String docStatus { get; set; }
    public String generatedDate { get; set; }
    public String capturedDateStr { get; set; }
    
    public String passportFrontImageUrl { get; set; }
    public String AccessCode { get; set; }
    public String biometricEvidence { get; set; }
    
    public RightToWorkEvidenceController() {
        Id accId = ApexPages.currentPage().getParameters().get('id'); 
        
        if (accId != null) {
            
            List<Application__c> applicationList = [SELECT First_Name__c, Last_Name__c, Date_of_Birth__c, RTW_Expiry_Date__c, 
                                                    Citizenship_Immigration_status__c , Gconnect_Account__c ,Access_Code__c,Biometric_Evidence__c
                                                    FROM Application__c WHERE Id = :accId];
            
            if (!applicationList.isEmpty()) {
                Application__c application = applicationList[0];
                
                Name = application.First_Name__c +' '+application.Last_Name__c ;
                birthDateStr = application.Date_of_Birth__c != null ? application.Date_of_Birth__c.format() : null;
                expiryDateStr = application.RTW_Expiry_Date__c != null ? application.RTW_Expiry_Date__c.format() : null;
                docStatus = application.Citizenship_Immigration_status__c;
                AccessCode = application.Access_Code__c;
                biometricEvidence = application.Biometric_Evidence__c;
                
                if(application.Gconnect_Account__c != null ){ 
                    // Fetch application data
                    Account  acc = [
                        SELECT First_Name__c, Last_Name__c, Date_of_Birth__c, RTW_Expiry_Date__c, 
                        Citizenship_Immigration_status__c ,Access_Code__c,Biometric_Evidence__c
                        FROM Account  WHERE Id = :application.Gconnect_Account__c LIMIT 1
                    ];
                    
                    Name = acc.First_Name__c +' '+acc.Last_Name__c ;
                    birthDateStr = acc.Date_of_Birth__c != null ? acc.Date_of_Birth__c.format() : null;
                    expiryDateStr = acc.RTW_Expiry_Date__c != null ? acc.RTW_Expiry_Date__c.format() : null;
                    docStatus = acc.Citizenship_Immigration_status__c;
                    accId = acc.Id;
                    AccessCode = acc.Access_Code__c;
                     biometricEvidence = acc.Biometric_Evidence__c;
                   
                }
                
            }
            
            List<ContentDocumentLink> links = [
                SELECT ContentDocumentId
                FROM ContentDocumentLink 
                WHERE LinkedEntityId = :accId
            ];
            
            Set<Id> docIds = new Set<Id>();
            for (ContentDocumentLink link : links) {
                docIds.add(link.ContentDocumentId);
            }
            
            if (!docIds.isEmpty()) {
                List<ContentVersion> versions = [
                    SELECT Id, Title, CreatedDate 
                    FROM ContentVersion 
                    WHERE ContentDocumentId IN :docIds 
                    ORDER BY CreatedDate 
                ];
                
                for (ContentVersion version : versions) {
                    String title = version.Title != null ? version.Title: '';
                    
                    if (!title.contains('DL') && (title.contains('Front'))) {
                        passportFrontImageUrl = '/sfc/servlet.shepherd/version/download/' + version.Id;
                        capturedDateStr = version.CreatedDate.format('dd-MM-yyyy');
                        
                    }
                }
            }
        }
        
        generatedDate = System.now().format('yyyy-MM-dd HH:mm:ss');
    }
}