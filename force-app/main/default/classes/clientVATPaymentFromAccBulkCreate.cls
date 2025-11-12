public class clientVATPaymentFromAccBulkCreate {
	
    public List<Account> siList { get; set; }
    public String accID { get; set; }
    public Boolean isErrorReturn {get;set;}
    public static String errorMessageReturn{get;set;}
    public static integer siCount {get;set;}
    public ApexPages.StandardSetController stdCtrl;
  	
    public Date fromDate { get; set; }
    public Date toDate { get; set; }
    public String selectedPicklistValue { get; set; }
 	public String selectedJournalDescription { get; set; }
    public Decimal selectedAmount { get; set; } 
    
    public clientVATPaymentFromAccBulkCreate(ApexPages.StandardSetController stdSetController) {
        stdCtrl = stdSetController;
        String filterID = stdSetController.getfilterId();
        siList = (List<Account>) stdSetController.getSelected();
        siCount = siList.size();
        isErrorReturn = false;
        selectedAmount = 0;
    }
     
    public string generateKV(){
       List<Account> kiObjList = [Select id,Name from Account where Id IN: siList WITH SECURITY_ENFORCED];
       
       
       if(kiObjList.size() > 0){
            clientVATPaymentFromAccBatch batchObj1 = new clientVATPaymentFromAccBatch(kiObjList, fromDate, toDate);
            Id jobId1 = Database.executeBatch(batchObj1, 1);
       }
       return errorMessageReturn;
    }
}