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
        System.debug('paysheetList-->'+JSON.Serialize(paysheetList));
        list<Pay_Sheet__c> paysheetList = [SELECT Id, Name, Client_Account__r.Generate_ID__c, Client_Account__c, G_Number__c, Depot_Code__c from Pay_Sheet__c where ID IN: paysheetList WITH SECURITY_ENFORCED];
		System.debug('paysheetList-->'+JSON.Serialize(paysheetList));
        List<Id> paysheetIDList = new List<Id>();
        
        for(Pay_Sheet__c paysheetObj : paysheetList){
            if(paysheetObj.G_Number__c != paysheetObj.Client_Account__r.Generate_ID__c){
                continue;
            }
            paysheetIDList.add(paysheetObj.Id);
        }
        System.debug('paysheetIDList-->'+JSON.Serialize(paysheetIDList));
        paysheetList = [SELECT Id, Name, Client_Account__r.Generate_ID__c, Client_Account__c, G_Number__c, Depot_Code__c from Pay_Sheet__c where ID IN: paysheetIDList WITH SECURITY_ENFORCED];
        clientPaysheetTransactionsBatch batchObj1 = new clientPaysheetTransactionsBatch(paysheetList, 'KI');
        String errorMessageReturn  = Database.executeBatch(batchObj1, 1);

    }
    
    public void postClientFeeSI(){
        System.debug('paysheetList-->'+JSON.Serialize(paysheetList));
        list<Pay_Sheet__c> paysheetListSelected = [SELECT Id, Name, Charge_Fee__c, Pay_Date__c, Main_Contractor__c,Time_Period__c, Sales_Invoice_created__c,Client_Account__r.Generate_ID__c, Client_Account__c, G_Number__c, Depot_Code__c, Below_Minimum_Treshold__c from Pay_Sheet__c where ID IN: paysheetList AND Sales_Invoice_created__c =: true WITH SECURITY_ENFORCED ]; //AND Below_Minimum_Treshold__c = false WITH SECURITY_ENFORCED];
        Map<String, Set<String>> Gnum_DepotCodeMap = new Map<String, Set<String>>();
        
        // Initialize the lists and maps
        List<Id> paysheetIDList = new List<Id>();  // Paysheets selected for transaction creation
        List<Id> unprocessedPaysheetList = new List<Id>();  // Paysheets that were selected but not processed
        Map<String, Set<String>> uniqueDepotMap = new Map<String, Set<String>>();
        Set<String> processedKeys = new Set<String>();  // To keep track of processed combinations
        
        // Step 1: Query all relevant Pay_Sheet__c records
        List<Pay_Sheet__c> paysheetList1 = [
            SELECT Id, G_Number__c, Time_Period__c, Main_Contractor__c, Depot_Code__c, Fee_Invoice_created__c, Sales_Invoice_created__c, Pay_Date__c, Charge_Fee__c
            FROM Pay_Sheet__c
            WHERE Fee_Invoice_created__c = false AND Sales_Invoice_created__c = true and ID IN: paysheetList and Charge_Fee__c =: true // Filtering based on KI being true
        ];
        System.debug('paysheetList1-->'+JSON.Serialize(paysheetList1));
        // Step 2: Create a map of G_Number, Time_Period, Main_Contractor to Depot_Code__c combinations
        for (Pay_Sheet__c paysheetObj : paysheetList1) {
            String payYear = (paysheetObj.Pay_Date__c != null) ? String.valueOf(paysheetObj.Pay_Date__c.year()) : '';
            String key = paysheetObj.G_Number__c + '-' + paysheetObj.Time_Period__c + '-' + paysheetObj.Main_Contractor__c + '-' + payYear;
            
            if (!uniqueDepotMap.containsKey(key)) {
                uniqueDepotMap.put(key, new Set<String>());
            }
        
            // Add depot code to the set for that combination
            uniqueDepotMap.get(key).add(paysheetObj.Depot_Code__c);
        }
        
        // Step 3: Check for existing Fee_Invoice_created__c = true records for each combination
        Map<String, Boolean> transactionExistMap = new Map<String, Boolean>();
        for (Pay_Sheet__c paysheet : [
            SELECT G_Number__c, Time_Period__c, Main_Contractor__c, Pay_Date__c
            FROM Pay_Sheet__c
            WHERE Fee_Invoice_created__c = true
        ]) {
            String payYear = (paysheet.Pay_Date__c != null) ? String.valueOf(paysheet.Pay_Date__c.year()) : '';
			String key = paysheet.G_Number__c + '-' + paysheet.Time_Period__c + '-' + paysheet.Main_Contractor__c + '-' + payYear;
            transactionExistMap.put(key, true);  // Mark that a transaction exists for this combination
        }
        System.debug('transactionExistMap-->'+JSON.Serialize(transactionExistMap));
        // Step 4: Process the paysheets and determine if a transaction should be created
        for (Pay_Sheet__c paysheetObj : paysheetList1) {
            String payYear = (paysheetObj.Pay_Date__c != null) ? String.valueOf(paysheetObj.Pay_Date__c.year()) : '';
            String key = paysheetObj.G_Number__c + '-' + paysheetObj.Time_Period__c + '-' + paysheetObj.Main_Contractor__c + '-' + payYear;
        
            // If a transaction already exists for this combination, skip it
            if (transactionExistMap.containsKey(key)) {
                System.debug('Transaction already created for combination: ' + key + ', skipping paysheet: ' + paysheetObj.Id);
                continue;
            }
        
            // Step 5: Handle cases where there are multiple Depot_Code__c values for this combination
            if (uniqueDepotMap.get(key).size() > 1 && !processedKeys.contains(key)) {
                paysheetIDList.add(paysheetObj.Id);  // Add the paysheet to the list for processing
                processedKeys.add(key);  // Mark this combination as processed
            }
            // If only one depot code, process directly
            else if (uniqueDepotMap.get(key).size() == 1 && !processedKeys.contains(key)) {
                paysheetIDList.add(paysheetObj.Id);  // Add the paysheet to the list for processing
                processedKeys.add(key);  // Mark this combination as processed
            }
        }
        
        // Step 6: Identify the selected paysheets that are **not processed**
        for (Pay_Sheet__c paysheetObj : [SELECT Id, G_Number__c, Time_Period__c, Main_Contractor__c, Depot_Code__c, Fee_Invoice_created__c, Sales_Invoice_created__c, Pay_Date__c, Charge_Fee__c
            FROM Pay_Sheet__c
            WHERE Fee_Invoice_created__c = false AND Sales_Invoice_created__c = true and ID IN: paysheetList and Charge_Fee__c =: false]) {
            if (!paysheetIDList.contains(paysheetObj.Id)) {
                unprocessedPaysheetList.add(paysheetObj.Id);  // These are selected but not processed
            }
        }
        
        // Step 7: Query the paysheets for batch processing (the ones selected for transaction creation)
        List<Pay_Sheet__c> paysheetListBatch = [
            SELECT Id, Name
            FROM Pay_Sheet__c
            WHERE Id IN :paysheetIDList
            WITH SECURITY_ENFORCED
        ];
        
        // Query the unprocessed paysheet records
        List<Pay_Sheet__c> unprocessedPaysheetBatch = [
            SELECT Id, Name
            FROM Pay_Sheet__c
            WHERE Id IN :unprocessedPaysheetList
            WITH SECURITY_ENFORCED
        ];
        System.debug('paysheetIDList-->'+JSON.Serialize(paysheetIDList));
        // Debug the contents of both lists (optional)
        System.debug('Paysheet List for transaction creation: ' + paysheetIDList);
        System.debug('Unprocessed Selected Paysheets: ' + unprocessedPaysheetList);
        
        // Execute the batch for both lists (unprocessed and selected paysheets)
        if (!paysheetListBatch.isEmpty() || !unprocessedPaysheetBatch.isEmpty()) {
            clientPaysheetCalcNRFITransactionsBatch batchObj1 = new clientPaysheetCalcNRFITransactionsBatch(paysheetListBatch, unprocessedPaysheetBatch, 'FI');
            Id jobId1 = Database.executeBatch(batchObj1, 1);  // Execute the batch job
            System.debug('Batch Job for unprocessed paysheets submitted. Job ID: ' + jobId1);
        } else {
            System.debug('No paysheets found for transaction creation or further processing.');
        }

    }
    
    /*public void postClientCI(){
    	clientPaysheetTransactionsBatch batchObj1 = new clientPaysheetTransactionsBatch(paysheetList, 'CI');
        Id jobId1 = Database.executeBatch(batchObj1, 1);    
    }*/
}