public without sharing class EndUserSummaryController {
    public List<SelectOption> mainContractorAccounts { get; set; }
    public List<SelectOption> endUserAccounts { get; set; }
    public String selectedAccountId { get; set; }
    public String selectedMainContractorId { get; set; }
    public String selectedMainContractorEmail { get; set; }
    public List<String> relatedDataNames { get; set; }
    public String successMessage { get; set; }
    public String errorMessage { get; set; }
    public List<aedCn7__Client_Sales_Invoice_Header__c> CSIList { get; set; }
    public String toastScript { get; set; }
    public Boolean emailAvailable { get; set; }
    
    // ApexPages.StandardSetController for displaying vf page in List button
    public EndUserSummaryController(ApexPages.StandardSetController controller) {
        mainContractorAccounts = new List<SelectOption>();
        endUserAccounts = new List<SelectOption>();
        relatedDataNames = new List<String>();
        CSIList = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        fetchMainContractor();
        fetchEndUserAccounts();
    }
    
    // Fetching Main Contractor accounts 
    public void fetchMainContractor() {
        
        List<Account> mainContractorList = [SELECT Id, Name, aed0n7__Email__c FROM Account WHERE RecordType.Name = 'Main Contractor'];
        mainContractorAccounts.add(new SelectOption('none', '-- None --'));
        for (Account acc : mainContractorList) {
            String email = acc.aed0n7__Email__c != null ? acc.aed0n7__Email__c : 'Email not found';
            mainContractorAccounts.add(new SelectOption(acc.Id + '::' + email, acc.name));
        }
    }
    
    // Fetching End User Accounts 
    public void fetchEndUserAccounts() {
        List<Account> accounts = [SELECT Id, Name FROM Account WHERE RecordType.Name = 'End user'];
        endUserAccounts.add(new SelectOption('all', 'All'));
        for (Account acc : accounts) {
            endUserAccounts.add(new SelectOption(acc.Id, acc.Name));
        }
    }
    
    // Fetching depot code and based on that getting client sales invoice header 
    public void fetchRelatedData() {
        relatedDataNames.clear();
        CSIList.clear();
        
        // Parse the selectedMainContractorEmail to get the Id and Email
        if (selectedMainContractorEmail != null) {
            List<String> parts = selectedMainContractorEmail.split('::');
            if (parts.size() == 2) {
                selectedMainContractorId = parts[0];
                selectedMainContractorEmail = parts[1];
            }
        }
        
        
        if (selectedMainContractorEmail == 'none') {
            successMessage = null;
            errorMessage = 'Please select a main contractor!';
            toastScript = '<script>ShowErrorToast();</script>';
            return;
        }else if(selectedMainContractorEmail == 'Email not found'){
            successMessage = null;
            errorMessage = 'Email is not found in this selected main contractor!';
            toastScript = '<script>ShowErrorToast();</script>';
            return;
        }
        
        if (selectedAccountId == null) {
            successMessage = null;
            errorMessage = 'Please select an end user account!';
            toastScript = '<script>ShowErrorToast();</script>';
            return;
        }
        
        List<aed0n7__Analysis_1__c> relatedData;
        if (selectedAccountId == 'all') {
            relatedData = [SELECT Name, End_User_Account__c FROM aed0n7__Analysis_1__c];
        } else {
            relatedData = [SELECT Name, End_User_Account__c FROM aed0n7__Analysis_1__c WHERE End_User_Account__c = :selectedAccountId];
        }
        
        for (aed0n7__Analysis_1__c record : relatedData) {
            relatedDataNames.add(record.Name);
        }
        
        if (!relatedDataNames.isEmpty()) {
            CSIList = [select id,Name,aedCn7__CL_Invoice_Date__c,
                       G_Number__c,aedCn7__Client_Account_Lookup__r.Name,
                       aedCn7__CL_Analysis_1__r.Name,
                       Pay_Sheet__r.Driver_Role__c,
                       Pay_Sheet__r.End_User__r.Name, 
                       Pay_Sheet__r.Time_Period__r.Name,
                       aedCn7__CL_Total_Net_Amount__c,
                       Pay_Sheet__r.Total_VAT__c from aedCn7__Client_Sales_Invoice_Header__c where aedCn7__CL_Analysis_1__r.Name IN:relatedDataNames];
        }
        
        if (CSIList.isEmpty()) {
            successMessage = null;
            errorMessage = 'No Data found';
            toastScript = '<script>ShowErrorToast();</script>';
        } else {
            successMessage = 'Data fetched successfully!';
            errorMessage = null;
        }
        
    }
    
    // for sending revised summary to mailing contractor
    public PageReference sendEmail() {
        fetchRelatedData();
        if (CSIList.isEmpty()) {
            return null;
        }
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        //mail.setToAddresses(new String[] {selectedMainContractorEmail});
        mail.setToAddresses(new String[] {'jason@generate-fs.co.uk'});
        mail.setCcAddresses(new String[] {'shaun@generate-fs.co.uk'});
        mail.setBccAddresses(new String[] {'pay@generateconnect.co.uk'});
        mail.setSubject('Important: End User Summary PDF');
        mail.setPlainTextBody('Please find attached your End User Summary.');
        
        PageReference pdfPage = Page.EndUserSummaryPDFViewer;
        pdfPage.getParameters().put('accountId', selectedAccountId == 'all' ? 'all' : selectedAccountId);
        Blob pdfBlob = Test.isRunningTest() ? Blob.valueOf('TEST') : pdfPage.getContentAsPDF();
        
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        efa.setFileName('EndUserSummary.pdf');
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
            conVer.PathOnClient = 'EndUserSummary'+'.pdf'; 
            conVer.Title = 'EndUserSummary'+'.pdf'; 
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