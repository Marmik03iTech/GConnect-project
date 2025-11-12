global with sharing class clientVatOnlyInvoiceBatch implements Database.Batchable<sObject>,Database.stateful  { 
	
    List<Account> accList = new List<Account>();
    public Date fromDate { get; set; }
    public Date toDate { get; set; }
    
   	global clientVatOnlyInvoiceBatch() {
        // Nothing needed here
    }
    
    
    global clientVatOnlyInvoiceBatch(List<Account> acc, Date selectedFromDate, Date selectedToDate) {
        
        
        accList = acc;
        this.fromDate = selectedFromDate; 
        this.toDate = selectedToDate; 
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
     
        
      Set<Id> accIdSet = new Set<Id>();
        for(Account accobjId : accList){
            accIdSet.add(accobjId.Id);
        }  
        return Database.getQueryLocator([
                                SELECT Id, Name, Email__c, Main_Contractor__r.Name, Main_Contractor__c, Main_Contractor__r.Email__c
                                FROM Account 
                                WHERE Id IN :accIdSet AND Main_Contractor__c != null
                            ]);  
    }
    
    global void execute(Database.BatchableContext BC, List<Account> accList) {		
        
        
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        Map<String,Blob> blobIdMap = new Map<String,Blob>();
        
        
        for( Account accObj: accList){
            Blob reportPdf = createAndSendReport(accObj.Id, accObj.Name, accObj.Email__c, 
                                accObj.Main_Contractor__c, accObj.Main_Contractor__r.Name, accObj.Main_Contractor__r.Email__c, 
                                fromDate, toDate  );
            blobIdMap.put(accObj.Id, reportPdf);
            
            
        }
        
        for(Account accObj: accList){
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        	//mail.setToAddresses(new String[] {'sri@aedon.co'});
        	//mail.setToAddresses(new String[] {'robbie@generate-fs.co.uk'});
            mail.setToAddresses(new String[] {accObj.Main_Contractor__r.Email__c, 'marmik.kansara@itechcloudsolution.com'});
        	mail.setSubject('Important: VAT only Invoice PDF');
        	mail.setPlainTextBody('Please find attached your Invoice Summary.');
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName('VATonlyInvoice.pdf');
            efa.setBody(blobIdMap.get(accObj.Id));
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] { efa });
            mail.setSaveAsActivity(false);
            emails.add(mail);
            
        }
        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
        
    }
    
    global void finish(Database.BatchableContext BC) {
     
    }
    
    global static Blob createAndSendReport(Id accountId,String accountName, String clientEmail, 
											Id mainContractorId , String mainContractorName, String mainContractorEmail,
                                          		Date fromDate, Date toDate) 
    {
            PageReference reportPage;
        	Blob reportPdf;
        	reportPage =  Page.ClientVatOnlyInvoicePDF;
         	reportPage.getParameters().put('id', accountId);
            if(fromDate!= null){
                reportPage.getParameters().put('fromdate', fromDate.format());
            }else{
                reportPage.getParameters().put('fromdate', '');
            }
        	if(toDate!= null){
                reportPage.getParameters().put('todate', toDate.format());
            }else{
                reportPage.getParameters().put('todate', '');
            }
        	
            try {
                
                reportPdf = reportPage.getContentAsPDF();
            }
            catch (Exception e) {
                reportPdf = Blob.valueOf(e.getMessage());
            }
        return reportPdf;
    }
}