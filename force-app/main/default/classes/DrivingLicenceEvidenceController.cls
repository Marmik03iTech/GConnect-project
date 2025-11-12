public without sharing class DrivingLicenceEvidenceController {
    
    public String name { get; set; }
    public String birthDateStr { get; set; }
    public String expiryDateStr { get; set; }
    public String licenceNumber { get; set; }
    public String points { get; set; }
    public String docStatus { get; set; }
    public String capturedDateStr { get; set; }
    public String generatedDate { get; set; }
    public String evidenceDocument { get; set; }
    public String status { get; set; }
    
    public String dlFrontImageUrl { get; set; }
    public String dlBackImageUrl { get; set; }
    
    public DrivingLicenceEvidenceController() {
        Id accId = ApexPages.currentPage().getParameters().get('id'); // pass Account ID via URL
        
        if (accId != null) {
            
            List<Application__c> applicationList = [SELECT First_Name__c, Last_Name__c, Date_of_Birth__c, Points_on_Licence__c, 
                                                    Driving_Licence_Number__c, Driving_Licence_Expiry_Date__c, 
                                                    Type_of_licence__c, DL_Expiration__c, Gconnect_Account__c 
                                                    FROM Application__c WHERE Id = :accId];
            
            if (!applicationList.isEmpty()) {
                Application__c application = applicationList[0];
                
                Name = application.First_Name__c +' '+application.Last_Name__c ;
                licenceNumber = application.Driving_Licence_Number__c;
                evidenceDocument = application.Type_of_licence__c;
                status = application.DL_Expiration__c;
                points = application.Points_on_Licence__c;
                birthDateStr =  application.Date_of_Birth__c != null ? application.Date_of_Birth__c.format() : null;
                expiryDateStr = application.Driving_Licence_Expiry_Date__c != null ? application.Driving_Licence_Expiry_Date__c.format() : null;
                
                if(application.Gconnect_Account__c != null ){
                    // Fetch application data
                    Account  acc = [
                        SELECT First_Name__c, Last_Name__c, Date_of_Birth__c, Points_on_Licence__c, 
                        Driving_Licence_Number__c, Driving_Licence_Expiry_Date__c, 
                        Type_of_licence__c, DL_Expiration__c 
                        FROM Account  WHERE Id = :application.Gconnect_Account__c LIMIT 1
                    ];
                    
                    Name = acc.First_Name__c +' '+acc.Last_Name__c ;
                    licenceNumber = acc.Driving_Licence_Number__c;
                    evidenceDocument = acc.Type_of_licence__c;
                    status = acc.DL_Expiration__c;
                    points = acc.Points_on_Licence__c;
                    birthDateStr =  acc.Date_of_Birth__c != null ? acc.Date_of_Birth__c.format() : null;
                    expiryDateStr = acc.Driving_Licence_Expiry_Date__c != null ? acc.Driving_Licence_Expiry_Date__c.format() : null;
                    accId = acc.Id;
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
                    String title = version.Title != null ? version.Title : '';
                    
                    if (title.contains('DL')) {
                        if (title.contains('Front')) {
                            dlFrontImageUrl = '/sfc/servlet.shepherd/version/download/' + version.Id;
                        } else if (title.contains('Back')) {
                            dlBackImageUrl = '/sfc/servlet.shepherd/version/download/' + version.Id;
                        }
                        capturedDateStr = version.CreatedDate.format('dd-MM-yyyy');
                    }
                }
                
            }
        }
        
        generatedDate = System.now().format('yyyy-MM-dd HH:mm:ss');
    }
}