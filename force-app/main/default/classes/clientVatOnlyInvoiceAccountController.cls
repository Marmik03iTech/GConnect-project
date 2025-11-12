public with sharing class clientVatOnlyInvoiceAccountController {
		public List<AccountWrapper> accListWrap { get; set; }
        public static Boolean isErrorReturn { get; set; }
        public static String errorMessageReturn { get; set; }
        public integer invoicesCount { get; set; }
    
        public ApexPages.StandardSetController stdCtrl;
    
    	public clientVatOnlyInvoiceAccountController(ApexPages.StandardSetController stdSetController) {        
            stdCtrl = stdSetController;
            List<Account> selectedAccList = (List<Account>) stdSetController.getSelected();
            System.debug('selectedAccList-->'+selectedAccList);
            invoicesCount = selectedAccList.size();
            isErrorReturn = false;
            accListWrap = new List<AccountWrapper>();
    		
            if (!selectedAccList.isEmpty()) {
                List<Account> accList = [SELECT Id, Name, aedCn7__VAT_Effective_Date__c, aedCn7__VAT_Registered__c, Generate_ID__c
                                         FROM Account WHERE Id IN :selectedAccList];
    
                for (Account acc : accList) {
                    accListWrap.add(new AccountWrapper(acc));
                }
            }
    	}
    
    	public string bulkCalcFRSI() {
            List<Account> accObjList = new List<Account>();
            for (AccountWrapper accWrap : accListWrap) {
                accObjList.add(accWrap.acc);
            }
    		
            clientVatOnlyInvoiceBatch batchObj = new clientVatOnlyInvoiceBatch(accObjList, null, null);
            Id jobId = Database.executeBatch(batchObj, 1);
            
            return errorMessageReturn;
        }
    
    	public class AccountWrapper {
            public Account acc { get; set; }
            public Date fromDate { get; set; }
            public Date toDate { get; set; }
    
            public AccountWrapper(Account acc) {
                this.acc = acc;
                this.fromDate = acc.aedCn7__VAT_Effective_Date__c; 
                this.toDate = Date.today(); 
            }
        }
}