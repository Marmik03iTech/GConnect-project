public class InvoicesIDCollectController {
    public Set<Id> salesIdsSet = new Set<Id>();
    public List<aedCn7__Client_Sales_Invoice_Header__c> salesInvoiceList;
    public boolean selectedData = false;
    private ApexPages.StandardSetController setController;
    public Boolean emailSentSuccess {get;set;}
    
    public InvoicesIDCollectController(ApexPages.StandardSetController stdSetController) {
        this.setController = stdSetController;
        
        
        // Get selected records
        salesInvoiceList = (List<aedCn7__Client_Sales_Invoice_Header__c>)setController.getSelected();
        
        
        if (salesInvoiceList != null && !salesInvoiceList.isEmpty()) {
            selectedData = true;
            for (aedCn7__Client_Sales_Invoice_Header__c salesInvoice : salesInvoiceList) {
                this.salesIdsSet.add(salesInvoice.Id);
            }
        } else {
            this.selectedData = false;
        }
        
        
    }
    public void sendActualEmail() {
        
        InvoicesBatch batchJob = new InvoicesBatch(salesIdsSet,'Actual');
        if(!Test.isRunningTest()){
            Database.executeBatch(batchJob, 1); // Adjust batch size as needed
        }
        emailSentSuccess = true;
        
    }
    public void sendDraftEmail() {
        InvoicesBatch batchJob = new InvoicesBatch(salesIdsSet,'Draft');
        if(!Test.isRunningTest()){
            Database.executeBatch(batchJob, 1); // Adjust batch size as needed
        }
        emailSentSuccess = true;
    }
}