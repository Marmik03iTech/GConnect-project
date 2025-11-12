public with sharing class clientCreateVatOnlyInvFromAccController {
	
    public List<Account> accList { get; set; }
    public static Boolean isErrorReturn{get;set;}
    public static String errorMessageReturn{get;set;}
    public integer invoicesCount {get;set;}
    
    public ApexPages.StandardSetController stdCtrl;
    
    public clientCreateVatOnlyInvFromAccController(ApexPages.StandardSetController stdSetController) {
        stdCtrl = stdSetController;
        String filterID = stdSetController.getfilterId();
        accList = (List<Account>) stdSetController.getSelected();
        invoicesCount = accList.size();
        isErrorReturn = false;
    }

    public string bulkCalcFRSI(){
        List<Account> accObjList = [Select id,Name from Account where Id IN: accList AND (aedCn7__VAT_Registered__c = 'Not Registered' OR aedCn7__VAT_Registered__c = 'Registration Pending')  WITH SECURITY_ENFORCED];
        clientCreateVatOnlyInvFromAccBatch batchObj1 = new clientCreateVatOnlyInvFromAccBatch(accObjList);
        Id jobId1 = Database.executeBatch(batchObj1, 1);
        return errorMessageReturn;
    }
}