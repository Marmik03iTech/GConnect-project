public without sharing class EndUserSummaryPDFController {
    public List<aedCn7__Client_Sales_Invoice_Header__c> CSIList { get; set; }
    public Decimal totalNetAmount { get; set; }
    public Decimal totalVAT { get; set; }
    public Decimal totalGross { get; set; }

    public EndUserSummaryPDFController() {
        String accountId = ApexPages.currentPage().getParameters().get('accountId');
        
        if (accountId != null) {
            List<aed0n7__Analysis_1__c> relatedData  = new List<aed0n7__Analysis_1__c>();
            if(accountId == 'all'){
                relatedData = [SELECT Id FROM aed0n7__Analysis_1__c ];
            }else{
                relatedData = [SELECT Id FROM aed0n7__Analysis_1__c WHERE End_User_Account__c = :accountId];
            }
            
            List<Id> relatedDataIds = new List<Id>();
            for (aed0n7__Analysis_1__c record : relatedData) {
                relatedDataIds.add(record.Id);
            }
            if (!relatedDataIds.isEmpty()) {
                
                CSIList = [SELECT Id, Name, aedCn7__CL_Invoice_Date__c, G_Number__c,
                           aedCn7__Client_Account_Lookup__r.Name, aedCn7__CL_Analysis_1__r.Name,
                           Pay_Sheet__r.Driver_Role__c, Pay_Sheet__r.End_User__r.Name,
                           Pay_Sheet__r.Time_Period__r.Name, aedCn7__CL_Total_Net_Amount__c,
                           Pay_Sheet__r.Total_VAT__c
                           FROM aedCn7__Client_Sales_Invoice_Header__c
                           WHERE aedCn7__CL_Analysis_1__r.Id IN :relatedDataIds];
            }
            totalNetAmount = 0;
            totalVAT = 0;
            totalGross = 0;
            for (aedCn7__Client_Sales_Invoice_Header__c invoice : CSIList) {
                if (invoice.aedCn7__CL_Total_Net_Amount__c != null) {
                    totalNetAmount += invoice.aedCn7__CL_Total_Net_Amount__c;
                }
                if (invoice.Pay_Sheet__r.Total_VAT__c != null) {
                    totalVAT += invoice.Pay_Sheet__r.Total_VAT__c;
                }
                totalGross += (invoice.aedCn7__CL_Total_Net_Amount__c != null ? invoice.aedCn7__CL_Total_Net_Amount__c : 0) 
                            + (invoice.Pay_Sheet__r.Total_VAT__c != null ? invoice.Pay_Sheet__r.Total_VAT__c : 0);
            }

        }
    }
}