public with sharing class clientCreateVatOnlyInvFromAccController {
    
    public List<AccountWrapper> accListWrap { get; set; }
    
    public static Boolean isErrorReturn { get; set; }
    public static String errorMessageReturn { get; set; }
    public integer invoicesCount { get; set; }
	public String selectedCustomerReference { get; set; }
    public ApexPages.StandardSetController stdCtrl;

    public clientCreateVatOnlyInvFromAccController(ApexPages.StandardSetController stdSetController) {        
        stdCtrl = stdSetController;
        List<Account> selectedAccList = (List<Account>) stdSetController.getSelected();
        invoicesCount = selectedAccList.size();
        isErrorReturn = false;
        accListWrap = new List<AccountWrapper>();

        if (!selectedAccList.isEmpty()) {
            // Query required fields including VAT Effective Date
            List<Account> accList = [SELECT Id, Name, aedCn7__VAT_Effective_Date__c, aedCn7__VAT_Registered__c, Generate_ID__c
                                     FROM Account WHERE Id IN :selectedAccList  ];

            for (Account acc : accList) {
                accListWrap.add(new AccountWrapper(acc));
            }
        }
    }

    public class AccountWrapper {
        public Account acc { get; set; }
        public Date fromDate { get; set; }
        public Date toDate { get; set; }
		public Date invoiceDate { get; set; }
        
        public AccountWrapper(Account acc) {
            this.acc = acc;
            this.fromDate = acc.aedCn7__VAT_Effective_Date__c; // Default fromDate to VAT Effective Date
            this.toDate = Date.today(); 
            this.invoiceDate = Date.today(); 
        }
    }

    public string bulkCalcFRSI() {
        List<Account> accObjList = new List<Account>();
        Date minFromDate = null;
    	Date maxToDate = null;
        Date vihInvoiceDate = null;
        
        for (AccountWrapper accWrap : accListWrap) {
            accObjList.add(accWrap.acc);
            
            if (accWrap.fromDate != null) {
                if (minFromDate == null || accWrap.fromDate < minFromDate) {
                    minFromDate = accWrap.fromDate;
                }
            }
            
            if (accWrap.toDate != null) {
                if (maxToDate == null || accWrap.toDate > maxToDate) {
                    maxToDate = accWrap.toDate;
                }
            }
            
            vihInvoiceDate = accWrap.invoiceDate;
        }

        // Ensure valid dates before passing to batch
        if (minFromDate == null || maxToDate == null) {
            isErrorReturn = true;
            errorMessageReturn = 'Error: Some accounts are missing VAT Effective Dates.';
            return errorMessageReturn;
        }
        
        clientCreateVatOnlyInvFromAccBatch batchObj1 = new clientCreateVatOnlyInvFromAccBatch(accObjList, minFromDate, maxToDate, vihInvoiceDate, selectedCustomerReference);
        Id jobId1 = Database.executeBatch(batchObj1, 1);
        
        return errorMessageReturn;
    }
}