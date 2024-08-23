global class InvoicesBatch implements Database.Batchable<SObject>, Database.Stateful {
    private Set<Id> invoiceIds;
    public String invoiceType {get;set;}
    
    public InvoicesBatch(Set<Id> invoiceIds,String invoiceType) {
        this.invoiceIds = invoiceIds;
        this.invoiceType = invoiceType;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query;
        if(invoiceIds.size() > 0){
             query = 'SELECT Id, Name,Pay_Sheet__r.Time_Period__r.Name,aedCn7__Client_Account_Lookup__r.Email__c,Pay_Sheet__r.Pay_Date__c,Pay_Sheet__r.Net_Remittance_Amount__c,aedCn7__CL_Account__r.Address_Line_1__c,aedCn7__CL_Account__r.Town__c,aedCn7__CL_Account__r.Postcode__c,aedCn7__CL_Account__r.Phone,Pay_Sheet__c, aedCn7__CL_Email_Sent__c, aedCn7__Client_Account_Lookup__c FROM aedCn7__Client_Sales_Invoice_Header__c WHERE Id IN :invoiceIds';
        }else {
             query = 'SELECT Id, Name,Pay_Sheet__r.Time_Period__r.Name,aedCn7__Client_Account_Lookup__r.Email__c,Pay_Sheet__r.Pay_Date__c,Pay_Sheet__r.Net_Remittance_Amount__c,aedCn7__CL_Account__r.Address_Line_1__c,aedCn7__CL_Account__r.Town__c,aedCn7__CL_Account__r.Postcode__c,aedCn7__CL_Account__r.Phone,Pay_Sheet__c, aedCn7__CL_Email_Sent__c, aedCn7__Client_Account_Lookup__c FROM aedCn7__Client_Sales_Invoice_Header__c';
        }
        
        return Database.getQueryLocator(query);
    } 

    global void execute(Database.BatchableContext BC, List<aedCn7__Client_Sales_Invoice_Header__c> scope) {

        List<aedCn7__Client_Sales_Invoice_Header__c> invoicesToUpdate = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        
        for (aedCn7__Client_Sales_Invoice_Header__c invoice : scope) {
            sendReport(invoice.Id, invoiceType, invoice.aedCn7__Client_Account_Lookup__r.Email__c, invoice.aedCn7__Client_Account_Lookup__c);
            if (invoiceType == 'Draft') {
                invoice.aedCn7__CL_Email_Sent__c = true;
                invoicesToUpdate.add(invoice);
            }
        }
        
        if (!invoicesToUpdate.isEmpty()) {
            update invoicesToUpdate;
        }
    }

    global void finish(Database.BatchableContext BC) {
        // Post-processing (if any)
    }
    
    // Action method for the [Send Account Summary] button
    public static void sendReport(Id invoiceID,String invoiceType, String email, Id clientAccountId) {

        // Create email
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        //message.setToAddresses(new String[]{email});
        message.setToAddresses(new String[] {'jason@generate-fs.co.uk'});
        message.setCcAddresses(new String[] {'pay@generateconnect.co.uk'});
        message.setSubject('Invoices');
        message.setHtmlBody('');
        
        // Create PDF
         String vfPageName;
        PageReference reportPage;
        if (invoiceType  == 'Actual') {
             reportPage =  Page.InvoicesPDF;
        } else {
             reportPage =  Page.InvoicesDraftPDF;
        }
        
        //PageReference reportPage = PageReference.forName(vfPageName);
       // PageReference reportPage =  Page.InvoicesPDF;
        reportPage.getParameters().put('id', invoiceID);
        Blob reportPdf;
        try {
            reportPdf = reportPage.getContentAsPDF();
        }
        catch (Exception e) {
            reportPdf = Blob.valueOf(e.getMessage());
        }
        
        // Attach PDF to email and send
        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setContentType('application/pdf');
        if (invoiceType  == 'Actual') {
             attachment.setFileName('Remittance Invoice'+ '.pdf');
        } else {
             attachment.setFileName('Remittance Draft Invoice'+ '.pdf');
        }
        attachment.setInline(false);
        attachment.setBody(reportPdf);
        message.setFileAttachments(new Messaging.EmailFileAttachment[]{ attachment });
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{ message });
        
        // Attach PDF with client account
        if (invoiceType  == 'Actual') {
            ContentVersion conVer = NEW ContentVersion();
            conVer.ContentLocation = 'S';
            conVer.PathOnClient = 'Remittance Invoice'+'.pdf'; 
            conVer.Title = 'Remittance Invoice'+'.pdf'; 
            conVer.VersionData = reportPdf;
            INSERT conVer;  
            
            Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].ContentDocumentId;
            
            ContentDocumentLink conDocLink = NEW ContentDocumentLink();
            conDocLink.LinkedEntityId = clientAccountId;
            conDocLink.ContentDocumentId = conDoc; 
            conDocLink.shareType = 'V';
            INSERT conDocLink;
        }
    }
}