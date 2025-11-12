public without sharing class EndUserSummaryController {

    // Dropdown options
    public List<SelectOption> mainContractorAccounts { get; set; }
    public List<SelectOption> endUserAccounts { get; set; }
    public List<SelectOption> depotOptions { get; set; }
    public List<SelectOption> payYearOptions { get; set; }
    public List<SelectOption> timePeriodOptions { get; set; }

    // Selected values
    public List<String> selectedTimePeriod { get; set; }
    public String selectedAccountId { get; set; }
    public String selectedMainContractorId { get; set; }
    public String selectedMainContractorEmail { get; set; }
    public String selectedDepotId { get; set; }
    public String selectedPayYear { get; set; }

    // Data containers
    public List<String> relatedDataNames { get; set; }
    public List<aedCn7__Client_Sales_Invoice_Header__c> CSIList { get; set; }

    // Messages and flags
    public String successMessage { get; set; }
    public String errorMessage { get; set; }
    public String toastScript { get; set; }
    public Boolean emailAvailable { get; set; }

    // Comparator to sort AggregateResult by week number
    public class WeekComparator implements System.Comparator<AggregateResult> {
        public Integer compare(AggregateResult a, AggregateResult b) {
            Integer weekA = Integer.valueOf(((String)a.get('timePeriodName')).replaceAll('[^0-9]', ''));
            Integer weekB = Integer.valueOf(((String)b.get('timePeriodName')).replaceAll('[^0-9]', ''));
            return weekA - weekB;
        }
    }

    // Constructor for StandardSetController (used in VF pages)
    public EndUserSummaryController(ApexPages.StandardSetController controller) {
        mainContractorAccounts = new List<SelectOption>();
        endUserAccounts = new List<SelectOption>();
        timePeriodOptions = new List<SelectOption>();
        depotOptions = new List<SelectOption>();
        payYearOptions = new List<SelectOption>();

        relatedDataNames = new List<String>();
        CSIList = new List<aedCn7__Client_Sales_Invoice_Header__c>();

        fetchMainContractor();

        depotOptions.add(new SelectOption('none', '--None--'));
        payYearOptions.add(new SelectOption('none', '--None--'));
    }

    // Fetch main contractor accounts
    public void fetchMainContractor() {
        List<Account> mainContractorList = [SELECT Id, Name, aed0n7__Email__c FROM Account WHERE RecordType.Name = 'Main Contractor'];
        mainContractorAccounts.add(new SelectOption('none', '-- None --'));
        for (Account acc : mainContractorList) {
            String email = acc.aed0n7__Email__c != null ? acc.aed0n7__Email__c : 'Email not found';
            mainContractorAccounts.add(new SelectOption(acc.Id + '::' + email, acc.name));
        }
    }

    // Handle change in main contractor selection
    public void handleMainContractorChange(){
        if (selectedMainContractorEmail != null) {
            List<String> parts = selectedMainContractorEmail.split('::');
            if (parts.size() == 2) {
                selectedMainContractorId = parts[0];
                selectedMainContractorEmail = parts[1];
            }
        }

        depotOptions = new List<SelectOption>();
        depotOptions.add(new SelectOption('none', '--None--'));
        fetchRelatedDepot();
        selectedDepotId = 'none';

        payYearOptions = new List<SelectOption>();
        payYearOptions.add(new SelectOption('none', '--None--'));
        fetchPayYearOptions();
        selectedPayYear = 'none';

        timePeriodOptions = new List<SelectOption>();
    }

    // Handle change in depot selection
    public void handleDepotChange(){
        payYearOptions = new List<SelectOption>();
        payYearOptions.add(new SelectOption('none', '--None--'));
        fetchPayYearOptions();
        selectedPayYear = 'none';

        timePeriodOptions = new List<SelectOption>();
    }

    // Handle change in pay year selection
    public void handlePayYearChange(){
        timePeriodOptions = new List<SelectOption>();
        fetchTimePeriod();
    }

    // Fetch pay years
    public void fetchPayYearOptions(){
        List<AggregateResult> results = [
            SELECT CALENDAR_YEAR(Pay_Date__c) year
            FROM Pay_Sheet__c
            WHERE Pay_Date__c != null
            GROUP BY CALENDAR_YEAR(Pay_Date__c)
            ORDER BY CALENDAR_YEAR(Pay_Date__c) DESC
        ];
        if(!results.isEmpty()){
            for (AggregateResult ar : results) {
                String yr = String.valueOf(ar.get('year'));
                payYearOptions.add(new SelectOption(yr, yr));
            }    
        }
    }

    // Fetch related depot records
    public void fetchRelatedDepot(){
        List<aed0n7__Analysis_1__c > relatedDepotList = [SELECT Id, Name, Main_Contractor__c FROM aed0n7__Analysis_1__c WHERE Main_Contractor__c = :selectedMainContractorId];
        if(!relatedDepotList.isEmpty()){
            for (aed0n7__Analysis_1__c rec : relatedDepotList) {
                depotOptions.add(new SelectOption(rec.Id, rec.Name));
            }
        }
    }

    // Fetch time periods
    public void fetchTimePeriod(){
        Set<Id> relatedPaySheetIdSet = new Set<Id>();
        Set<Id> relatedWeekIdSet = new Set<Id>();
        timePeriodOptions = new List<SelectOption>();

        if (selectedMainContractorEmail == 'none') {
            successMessage = null;
            errorMessage = 'Please select a main contractor!';
            toastScript = '<script>ShowErrorToast();</script>';
            return;
        } else if(selectedPayYear == 'none'){
            successMessage = null;
            errorMessage = 'Please select a pay year!';
            toastScript = '<script>ShowErrorToast();</script>';
            return;
        } else if(selectedDepotId == 'none'){
            successMessage = null;
            errorMessage = 'Please select a depot!';
            toastScript = '<script>ShowErrorToast();</script>';
            return;
        }

        List<AggregateResult> relatedPaySheetList = [
            SELECT Pay_Sheet__r.Time_Period__c timePeriodId,
                   Pay_Sheet__r.Time_Period__r.Name timePeriodName
            FROM aedCn7__Client_Sales_Invoice_Header__c
            WHERE aedCn7__CL_Account__c =:selectedMainContractorId
                  AND Pay_Sheet__r.Depot_Code__c =: selectedDepotId
                  AND CALENDAR_YEAR(Pay_Sheet__r.Pay_Date__c) = :Integer.valueOf(selectedPayYear)
                  AND Pay_Sheet__r.Document_Summary__c = 'To be Processed'
            GROUP BY Pay_Sheet__r.Time_Period__c, Pay_Sheet__r.Time_Period__r.Name
        ];

        if(!relatedPaySheetList.isEmpty()){
            relatedPaySheetList.sort(new WeekComparator());

            for (AggregateResult ar : relatedPaySheetList) {
                Id tpId = (Id)ar.get('timePeriodId');
                String tpName = (String)ar.get('timePeriodName');
                timePeriodOptions.add(new SelectOption(tpId, tpName));
            }
        }
    }

    // Fetch related invoice data
    public void fetchRelatedData() {
        relatedDataNames.clear();
        CSIList.clear();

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
        } else if (selectedTimePeriod == null || selectedTimePeriod.isEmpty()) {
            successMessage = null;
            errorMessage = 'Please select Time Period!';
            toastScript = '<script>ShowErrorToast();</script>';
            return;
        } else if(selectedDepotId == 'none'){
            successMessage = null;
            errorMessage = 'Please select a depot!';
            toastScript = '<script>ShowErrorToast();</script>';
            return;
        } else if(selectedPayYear == 'none'){
            successMessage = null;
            errorMessage = 'Please select a pay year!';
            toastScript = '<script>ShowErrorToast();</script>';
            return;
        } else if(selectedMainContractorEmail == 'Email not found'){
            successMessage = null;
            errorMessage = 'Email is not found in this selected main contractor!';
            toastScript = '<script>ShowErrorToast();</script>';
            return;
        }

        CSIList = [
            SELECT id,Name,aedCn7__CL_Invoice_Date__c,
                   G_Number__c,aedCn7__Client_Account_Lookup__r.Name,
                   aedCn7__CL_Analysis_1__r.Name,
                   Pay_Sheet__r.Driver_Role__c,
                   Pay_Sheet__r.End_User__r.Name, 
                   Pay_Sheet__r.Time_Period__r.Name,
                   aedCn7__CL_Total_Net_Amount__c,Pay_Sheet__r.Depot_Code__c,
                   Pay_Sheet__r.Total_VAT__c,aedCn7__CL_Account__c, Pay_Sheet__r.Pay_Date__c
            FROM aedCn7__Client_Sales_Invoice_Header__c 
            WHERE Pay_Sheet__r.Depot_Code__c =: selectedDepotId
                  AND Pay_Sheet__r.Time_Period__c IN :selectedTimePeriod 
                  AND aedCn7__CL_Account__c =:selectedMainContractorId
                  AND Pay_Sheet__r.Document_Summary__c = 'To be Processed'
                  AND CALENDAR_YEAR(Pay_Sheet__r.Pay_Date__c) = :Integer.valueOf(selectedPayYear)
        ];

        if (CSIList.isEmpty()) {
            successMessage = null;
            errorMessage = 'There are no invoices raised for the particular selection criteria.';
            toastScript = '<script>ShowErrorToast();</script>';
        } else {
            successMessage = 'Data fetched successfully!';
            errorMessage = null;
        }
    }

    // Send invoice summary email
    public PageReference sendEmail() {
        fetchRelatedData();
        if (CSIList.isEmpty()) {
            return null;
        }

        OrgWideEmailAddress orgWideEmail = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'Generate Connect' LIMIT 1];

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setOrgWideEmailAddressId(orgWideEmail.Id);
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

        mail.setSubject('Important: Invoice Summary PDF');
        mail.setPlainTextBody('Please find attached your Invoice Summary.');

        PageReference pdfPage = Page.EndUserSummaryPDFViewer;
        pdfPage.getParameters().put('selectedTimePeriod', String.join(selectedTimePeriod, ','));
        pdfPage.getParameters().put('depotId', selectedDepotId == 'all' ? 'all' : selectedDepotId);
        pdfPage.getParameters().put('payYear', selectedPayYear == 'all' ? 'all' : selectedPayYear);
        pdfPage.getParameters().put('selectedMainContractorId', selectedMainContractorId);
        Blob pdfBlob = Test.isRunningTest() ? Blob.valueOf('TEST') : pdfPage.getContentAsPDF();

        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        efa.setFileName('InvoiceSummary.pdf');
        efa.setBody(pdfBlob);
        mail.setFileAttachments(new Messaging.EmailFileAttachment[] { efa });
        mail.setSaveAsActivity(false);

        try {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            successMessage = 'Mail sent successfully';
            errorMessage = null;
            toastScript = '<script>ShowSuccessToast();</script>';

            ContentVersion conVer = NEW ContentVersion();
            conVer.ContentLocation = 'S';
            conVer.PathOnClient = 'EndUserSummary.pdf'; 
            conVer.Title = 'EndUserSummary.pdf'; 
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