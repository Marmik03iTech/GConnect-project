global with sharing class clientPSBankTransferFromKIBatch implements Database.Batchable<sObject>,Database.stateful {  
	
    List<aedCn7__Client_Sales_Invoice_Header__c> siList = new List<aedCn7__Client_Sales_Invoice_Header__c>();
    List<aedCn7__Client_Sales_Invoice_Header__c> missingKIList = new List<aedCn7__Client_Sales_Invoice_Header__c>();
    public Date paymentDate { get; set; }
    public String bankAccount { get; set; }
    public String journalDescription { get; set; }
    
    Organization org = [SELECT Id,Name FROM Organization where id=:UserInfo.getOrganizationId() limit 1];
    
    String orgName = org.Name;
    String orgId  = org.Id;
    
     global  clientPSBankTransferFromKIBatch(List<aedCn7__Client_Sales_Invoice_Header__c> reducedCsihList, List<aedCn7__Client_Sales_Invoice_Header__c> missingKI, Date selectedDate, String selectedPicklistValue, String selectedJournalDescription) {
        siList = reducedCsihList;
        missingKIList = missingKI;
        paymentDate = selectedDate; 
        bankAccount = selectedPicklistValue;
        journalDescription = selectedJournalDescription;
        initialize();
    }
    
    global void initialize(){
        
    }
   
    global Database.QueryLocator start(Database.BatchableContext BC) {
      String query = 'Select id,Name,aedCn7__End_User__c,Pay_Sheet__r.Below_Minimum_Treshold__c,Pay_Sheet__r.Generate_Product_Gross_Amount__c,Pay_Sheet__r.Total_Income_VAT__c,aedCn7__Client_Account_Lookup__r.aedCn7__VAT_Registered__c,aedCn7__Client_Account_Lookup__r.aedCn7__Client_VAT_Number__c,Pay_Sheet__r.Net_Pay_Before_Fees__c,Pay_Sheet__r.Total_Gross_Amount__c,Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c,aedCn7__CL_Total_Tax_Payable__c,aedCn7__CL_Analysis_1__c,aedCn7__CL_Analysis_2__c,aedCn7__CL_Account__c,aedCn7__Client_Account_Lookup__c from aedCn7__Client_Sales_Invoice_Header__c Where ID IN:siList ';   
      return Database.getQueryLocator(query);  
    }
   
    global void execute(Database.BatchableContext BC, List<aedCn7__Client_Sales_Invoice_Header__c> clientSIList) {	
       
        clientPSBankTransferFromKIPosting KPClass = new clientPSBankTransferFromKIPosting();
        KPClass.createKT(clientSIList,paymentDate, bankAccount, journalDescription);
    }
    
    global void finish(Database.BatchableContext BC) {
     	clientPSDuplicateBankTransferFromKIBatch batchObj1 = new clientPSDuplicateBankTransferFromKIBatch(missingKIList,paymentDate,bankAccount,journalDescription);
        Id jobId1 = Database.executeBatch(batchObj1, 1);
    }
}