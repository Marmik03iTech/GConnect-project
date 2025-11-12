public without sharing class EndUserVATSummaryPDFController {
    public List<aedCn7__Client_Sales_Invoice_Header__c> CSIList { get; set; }
    public List<EndUserSummaryWrapper> wrapperList { get; set; }
    public List<Account> mainContractorList { get; set; }
    public List<Account> endUserList { get; set; }
    public String endUser { get; set; }
    public String depotName { get; set; }
    public String mcName { get; set; }
    public String streetName { get; set; }
    public String cityName { get; set; }
    public String postCode { get; set; }
    public String invoiceDate { get; set; }
    public Decimal totalNetAmountSum { get; set; }
    public Decimal totalVatAmountSum { get; set; }
    public Decimal totalGrossAmountSum { get; set; }
    public Integer totalInvoiceSum { get; set; }
    
    public EndUserVATSummaryPDFController() {
        wrapperList = fetchEndUserVATSummary(); // Automatically fetch data when the page loads
    }
    
    public class EndUserSummaryWrapper {
        
        public Decimal totalVAT { get; set; } 
        public Decimal totalGross { get; set; }
        
        public String accountName { get; set; }
        public String GNumber { get; set; }
        public Integer invoiceCount { get; set; }
        public Decimal totalNetAmount { get; set; }
         
        
        public EndUserSummaryWrapper(String GNumber,String accName, Integer invoiceCount, Decimal net, Decimal vat, Decimal gross) {
            this.GNumber = GNumber;
            this.accountName = accName;
            this.invoiceCount = invoiceCount;
            this.totalNetAmount = net;
            this.totalVAT = vat;
            this.totalGross = gross;
        }
        
    }
    
    public List<EndUserSummaryWrapper> fetchEndUserVATSummary() {
        Map<String, EndUserSummaryWrapper> groupedDataMap = new Map<String, EndUserSummaryWrapper>();
        
        //String selectedTimePeriod = ApexPages.currentPage().getParameters().get('selectedTimePeriod');
        String accountId = ApexPages.currentPage().getParameters().get('accountId');
        String mainContractorId = ApexPages.currentPage().getParameters().get('selectedMainContractorId');
        
        invoiceDate = formatDate(Date.Today());
        
        totalNetAmountSum = 0; 
        totalVatAmountSum = 0; 
        totalGrossAmountSum = 0; 
        totalInvoiceSum = 0; 
        
        
        if (mainContractorId != null) {
            mainContractorList = [SELECT Id, Name, Depot_Name__c, BillingStreet, BillingCity, BillingPostalCode, End_User_Name__c FROM Account WHERE Id = :mainContractorId LIMIT 1];
            if (!mainContractorList.isEmpty()) {
                //endUser = mainContractorList[0].End_User_Name__c;
                depotName = mainContractorList[0].Depot_Name__c;
                mcName = mainContractorList[0].Name;
                streetName = mainContractorList[0].BillingStreet;
                cityName = mainContractorList[0].BillingCity;
                postCode = mainContractorList[0].BillingPostalCode;
            }
        }
        
        if (accountId != null) {
            endUserList = [SELECT Id, Name, Depot_Name__c, BillingStreet, BillingCity, BillingPostalCode, End_User_Name__c FROM Account WHERE Id = :accountId LIMIT 1];
            if (!endUserList.isEmpty()) {
                endUser = endUserList[0].Name;
            }else {
                endUser = 'All';
            }
        }
        
        if (accountId != null) {
            List<aed0n7__Analysis_1__c> relatedData = (accountId == 'all') ? 
                [SELECT Id FROM aed0n7__Analysis_1__c] : 
            [SELECT Id FROM aed0n7__Analysis_1__c WHERE End_User_Account__c = :accountId];
                
                List<Id> relatedDataIds = new List<Id>();
            for (aed0n7__Analysis_1__c record : relatedData) {
                relatedDataIds.add(record.Id);
            }
            
            wrapperList = new List<EndUserSummaryWrapper>();
            if (!relatedDataIds.isEmpty()) {
                CSIList = [
                    SELECT Id, Name, aedCn7__CL_Invoice_Date__c, G_Number__c, aedCn7__Client_Account_Lookup__c,
                    aedCn7__Client_Account_Lookup__r.Name, aedCn7__CL_Analysis_1__r.Name,
                    Pay_Sheet__r.Driver_Role__c, Pay_Sheet__r.End_User__r.Name,
                    Pay_Sheet__r.Time_Period__r.Name, aedCn7__CL_Total_Net_Amount__c,aedCn7__Client_Account_Lookup__r.Generate_ID__c,Pay_Sheet__r.Total_Income__c,
                    Pay_Sheet__r.Total_VAT__c, Pay_Sheet__r.Total_Deductions__c, Pay_Sheet__r.Net_Pay_Before_Fees__c
                    FROM aedCn7__Client_Sales_Invoice_Header__c
                    WHERE aedCn7__CL_Analysis_1__r.Id IN :relatedDataIds order by aedCn7__Client_Account_Lookup__r.Name
                ];
                
                Map<Id, EndUserSummaryWrapper> accountSummaryMap = new Map<Id, EndUserSummaryWrapper>();
                
                if (!CSIList.isEmpty()) {
                    for (aedCn7__Client_Sales_Invoice_Header__c invoice : CSIList) {
                        Id accId = invoice.aedCn7__Client_Account_Lookup__c;
                        String accName = invoice.aedCn7__Client_Account_Lookup__r.Name;
                        String GNumber = invoice.aedCn7__Client_Account_Lookup__r.Generate_ID__c;
                        Decimal netAmount = (invoice.Pay_Sheet__r.Total_Income__c != null) ? invoice.Pay_Sheet__r.Total_Income__c : 0;
                        Decimal vatAmount = netAmount * 0.2;  // 20% VAT
                        Decimal grossAmount = netAmount + vatAmount; 
                        
                        if (!accountSummaryMap.containsKey(accId)) {
                            accountSummaryMap.put(accId, new EndUserSummaryWrapper(GNumber,accName, 0, 0, 0, 0));
                        }
                        
                        EndUserSummaryWrapper summary = accountSummaryMap.get(accId);
                        summary.invoiceCount += 1;
                        summary.totalNetAmount += netAmount;
                        summary.totalVAT += vatAmount;
                        summary.totalGross += grossAmount;
                        totalNetAmountSum += netAmount;
                        totalVatAmountSum += vatAmount;
                        totalGrossAmountSum += grossAmount;
                        totalInvoiceSum += 1;
                    }
                    wrapperList.addAll(accountSummaryMap.values());
                }  
                
            }
        }
        return wrapperList;
    }
    
    private String formatDate(Date formatdate) {
        if (formatdate == null) return '';
        DateTime dt = DateTime.newInstance(formatdate.year(), formatdate.month(), formatdate.day());
        
        return dt.format('dd/MM/yyyy');
    }
}