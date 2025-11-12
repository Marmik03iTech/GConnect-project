public with sharing class EmailVatOnlySummaryInvoiceController {
    public ApexPages.StandardSetController stdCtrl { get; set; }
    public List<InvoiceWrapper> invoiceDataList { get; set; }
    public Map<Id, AccountWrapper> accountInvoiceMap { get; set; }
    public String invoiceDate { get; set; }
    
    public class InvoiceWrapper {
        public aedCn7__VAT_Only_Client_Sales_Invoice__c invoice { get; set; }
        public Decimal totalTransactionNetAmount { get; set; }
        public Integer totalTransactionCount { get; set; }
        
        public InvoiceWrapper(aedCn7__VAT_Only_Client_Sales_Invoice__c inv) {
            this.invoice = inv;
            this.totalTransactionNetAmount = 0;
            this.totalTransactionCount = 0;
        }
    }
    
    public class AccountWrapper {
        public Account account { get; set; }
        public List<InvoiceWrapper> invoices { get; set; }
        public Decimal totalNetAmount { get; set; }
        public Integer totalTransactionCount { get; set; }
        
        public AccountWrapper(Account acc) {
            this.account = acc;
            this.invoices = new List<InvoiceWrapper>();
            this.totalNetAmount = 0;
            this.totalTransactionCount = 0;
        }
    }
    
    public EmailVatOnlySummaryInvoiceController(ApexPages.StandardSetController stdSetController) {
        stdCtrl = stdSetController;
        List<aedCn7__VAT_Only_Client_Sales_Invoice__c> selectedInvoiceList = 
            (List<aedCn7__VAT_Only_Client_Sales_Invoice__c>) stdSetController.getSelected();
        
        invoiceDataList = new List<InvoiceWrapper>();
        accountInvoiceMap = new Map<Id, AccountWrapper>();
        invoiceDate = formatDate(Date.Today());
        if (!selectedInvoiceList.isEmpty()) {
            // Fetch invoices
            List<aedCn7__VAT_Only_Client_Sales_Invoice__c> invoices = [
                SELECT Id, Name,aedCn7__Client_Account_Lookup__r.Name, aedCn7__CL_Account__c 
                FROM aedCn7__VAT_Only_Client_Sales_Invoice__c 
                WHERE Id IN :selectedInvoiceList
            ];
            
            Set<Id> mcAccountIds = new Set<Id>();
            for (aedCn7__VAT_Only_Client_Sales_Invoice__c inv : invoices) {
                if (inv.aedCn7__CL_Account__c != null) {
                    mcAccountIds.add(inv.aedCn7__CL_Account__c);
                }
            }
            
            Map<Id, Account> mcAccountMap = new Map<Id, Account>();
            if (!mcAccountIds.isEmpty()) {
                for (Account acc : [
                    SELECT Id, Name, BillingStreet, BillingCity, BillingPostalCode 
                    FROM Account 
                    WHERE Id IN :mcAccountIds
                ]) {
                    mcAccountMap.put(acc.Id, acc);
                }
            }
            
            // Create wrappers
            Map<Id, InvoiceWrapper> invoiceMap = new Map<Id, InvoiceWrapper>();
            for (aedCn7__VAT_Only_Client_Sales_Invoice__c inv : invoices) {
                InvoiceWrapper wrap = new InvoiceWrapper(inv);
                invoiceMap.put(inv.Id, wrap);
                invoiceDataList.add(wrap);
                
                // Map invoices to their respective accounts
                if (mcAccountMap.containsKey(inv.aedCn7__CL_Account__c)) {
                    Id accId = inv.aedCn7__CL_Account__c;
                    if (!accountInvoiceMap.containsKey(accId)) {
                        accountInvoiceMap.put(accId, new AccountWrapper(mcAccountMap.get(accId)));
                    }
                    accountInvoiceMap.get(accId).invoices.add(wrap);
                }
            }
            
            // Fetch transactions with Customer Reference
            List<aedCn7__VAT_Only_Client_SI_Transaction__c> transactions = [
                SELECT Id, aedCn7__CL_Customer_Reference__c, aedCn7__VAT_Only_Client_Sales_Invoice__c 
                FROM aedCn7__VAT_Only_Client_SI_Transaction__c
                WHERE aedCn7__VAT_Only_Client_Sales_Invoice__c IN :invoiceMap.keySet()
            ];
            
            // Get all referenced Client Sales Invoices
            Set<String> clientSalesInvoiceIds = new Set<String>();
            for (aedCn7__VAT_Only_Client_SI_Transaction__c txn : transactions) {
                if (txn.aedCn7__CL_Customer_Reference__c != null) {
                    clientSalesInvoiceIds.add(txn.aedCn7__CL_Customer_Reference__c);
                }
            }
            
            // Fetch Net Amounts from Client Sales Invoices
            Map<String, Decimal> clientSalesInvoiceAmounts = new Map<String, Decimal>();
            if (!clientSalesInvoiceIds.isEmpty()) {
                for (aedCn7__Client_Sales_Invoice_Header__c clientInvoice : [
                    SELECT Id, Name, aedCn7__CL_Total_Net_Amount__c
                    FROM aedCn7__Client_Sales_Invoice_Header__c
                    WHERE Name IN :clientSalesInvoiceIds
                ]) {
                    clientSalesInvoiceAmounts.put(clientInvoice.Name, clientInvoice.aedCn7__CL_Total_Net_Amount__c);
                }
            }
            
            // Track processed transactions to avoid duplicates
            Set<Id> processedTransactions = new Set<Id>();
            
            // Calculate totals
            for (aedCn7__VAT_Only_Client_SI_Transaction__c txn : transactions) {
                if (!processedTransactions.contains(txn.Id)) {
                    processedTransactions.add(txn.Id);
                    
                    if (invoiceMap.containsKey(txn.aedCn7__VAT_Only_Client_Sales_Invoice__c)) {
                        InvoiceWrapper wrap = invoiceMap.get(txn.aedCn7__VAT_Only_Client_Sales_Invoice__c);
                        
                        // Get Net Amount from referenced Client Sales Invoice
                        if (clientSalesInvoiceAmounts.containsKey(txn.aedCn7__CL_Customer_Reference__c)) {
                            Decimal netAmount = clientSalesInvoiceAmounts.get(txn.aedCn7__CL_Customer_Reference__c);
                            wrap.totalTransactionNetAmount += netAmount;
                        }
                        
                        wrap.totalTransactionCount++;
                    }
                }
            }
            
            // Calculate account-level totals
            for (Id accId : accountInvoiceMap.keySet()) {
                AccountWrapper accWrap = accountInvoiceMap.get(accId);
                for (InvoiceWrapper invWrap : accWrap.invoices) {
                    accWrap.totalNetAmount += invWrap.totalTransactionNetAmount;
                    accWrap.totalTransactionCount += invWrap.totalTransactionCount;
                }
            }
        }
    }
    
    public void sendEmail() {
        if (accountInvoiceMap.isEmpty()) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'No invoices selected.'));
            return;
        }
        
        sendEmailAsync(new List<Id>(accountInvoiceMap.keySet()));
    }
    
   @future(callout=true)
public static void sendEmailAsync(List<Id> accountIds) {
    List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

    for (Id accId : accountIds) {
        try {
            System.debug('📧 Preparing email for AccountId: ' + accId);

            // Generate PDF as ContentVersion
            PageReference pdfPage = Page.EmailVatOnlySummaryInvoicePDF;
            //pdfPage.getParameters().put('accountId', accId);
            
            Blob pdfBlob;
            try {
                pdfBlob = pdfPage.getContentAsPDF();
                System.debug('📂 PDF Blob Size: ' + pdfBlob);
            } catch (Exception e) {
                System.debug('❌ PDF Generation Failed: ' + e.getMessage());
                continue; // Skip email if PDF fails
            }

            if (pdfBlob == null || pdfBlob.size() == 0) {
                System.debug('❌ PDF is empty, skipping email.');
                continue;
            }

            // Store the PDF as a ContentVersion
            ContentVersion conVer = new ContentVersion();
            conVer.ContentLocation = 'S';
            conVer.PathOnClient = 'InvoiceSummary.pdf';
            conVer.Title = 'InvoiceSummary.pdf';
            conVer.VersionData = pdfBlob;
            insert conVer;

            Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :conVer.Id].ContentDocumentId;
            Blob storedPdf = [SELECT VersionData FROM ContentVersion WHERE ContentDocumentId = :contentDocumentId ORDER BY CreatedDate DESC LIMIT 1].VersionData;

            System.debug('📂 Stored PDF Blob Size: ' + storedPdf.size() + ' bytes');

            // Create Email
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new List<String>{'summarypdf@yopmail.com'});
            email.setSubject('Your Monthly Summary Invoice');
            email.setHtmlBody('<p>Dear Customer,</p><p>Please find attached your invoice summary.</p><p>Regards,<br>Your Company</p>');
System.debug('pdfBlob@@'+pdfBlob);
            // Attach PDF 
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName('InvoiceSummary.pdf');
            efa.setBody(pdfBlob);
            email.setFileAttachments(new Messaging.EmailFileAttachment[] { efa });

            // Use an approved email sender
            //email.setOrgWideEmailAddressId('<YOUR_ORG_WIDE_EMAIL_ID>');

            email.setSaveAsActivity(false);
            emails.add(email);

            System.debug('✅ Email added for account: ' + accId);

        } catch (Exception e) {
            System.debug('❌ Error sending email for AccountId ' + accId + ': ' + e.getMessage());
        }
    }

    if (!emails.isEmpty()) {
        Messaging.sendEmail(emails);
        System.debug('✅ Emails sent successfully.');
    } else {
        System.debug('❌ No emails were sent.');
    }
}

    
    
    
    
    
    private String formatDate(Date formatdate) {
        if (formatdate == null) return '';
        DateTime dt = DateTime.newInstance(formatdate.year(), formatdate.month(), formatdate.day());
        
        return dt.format('dd/MM/yyyy');
    }
}