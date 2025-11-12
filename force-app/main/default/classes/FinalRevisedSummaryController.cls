public class FinalRevisedSummaryController {
    
    public List<SelectOption> mainContractorAccounts { get; set; }
    public String selectedMainContractorId { get; set; }
    public String selectedMainContractorEmail { get; set; }
    public String successMessage { get; set; }
    public String errorMessage { get; set; }
    public String toastScript { get; set; }
    public Boolean emailAvailable { get; set; }
    
    // ApexPages.StandardSetController for displaying vf page in List button
    public FinalRevisedSummaryController(ApexPages.StandardSetController controller) {
        mainContractorAccounts = new List<SelectOption>();
        fetchMainContractor();
    }
    
    // Fetching Main Contractor accounts 
    public void fetchMainContractor() {
        List<Account> mainContractorList = [SELECT Id, Name, aed0n7__Email__c FROM Account WHERE RecordType.Name = 'Main Contractor'];
        
        for (Account acc : mainContractorList) {
            String email = acc.aed0n7__Email__c != null ? acc.aed0n7__Email__c : 'Email not found';
            mainContractorAccounts.add(new SelectOption(acc.Id + '::' + email, acc.name));
        }
    }
    
    // for sending Final Revised Summary to mailing contractor
    public PageReference sendEmail() {
        
        // Parse the selectedMainContractorEmail to get the Id and Email
        if (selectedMainContractorEmail != null) {
            List<String> parts = selectedMainContractorEmail.split('::');
            if (parts.size() == 2) {
                selectedMainContractorId = parts[0];
                selectedMainContractorEmail = parts[1];
            }
        } 
        
        if(selectedMainContractorEmail == 'Email not found'){
            successMessage = null;
            errorMessage = 'Email is not found in this selected main contractor!';
            toastScript = '<script>ShowErrorToast();</script>';
            return null;
        }
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = [
            SELECT Id, Pay_Sheet__r.End_User__r.Name,Pay_Sheet__r.Pay_Date__c, Pay_Sheet__r.Main_Contractor__c, Pay_Sheet__r.Main_Contractor__r.Name, Pay_Sheet__r.Main_Contractor__r.aed0n7__Email__c, Pay_Sheet__r.Total_VAT__c,Pay_Sheet__r.Time_Period__r.Name, aedCn7__CL_Analysis_1__r.Name,Pay_Sheet__r.Time_Period__r.aed0n7__Description__c, aedCn7__CL_Total_Net_Amount__c 
            FROM aedCn7__Client_Sales_Invoice_Header__c 
            WHERE Pay_Sheet__r.End_User__c != null AND aedCn7__CL_Analysis_1__c != null AND aedCn7__CL_Total_Net_Amount__c != null AND Pay_Sheet__r.Main_Contractor__c =: selectedMainContractorId
        ];
        
        if(invoiceHeaders.isEmpty()){
            successMessage = null;
            errorMessage = 'No Data found';
            toastScript = '<script>ShowErrorToast();</script>';
            if(!Test.isRunningTest()){
                return null;
            }
        }
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String toAddress = System.Label.Pay_Email_Id;
        mail.setToAddresses(new String[] {toAddress});
        //mail.setToAddresses(new String[] {selectedMainContractorEmail}); // Change to pay Connect Email based on Discussion || 18-09-2025
        
        String bccEmails = System.Label.AedonReportsEmailList;
        if(bccEmails != 'NA'){
			List<String> bccAddresses = new List<String>();
            if (String.isNotBlank(bccEmails)) {
            	bccAddresses = new List<String>(bccEmails.split(','));    
            }
            if (!bccAddresses.isEmpty()) {
                mail.setBccAddresses(bccAddresses);
            }
        }
        mail.setSubject('Important: Sales Invoices PDF');
        mail.setPlainTextBody('Please find attached your Sales Invoices.');
        
        PageReference pdfPage = Page.FinalRevisedSummaryPDFViewer;
        pdfPage.getParameters().put('accountId', selectedMainContractorId);
        Blob pdfBlob = Test.isRunningTest() ? Blob.valueOf('TEST') : pdfPage.getContentAsPDF();
        
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        efa.setFileName('SalesInvoices.pdf');
        efa.setBody(pdfBlob);
        mail.setFileAttachments(new Messaging.EmailFileAttachment[] { efa });
        mail.setSaveAsActivity(false);
        
        try {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            successMessage = 'Mail sent successfully';
            errorMessage = null;
            toastScript = '<script>ShowSuccessToast();</script>';
            
            // Attach PDF with client account
            ContentVersion conVer = NEW ContentVersion();
            conVer.ContentLocation = 'S';
            conVer.PathOnClient = 'Final Revised Summary'+'.pdf'; 
            conVer.Title = 'Final Revised Summary'+'.pdf'; 
            conVer.VersionData = pdfBlob;
            INSERT conVer;  
            
            Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].ContentDocumentId;
            
            ContentDocumentLink conDocLink = NEW ContentDocumentLink();
            conDocLink.LinkedEntityId = selectedMainContractorId;
            conDocLink.ContentDocumentId = conDoc; 
            conDocLink.shareType = 'V';
            INSERT conDocLink;
            
        } catch (Exception e) {
            successMessage = null;
            errorMessage = 'Error sending email: ' + e.getMessage();
        }
        return null;
    }
    
}