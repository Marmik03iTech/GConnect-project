public class clientVatOnlyInvoiceReportController {
	public List<AccountWrapper> accListWrap { get; set; }
        public static Boolean isErrorReturn { get; set; }
        public static String errorMessageReturn { get; set; }
        public integer invoicesCount { get; set; }
    
        public ApexPages.StandardSetController stdCtrl;
    
    	public clientVatOnlyInvoiceReportController(ApexPages.StandardSetController stdSetController) {        
            stdCtrl = stdSetController;
            Set<Id> selectedAccList = new Set<Id>();
            List<aedCn7__VAT_Only_Client_Sales_Invoice__c> selectedVATRecords = (List<aedCn7__VAT_Only_Client_Sales_Invoice__c>) stdSetController.getSelected();
            System.debug('selectedVATRecords-->'+selectedVATRecords);
            invoicesCount = selectedVATRecords.size();
            isErrorReturn = false;
            if(invoicesCount > 0){
                List<aedCn7__VAT_Only_Client_Sales_Invoice__c> selectedVATRecList = [SELECT Id, aedCn7__Client_Account_Lookup__c 
																						FROM aedCn7__VAT_Only_Client_Sales_Invoice__c 
																						WHERE aedCn7__Client_Account_Lookup__c  != null
																						AND Id IN :selectedVATRecords];
                System.debug('selectedVATRecList-->'+selectedVATRecList);
                if(!selectedVATRecList.isEmpty()){
                    for(aedCn7__VAT_Only_Client_Sales_Invoice__c selVATRec : selectedVATRecList){
                        selectedAccList.add(selVATRec.aedCn7__Client_Account_Lookup__c);
                    }
                }
            }
            
            accListWrap = new List<AccountWrapper>();
    		System.debug('selectedAccList-->'+selectedAccList);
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