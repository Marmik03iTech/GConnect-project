public class clientPSBankTransferFromKIBulkCreate {
	
    public List<aedCn7__Client_Sales_Invoice_Header__c> siList { get; set; }
    public Boolean isErrorReturn {get;set;}
    public static String errorMessageReturn{get;set;}
    public static integer siCount {get;set;}
    public ApexPages.StandardSetController stdCtrl;
  	
    public Date selectedDate { get; set; }
    public String selectedPicklistValue { get; set; }
 	public String selectedJournalDescription { get; set; }
    
    public List<SelectOption> getItems() {
        List<SelectOption> options = new List<SelectOption>();
        
        // Fetch the default bank account based on the UID field
        aed0n7__Chart_Of_Accounts__c defaultBankAccount = [
            SELECT Id, Name 
            FROM aed0n7__Chart_Of_Accounts__c 
            WHERE aed0n7__Nominal_Account_UID__c = '7600' 
            LIMIT 1
        ];
        
        // Query all available bank accounts
        List<aed0n7__Chart_Of_Accounts__c> bankAccounts = [
            SELECT Id, Name 
            FROM aed0n7__Chart_Of_Accounts__c 
            WHERE aed0n7__Reporting_Class__c = 'Cash & Bank' 
            WITH SECURITY_ENFORCED
        ];
        
        // Populate the options and set the default value
        for (aed0n7__Chart_Of_Accounts__c c : bankAccounts) {
            options.add(new SelectOption(c.Id, c.Name));
            
            // If this is the default record, assign it to selectedPicklistValue
            if (defaultBankAccount != null && c.Id == defaultBankAccount.Id) {
                selectedPicklistValue = c.Id;
            }
        }
        
        return options;
    }
    
    public clientPSBankTransferFromKIBulkCreate(ApexPages.StandardSetController stdSetController) {
        stdCtrl = stdSetController;
        String filterID = stdSetController.getfilterId();
        siList = (List<aedCn7__Client_Sales_Invoice_Header__c>) stdSetController.getSelected();
        siCount = siList.size();
        isErrorReturn = false;
        
        List<aedCn7__Client_Sales_Invoice_Header__c> paysheetObjList = [Select id,Name from aedCn7__Client_Sales_Invoice_Header__c where Id IN: siList WITH SECURITY_ENFORCED];
		
    }
     
    public string generateKT(){
       List<aedCn7__Client_Sales_Invoice_Header__c> kiSelectedObjList = [Select id,Name,Pay_Sheet__r.G_Number__c, Pay_Sheet__r.Time_Period__c, Pay_Sheet__r.Main_Contractor__c, Pay_Sheet__r.Pay_Date__c,
                                                                         Pay_Sheet__r.Depot_Code__c from aedCn7__Client_Sales_Invoice_Header__c where Id IN: siList AND aedCn7__CL_Posting_Status__c =: 'Posted'  WITH SECURITY_ENFORCED];
       
        // Step 1: Prepare a map to track unique combinations of G_Number, Time_Period, Main_Contractor
        Map<String, Set<String>> uniqueDepotMap = new Map<String, Set<String>>();
        Set<String> processedKeys = new Set<String>();  // To keep track of processed combinations
        List<Id> paysheetIDList = new List<Id>();       // To store paysheets that will undergo transaction creation
        
        // Step 2: Query all relevant Pay_Sheet__c records at once
        List<aedCn7__Client_Sales_Invoice_Header__c> kiList = [
            SELECT Id, Pay_Sheet__r.G_Number__c, Pay_Sheet__r.Time_Period__c, Pay_Sheet__r.Main_Contractor__c, Pay_Sheet__r.Depot_Code__c, Client_BT_Created__c, Pay_Sheet__r.Pay_Date__c
            FROM aedCn7__Client_Sales_Invoice_Header__c
            WHERE Client_BT_Created__c = false
        ];
        
        // Step 3: Create a map of G_Number, Time_Period, Main_Contractor to Depot_Code__c combinations
        for (aedCn7__Client_Sales_Invoice_Header__c kiObj : kiSelectedObjList) {
            String payYear = (kiObj.Pay_Sheet__r.Pay_Date__c != null) ? String.valueOf(kiObj.Pay_Sheet__r.Pay_Date__c.year()) : '';
            String key = kiObj.Pay_Sheet__r.G_Number__c + '-' + kiObj.Pay_Sheet__r.Time_Period__c + '-' + kiObj.Pay_Sheet__r.Main_Contractor__c + '-' + payYear;
            
            system.debug('key: '+kiObj.Pay_Sheet__r.Main_Contractor__c);
            
            if (!uniqueDepotMap.containsKey(key)) {
                uniqueDepotMap.put(key, new Set<String>());
                system.debug('uniqueDepotMap: '+uniqueDepotMap);
            }
        
            // Add depot code to the set for that combination
            uniqueDepotMap.get(key).add(kiObj.Pay_Sheet__r.Depot_Code__c);
        }
        
        // Step 4: Check for existing Fee_Invoice_created__c = true records for each combination
        // Query all records where Fee_Invoice_created__c = true for the same G_Number__c, Time_Period__c, and Main_Contractor
        Map<String, Boolean> transactionExistMap = new Map<String, Boolean>();
        for (aedCn7__Client_Sales_Invoice_Header__c ki : [
            SELECT Pay_Sheet__r.G_Number__c, Pay_Sheet__r.Time_Period__c, Pay_Sheet__r.Main_Contractor__c, Pay_Sheet__r.Pay_Date__c
            FROM aedCn7__Client_Sales_Invoice_Header__c
            WHERE Client_BT_Created__c = true
        ]) {
            String payYear = (ki.Pay_Sheet__r.Pay_Date__c != null) ? String.valueOf(ki.Pay_Sheet__r.Pay_Date__c.year()) : '';
            String key = ki.Pay_Sheet__r.G_Number__c + '-' + ki.Pay_Sheet__r.Time_Period__c + '-' + ki.Pay_Sheet__r.Main_Contractor__c + '-' + payYear;
            transactionExistMap.put(key, true);  // Mark that a transaction exists for this combination
        }
        
        // Step 5: Process the paysheets and determine if a transaction should be created
        for (aedCn7__Client_Sales_Invoice_Header__c kiObj : kiList) {
            String payYear = (kiObj.Pay_Sheet__r.Pay_Date__c != null) ? String.valueOf(kiObj.Pay_Sheet__r.Pay_Date__c.year()) : '';
            String key = kiObj.Pay_Sheet__r.G_Number__c + '-' + kiObj.Pay_Sheet__r.Time_Period__c + '-' + kiObj.Pay_Sheet__r.Main_Contractor__c + '-' + payYear;
        
            // Skip if a transaction already exists for this combination
            if (transactionExistMap.containsKey(key)) {
                System.debug('Transaction already created for combination: ' + key + ', skipping paysheet: ' + kiObj.Id);
                continue;
            }
        	system.debug('uniqueDepotMap.get(key): '+uniqueDepotMap.get(key));
            
            if (uniqueDepotMap.containsKey(key) && uniqueDepotMap.get(key) != null) {
                // Step 6: Handle cases where there are multiple Depot_Code__c values for this combination
                if (uniqueDepotMap.get(key).size() > 1 && !processedKeys.contains(key)) {
                    // Process the first record for this combination
                    paysheetIDList.add(kiObj.Pay_Sheet__r.Id);
                    processedKeys.add(key);  // Mark this combination as processed
                }
                // If only one depot code, process directly
                else if (uniqueDepotMap.get(key).size() == 1 && !processedKeys.contains(key)) {
                    paysheetIDList.add(kiObj.Pay_Sheet__r.Id);
                    processedKeys.add(key);  // Mark this combination as processed
                }
            }
        }

        List<aedCn7__Client_Sales_Invoice_Header__c> reducedKIList = [Select Id, Name from aedCn7__Client_Sales_Invoice_Header__c where Pay_Sheet__c IN: paysheetIDList WITH SECURITY_ENFORCED];
       
        Set<Id> reducedKISet = new Set<Id>();
        List<aedCn7__Client_Sales_Invoice_Header__c> missingKIList = new List<aedCn7__Client_Sales_Invoice_Header__c>();
       
        // Add all the IDs from the reducedPaysheetList to the set
        for (aedCn7__Client_Sales_Invoice_Header__c ki : reducedKIList) {
            reducedKISet.add(ki.Id);
        }

    	// Get the Pay_Sheet__c records from clientAllSelectedPaysheetList that are not in reducedPaysheetList
        for (aedCn7__Client_Sales_Invoice_Header__c ki : kiSelectedObjList) {
            if (!reducedKISet.contains(ki.Id)) {
                missingKIList.add(ki);
            }
        }
        
       if(reducedKIList.size() > 0){
            clientPSBankTransferFromKIBatch batchObj1 = new clientPSBankTransferFromKIBatch(reducedKIList,missingKIList,selectedDate,selectedPicklistValue,selectedJournalDescription);
            Id jobId1 = Database.executeBatch(batchObj1, 1);
       }
       return errorMessageReturn;
    }
}