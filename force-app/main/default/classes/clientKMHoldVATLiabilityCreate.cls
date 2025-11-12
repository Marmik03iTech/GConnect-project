public class clientKMHoldVATLiabilityCreate {
	
    public List<Pay_Sheet__c> paysheetList { get; set; }
    public Boolean isErrorReturn {get;set;}
    public static String errorMessageReturn{get;set;}
    public static integer paymentsCount {get;set;}
    public ApexPages.StandardSetController stdCtrl;
  	
    public Date selectedDate { get; set; }
    public String selectedPicklistValue { get; set; }
 	public String selectedJournalDescription { get; set; }
    
    
    public List<SelectOption> getItems() {
            List<SelectOption> options = new List<SelectOption>();
            for (aed0n7__Chart_Of_Accounts__c c : [select id, name from aed0n7__Chart_Of_Accounts__c WITH SECURITY_ENFORCED]) { 
            	options.add(new SelectOption(c.id, c.name ));  
        	}  
            return options;
    }
    
    public clientKMHoldVATLiabilityCreate(ApexPages.StandardSetController stdSetController) {
        stdCtrl = stdSetController;
        String filterID = stdSetController.getfilterId();
        paysheetList = (List<Pay_Sheet__c>) stdSetController.getSelected();
        paymentsCount = paysheetList.size();
        isErrorReturn = false;
        
        List<Pay_Sheet__c> paysheetObjList = [Select id,Name from Pay_Sheet__c where Id IN: paysheetList WITH SECURITY_ENFORCED];
		
        for(Pay_Sheet__c paysheetObj : paysheetObjList){
           
        }
    }
     
    public string generateKM(){
       List<Pay_Sheet__c> paysheetObjList = [Select id,Name,Fee_Invoice_created__c from Pay_Sheet__c where Id IN: paysheetList and Pay_back_VAT_Liability_Created__c = false  WITH SECURITY_ENFORCED];
       
       
       if(paysheetObjList.size() > 0){
            clientKMHoldVATLiabilityBatch batchObj1 = new clientKMHoldVATLiabilityBatch(paysheetObjList,selectedDate,selectedPicklistValue,selectedJournalDescription);
            Id jobId1 = Database.executeBatch(batchObj1, 1);
       }
       return errorMessageReturn;
    }
}