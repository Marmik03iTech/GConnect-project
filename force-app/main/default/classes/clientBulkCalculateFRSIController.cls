public with sharing class clientBulkCalculateFRSIController {
	
    public List<Account> accList { get; set; }
    public static Boolean isErrorReturn{get;set;}
    public static String errorMessageReturn{get;set;}
    public integer invoicesCount {get;set;}
    public Date fromDate { get; set; }
    public Date toDate { get; set; }
    public ApexPages.StandardSetController stdCtrl;
    
    public clientBulkCalculateFRSIController(ApexPages.StandardSetController stdSetController) {
        stdCtrl = stdSetController;
        String filterID = stdSetController.getfilterId();
        accList = (List<Account>) stdSetController.getSelected();
        invoicesCount = accList.size();
        isErrorReturn = false;
    }

    public string bulkCalcFRSI(){
        List<Account> accObjList = [Select id,Name from Account where Id IN: accList WITH SECURITY_ENFORCED];
        clientBulkCalcFRSIBatch batchObj1 = new clientBulkCalcFRSIBatch(accObjList,fromDate,toDate);
        Id jobId1 = Database.executeBatch(batchObj1, 1);
        return errorMessageReturn;
    }
}