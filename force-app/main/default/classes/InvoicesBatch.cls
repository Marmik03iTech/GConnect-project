global class InvoicesBatch implements Database.Batchable<SObject>, Database.Stateful {

    private Set<Id> invoiceIds;
    public String invoiceType { get; set; }

    // Constructor to initialize invoice Ids and type
    global InvoicesBatch(Set<Id> invoiceIds, String invoiceType) {
        this.invoiceIds = invoiceIds;
        this.invoiceType = invoiceType;
    }

    // Start method returns the query locator for the batch
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query;

        if (invoiceIds.size() > 0) {
            // Query only selected invoices
            query = 'SELECT Id, Name, aedCn7__CL_Analysis_1__r.Name, ' +
                    'Pay_Sheet__r.Time_Period__r.aed0n7__Display_Label_UI__c, ' +
                    'Pay_Sheet__r.Client_Account__r.Name, ' +
                    'Pay_Sheet__r.Client_Account__r.Main_Contractor_Name__c, ' +
                    'Pay_Sheet__r.Client_Account__r.Depot_Name__c, ' +
                    'Pay_Sheet__r.Time_Period__r.Name, ' +
                    'aedCn7__Client_Account_Lookup__r.Email__c, ' +
                    'Pay_Sheet__r.Pay_Date__c, ' +
                    'Pay_Sheet__r.Net_Remittance_Amount__c, ' +
                    'aedCn7__CL_Account__r.Address_Line_1__c, ' +
                    'aedCn7__CL_Account__r.Town__c, ' +
                    'aedCn7__CL_Account__r.Postcode__c, ' +
                    'aedCn7__CL_Account__r.Phone, ' +
                    'Pay_Sheet__c, aedCn7__CL_Email_Sent__c, ' +
                    'aedCn7__Client_Account_Lookup__c ' +
                    'FROM aedCn7__Client_Sales_Invoice_Header__c ' +
                    'WHERE Id IN :invoiceIds';
        } else {
            // Query all invoices up to 40,000 records
            query = 'SELECT Id, Name, aedCn7__CL_Analysis_1__r.Name, ' +
                    'Pay_Sheet__r.Time_Period__r.aed0n7__Display_Label_UI__c, ' +
                    'Pay_Sheet__r.Client_Account__r.Name, ' +
                    'Pay_Sheet__r.Client_Account__r.Main_Contractor_Name__c, ' +
                    'Pay_Sheet__r.Client_Account__r.Depot_Name__c, ' +
                    'Pay_Sheet__r.Time_Period__r.Name, ' +
                    'aedCn7__Client_Account_Lookup__r.Email__c, ' +
                    'Pay_Sheet__r.Pay_Date__c, ' +
                    'Pay_Sheet__r.Net_Remittance_Amount__c, ' +
                    'aedCn7__CL_Account__r.Address_Line_1__c, ' +
                    'aedCn7__CL_Account__r.Town__c, ' +
                    'aedCn7__CL_Account__r.Postcode__c, ' +
                    'aedCn7__CL_Account__r.Phone, ' +
                    'Pay_Sheet__c, aedCn7__CL_Email_Sent__c, ' +
                    'aedCn7__Client_Account_Lookup__c ' +
                    'FROM aedCn7__Client_Sales_Invoice_Header__c ' +
                    'LIMIT 40000';
        }

        return Database.getQueryLocator(query);
    } 

    // Execute method processes each batch of invoices
    global void execute(Database.BatchableContext BC, List<aedCn7__Client_Sales_Invoice_Header__c> scope) {

        List<aedCn7__Client_Sales_Invoice_Header__c> invoicesToUpdate = new List<aedCn7__Client_Sales_Invoice_Header__c>();

        for (aedCn7__Client_Sales_Invoice_Header__c invoice : scope) {
            // Send email report for each invoice
            sendReport(
                invoice.Id, invoiceType, invoice.aedCn7__Client_Account_Lookup__r.Email__c,
                invoice.aedCn7__Client_Account_Lookup__c, invoice.Pay_Sheet__r.Client_Account__r.Name,
                invoice.Pay_Sheet__r.Client_Account__r.Main_Contractor_Name__c,
                invoice.aedCn7__CL_Analysis_1__r.Name, 
                invoice.Pay_Sheet__r.Time_Period__r.aed0n7__Display_Label_UI__c
            );

            // Mark Draft invoices as sent
            if (invoiceType == 'Draft') {
                invoice.aedCn7__CL_Email_Sent__c = true;
                invoicesToUpdate.add(invoice);
            }
        }

        // Update Draft invoices to mark email sent
        if (!invoicesToUpdate.isEmpty()) {
            update invoicesToUpdate;
        }
    }

    // Finish method for post-processing (if required)
    global void finish(Database.BatchableContext BC) {
        // Can be used for logging or follow-up actions
    }

    /**
     * Sends email report for a single invoice*/
    global static void sendReport(
        Id invoiceID, String invoiceType, String email, Id clientAccountId,
        String driverName, String mainContractorName, String depotName, String week
    ) {
        // Get OrgWideEmailAddress for sending
        OrgWideEmailAddress orgWideEmail = [SELECT Id, Address, DisplayName 
                                            FROM OrgWideEmailAddress 
                                            WHERE DisplayName = 'Generate Connect' LIMIT 1];

        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.setOrgWideEmailAddressId(orgWideEmail.Id);

        // Determine recipient
        if (invoiceType == 'Internal_Draft') {
            String toAddress = System.Label.Pay_Email_Id;
            message.setToAddresses(new String[]{toAddress});    
        } else {
            message.setToAddresses(new String[]{email, 'kansara.marmik03@gmail.com', 'generateConnectInvoiceTesting@yopmail.com', 'pranay.shelkeitechcloud@gmail.com'});    
        }

        // Add BCC if defined in custom label
        String bccEmails = System.Label.AedonReportsEmailList;
        if (bccEmails != 'NA') {
            List<String> bccAddresses = new List<String>();
            if (String.isNotBlank(bccEmails)) {
                bccAddresses = new List<String>(bccEmails.split(','));
            }
            if (!bccAddresses.isEmpty()) {
                message.setBccAddresses(bccAddresses);
            }
        }

        message.setSubject('Invoices');
        message.setHtmlBody('');

        // Determine which VF page to render as PDF
        PageReference reportPage;
        if (invoiceType == 'Actual') {
            reportPage = Page.InvoicesPDF;
        } else {
            reportPage = Page.InvoicesDraftPDF;
        }

        reportPage.getParameters().put('id', invoiceID);
        Blob reportPdf;

        // Generate PDF content
        try {
            reportPdf = reportPage.getContentAsPDF();
        } catch (Exception e) {
            reportPdf = Blob.valueOf(e.getMessage());
        }

        // Attach PDF to email
        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setContentType('application/pdf');
        if (invoiceType == 'Actual') {
            attachment.setFileName(driverName + '-Document Bundle-' + mainContractorName + '-' + depotName + '-' + week + '.pdf');
        } else {
            attachment.setFileName(driverName + '-Draft Remittance-' + mainContractorName + '-' + depotName + '-' + week + '.pdf');
        }
        attachment.setInline(false);
        attachment.setBody(reportPdf);
        message.setFileAttachments(new Messaging.EmailFileAttachment[]{ attachment });

        // Send email
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{ message });

        // Save Actual invoice PDF in ContentDocument and link to Client Account
        if (invoiceType == 'Actual') {
            ContentVersion conVer = new ContentVersion();
            conVer.ContentLocation = 'S';
            conVer.PathOnClient = driverName + '-Document Bundle-' + mainContractorName + '-' + depotName + '-' + week + '.pdf';
            conVer.Title = driverName + '-Document Bundle-' + mainContractorName + '-' + depotName + '-' + week + '.pdf';
            conVer.VersionData = reportPdf;
            insert conVer;

            Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :conVer.Id LIMIT 1].ContentDocumentId;

            ContentDocumentLink conDocLink = new ContentDocumentLink();
            conDocLink.LinkedEntityId = clientAccountId;
            conDocLink.ContentDocumentId = conDoc;
            conDocLink.shareType = 'V';
            insert conDocLink;
        }
    }
}