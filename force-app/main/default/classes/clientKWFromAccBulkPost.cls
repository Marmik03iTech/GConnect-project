public class clientKWFromAccBulkPost {
	
    public List<Account> siList { get; set; }
    public String accID { get; set; }
    public Boolean isErrorReturn {get;set;}
    public static String errorMessageReturn{get;set;}
    public static integer siCount {get;set;}
    public ApexPages.StandardSetController stdCtrl;
  	
    public Date selectedDate { get; set; }
    public String selectedPicklistValue { get; set; }
 	public String selectedJournalDescription { get; set; }
    public Decimal selectedAmount { get; set; } 
    
    Decimal debit = 0.00;
    Decimal credit = 0.00;
    Decimal total = 0.00;
    
    public List<SelectOption> getItems() {
        List<SelectOption> options = new List<SelectOption>();
        
        // Fetch the default bank account based on the UID field
        aed0n7__Chart_Of_Accounts__c defaultBankAccount = [
            SELECT Id, Name 
            FROM aed0n7__Chart_Of_Accounts__c 
            WHERE aed0n7__Nominal_Account_UID__c = '9880' 
            LIMIT 1
        ];
        
        // Query all available bank accounts
        List<aed0n7__Chart_Of_Accounts__c> bankAccounts = [
            SELECT Id, Name 
            FROM aed0n7__Chart_Of_Accounts__c 
            WHERE aed0n7__Reporting_Class__c = 'Cash & Bank'
            or aed0n7__Reporting_Class__c =: 'Cash Payments'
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
    
    public clientKWFromAccBulkPost(ApexPages.StandardSetController stdSetController) {
        stdCtrl = stdSetController;
        String filterID = stdSetController.getfilterId();
        siList = (List<Account>) stdSetController.getSelected();
        siCount = siList.size();
        isErrorReturn = false;
        selectedAmount = 0;
        
        List<Account> accList = [Select Id, Name from Account where Id IN: siList  WITH SECURITY_ENFORCED];
        List<aed0n7__Ledger_Entry__c> leList = [Select Id, Name,aed0n7__Debit__c, aed0n7__Credit__c, aedCn7__Client_Account__c, aed0n7__Nominal_Code_Name__c from aed0n7__Ledger_Entry__c where aedCn7__Client_Account__c  IN: accList and 
                                        aed0n7__Nominal_Code_Name__c like '%Company%' WITH SECURITY_ENFORCED];
        
        system.debug('accID: '+accID);
        system.debug('leList: '+leList.size());
        
        for(aed0n7__Ledger_Entry__c le : leList){
        	debit += (le.aed0n7__Debit__c != null) ? le.aed0n7__Debit__c : 0;
            credit += (le.aed0n7__Credit__c != null) ? le.aed0n7__Credit__c : 0;
		}
        selectedAmount = debit - credit;
        total = selectedAmount;
    }
     
    public string generateKW(){
       List<Account> kiObjList = [Select id,Name from Account where Id IN: siList WITH SECURITY_ENFORCED];
       
	if(selectedAmount > total){
               isErrorReturn = true;
               errorMessageReturn = 'Amount greater';
               return errorMessageReturn;
    }
        
       if(kiObjList.size() > 0){
            aedCn7.clientCompAccWithdrawalFromAccBatch batchObj1 = new aedCn7.clientCompAccWithdrawalFromAccBatch(kiObjList,selectedDate,selectedPicklistValue,selectedJournalDescription, selectedAmount);
            Id jobId1 = Database.executeBatch(batchObj1, 1);
       }
       return errorMessageReturn;
    }
}