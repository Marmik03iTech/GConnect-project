public class clientPaysheetController {
 	public List<Pay_Sheet__c> paysheetList { get; set; }
    public static String paysheetObjName {get;set;}
    public static Boolean isErrorReturn{get;set;}
    public static String errorMessageReturn{get;set;}
    public static integer paysheetsCount {get;set;}
    
    
    ApexPages.StandardSetController controller;
    
    public clientPaysheetController(ApexPages.StandardSetController stdSetController) {
        this.controller = controller;
        paysheetList = (List<Pay_Sheet__c>) stdSetController.getSelected();
        paysheetsCount = paysheetList.size();
    }
    
    public void  postClientSI(){
        list<Pay_Sheet__c> paysheetList = [SELECT Id, Name, Client_Account__r.Generate_ID__c, Client_Account__c, G_Number__c, Depot_Code__c from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED];
		List<Id> paysheetIDList = new List<Id>();
        
        for(Pay_Sheet__c paysheetObj : paysheetList){
            if(paysheetObj.G_Number__c != paysheetObj.Client_Account__r.Generate_ID__c){
                continue;
            }
            paysheetIDList.add(paysheetObj.Id);
        }
        
        paysheetList = [SELECT Id, Name, Client_Account__r.Generate_ID__c, Client_Account__c, G_Number__c, Depot_Code__c from Pay_Sheet__c where ID IN: paysheetIDList WITH SECURITY_ENFORCED];
        clientPaysheetTransactionsBatch batchObj1 = new clientPaysheetTransactionsBatch(paysheetList, 'KI');
        String errorMessageReturn  = Database.executeBatch(batchObj1, 1);

    }
    
    public void postClientFeeSI(){
        list<Pay_Sheet__c> paysheetList = [SELECT Id, Name, Sales_Invoice_created__c,Client_Account__r.Generate_ID__c, Client_Account__c, G_Number__c, Depot_Code__c, Below_Minimum_Treshold__c from Pay_Sheet__c where ID IN: paysheetList AND Below_Minimum_Treshold__c = false WITH SECURITY_ENFORCED];
        Map<String, Set<String>> Gnum_DepotCodeMap = new Map<String, Set<String>>();
        
        for(Pay_Sheet__c paysheetObj : paysheetList){
            if(paysheetObj.G_Number__c != paysheetObj.Client_Account__r.Generate_ID__c){
                if(!paysheetObj.Sales_Invoice_created__c){
                	continue;
            	}
            }
            if (!Gnum_DepotCodeMap.containsKey(paysheetObj.G_Number__c)) {
                Gnum_DepotCodeMap.put(paysheetObj.G_Number__c, new Set<String>());
            }
            Gnum_DepotCodeMap.get(paysheetObj.G_Number__c).add(paysheetObj.Depot_Code__c);
        }
        system.debug('Gnum_DepotCodeMap: '+Gnum_DepotCodeMap);
        List<Id> paysheetIDList = new List<Id>();
        List<String> GnumRecordedList = new List<String>();
        
        for(Pay_Sheet__c paysheetObj : paysheetList){
            if(Gnum_DepotCodeMap.get(paysheetObj.G_Number__c) != null){
                if(Gnum_DepotCodeMap.get(paysheetObj.G_Number__c).size() == 1){
                   paysheetIDList.add(paysheetObj.Id);
                }
                else if(Gnum_DepotCodeMap.get(paysheetObj.G_Number__c).size() > 1){
                    if(!GnumRecordedList.contains(paysheetObj.G_Number__c)){
                        GnumRecordedList.add(paysheetObj.G_Number__c);
                        paysheetIDList.add(paysheetObj.Id);
                    }
                }
            }
        }
        
        
        List<Pay_Sheet__c> paysheetListBatch = [Select Id, Name from Pay_Sheet__c where Id IN: paysheetIDList WITH SECURITY_ENFORCED];
        
    	clientPaysheetTransactionsBatch batchObj1 = new clientPaysheetTransactionsBatch(paysheetListBatch, 'FI');
        Id jobId1 = Database.executeBatch(batchObj1, 1);    
    }
    
    /*public void postClientCI(){
    	clientPaysheetTransactionsBatch batchObj1 = new clientPaysheetTransactionsBatch(paysheetList, 'CI');
        Id jobId1 = Database.executeBatch(batchObj1, 1);    
    }*/
}