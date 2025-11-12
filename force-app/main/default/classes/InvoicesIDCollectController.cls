public class InvoicesIDCollectController {

    // Stores selected Sales Invoice Ids
    public Set<Id> salesIdsSet = new Set<Id>();

    // Stores selected Pay Sheet Ids
    public Set<Id> paySheetIdsSet = new Set<Id>();

    // List of Sales Invoices related to selected Pay Sheets
    public List<aedCn7__Client_Sales_Invoice_Header__c> salesInvoiceList;

    // List of selected Pay Sheets
    public List<Pay_Sheet__c> paySheetList;

    // Indicates if there is data selected
    public boolean selectedData = false;

    // StandardSetController to access selected records
    private ApexPages.StandardSetController setController;

    // Tracks email sending success
    public Boolean emailSentSuccess { get; set; }

    // Stores 'source' parameter from page URL
    public String sourceParam { get; set; }

    // Constructor to initialize controller with selected Pay Sheets
    public InvoicesIDCollectController(ApexPages.StandardSetController stdSetController) {
        this.setController = stdSetController;
        sourceParam = ApexPages.currentPage().getParameters().get('source');
        System.debug('### Source Param: ' + sourceParam);

        // Get selected Pay Sheet records
        paySheetList = (List<Pay_Sheet__c>) setController.getSelected();

        // Add selected Pay Sheet Ids to set
        if (paySheetList != null && !paySheetList.isEmpty()) {
            for (Pay_Sheet__c paySheet : paySheetList) {
                paySheetIdsSet.add(paySheet.Id);
            }
        }
        System.debug('paySheetIdsSet-->' + paySheetIdsSet);

        // Fetch related Sales Invoices if Pay Sheets are selected
        if (paySheetIdsSet != null && !paySheetIdsSet.isEmpty()) {
            salesInvoiceList = [
                SELECT Id, Pay_Sheet__c
                FROM aedCn7__Client_Sales_Invoice_Header__c
                WHERE Pay_Sheet__c IN :paySheetIdsSet
                LIMIT 40000
            ];

            if (!salesInvoiceList.isEmpty() && salesInvoiceList != null) {
                selectedData = true;

                // Add Sales Invoice Ids to set
                for (aedCn7__Client_Sales_Invoice_Header__c salesInvoice : salesInvoiceList) {
                    this.salesIdsSet.add(salesInvoice.Id);
                }
            } else {
                this.selectedData = false;
            }
        } else {
            this.selectedData = false;
        }
    }

    // Sends Actual invoices using batch
    public void sendActualEmail() {
        if ((paySheetIdsSet.size() > 0 && this.salesIdsSet.size() > 0) || (paySheetIdsSet.size() == 0)) {
            InvoicesBatch batchJob = new InvoicesBatch(salesIdsSet, 'Actual');

            if (!Test.isRunningTest()) {
                Database.executeBatch(batchJob, 1); // Execute batch with batch size 1
            }
            emailSentSuccess = true;
        } else {
            emailSentSuccess = false;
        }
    }

    // Sends Draft invoices using batch
    public void sendDraftEmail() {
        if ((paySheetIdsSet.size() > 0 && salesIdsSet.size() > 0) || (paySheetIdsSet.size() == 0)) {
            InvoicesBatch batchJob = new InvoicesBatch(salesIdsSet, 'Draft');

            if (!Test.isRunningTest()) {
                Database.executeBatch(batchJob, 1);
            }
            emailSentSuccess = true;
        } else {
            emailSentSuccess = false;
        }
    }

    // Sends Internal Draft invoices using batch
    public void sendInternalDraftEmail() {
        if ((paySheetIdsSet.size() > 0 && salesIdsSet.size() > 0) || (paySheetIdsSet.size() == 0)) {
            InvoicesBatch batchJob = new InvoicesBatch(salesIdsSet, 'Internal_Draft');

            if (!Test.isRunningTest()) {
                Database.executeBatch(batchJob, 1);
            }
            emailSentSuccess = true;
        } else {
            emailSentSuccess = false;
        }
    }
}