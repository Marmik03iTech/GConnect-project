public without sharing class EndUserSummaryPDFController {

    // List of client sales invoice headers
    public List<aedCn7__Client_Sales_Invoice_Header__c> CSIList { get; set; }

    // Wrapper list for grouping invoices by end user, depot, and time period
    public List<EndUserSummaryWrapper> wrapperList { get; set; }

    // Invoice metadata
    public String invoiceDate { get; set; }
    public List<Account> mainContractorList { get; set; }
    public String endUser { get; set; }
    public String depotName { get; set; }
    public String timePeriod { get; set; }
    public String mcName { get; set; }
    public String streetName { get; set; }
    public String cityName { get; set; }
    public String postCode { get; set; }

    // Final aggregated totals
    public Decimal fianlNetAmount { get; set; }
    public Decimal finalVAT { get; set; }
    public Decimal finalGross { get; set; }
    public Decimal finalDeduction { get; set; }
    public Decimal finalNotPayable { get; set; }

    // Consolidated records for the table in PDF
    public List<aedCn7__Client_Sales_Invoice_Header__c> tableRecordList { get; set; } 

    // Wrapper class for grouping invoice data
    public class EndUserSummaryWrapper {
        public String endUser { get; set; } 
        public String depot { get; set; }   
        public String timePeriod { get; set; } 

        public Decimal totalNetAmount { get; set; }
        public Decimal totalVAT { get; set; } 
        public Decimal totalGross { get; set; }
        public Decimal totalDeduction { get; set; }
        public Decimal totalNotPayable { get; set; }

        public List<aedCn7__Client_Sales_Invoice_Header__c> recordList { get; set; } 

        public EndUserSummaryWrapper() {
            this.totalNetAmount = 0;
            this.totalVAT = 0;
            this.totalGross = 0;
            this.totalNotPayable = 0;
            this.totalDeduction = 0;
            this.timePeriod = null;
            this.recordList = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        }
    }

    // Constructor: initializes controller and fetches invoice data
    public EndUserSummaryPDFController() {
        List<String> selectedTimePeriod = new List<String>();
        String selectedTimePeriodStr = ApexPages.currentPage().getParameters().get('selectedTimePeriod');
        String depotId = ApexPages.currentPage().getParameters().get('depotId');
        String payYear = ApexPages.currentPage().getParameters().get('payYear');
        String mainContractorId = ApexPages.currentPage().getParameters().get('selectedMainContractorId');

        fianlNetAmount = 0;
        finalVAT  = 0;
        finalGross  = 0;
        finalDeduction  = 0;
        finalNotPayable  = 0;
        tableRecordList = new List<aedCn7__Client_Sales_Invoice_Header__c>();
        invoiceDate = formatDate(Date.Today());

        if (selectedTimePeriodStr != null) {
            selectedTimePeriod = selectedTimePeriodStr.split(',');
        }

        // Fetch main contractor details
        if(mainContractorId != null){
            mainContractorList = [SELECT Id, Name, Depot_Name__c, BillingStreet, BillingCity, BillingPostalCode, End_User_Name__c  
                                  FROM Account WHERE Id = :mainContractorId LIMIT 1];
            if(!mainContractorList.isEmpty()){
                endUser = mainContractorList[0].End_User_Name__c;
                depotName = mainContractorList[0].Depot_Name__c;
                mcName = mainContractorList[0].Name;
                streetName = mainContractorList[0].BillingStreet;
                cityName = mainContractorList[0].BillingCity;
                postCode = mainContractorList[0].BillingPostalCode;
            }
        }

        // Fetch client sales invoice headers
        CSIList = [SELECT Id, Name, aedCn7__CL_Invoice_Date__c, Pay_Sheet__r.G_Number__c, Pay_Sheet__r.Pay_Date__c,
                           aedCn7__Client_Account_Lookup__r.Name, aedCn7__CL_Analysis_1__r.Name, aedCn7__Client_Account_Lookup__r.Role__c,
                           Pay_Sheet__r.Driver_Role__c, Pay_Sheet__r.End_User__r.Name, Pay_Sheet__r.Depot_Code__c,
                           Pay_Sheet__r.Time_Period__r.Name, aedCn7__CL_Total_Net_Amount__c, Pay_Sheet__r.Time_Period__c, 
                           Pay_Sheet__r.Total_VAT__c, Pay_Sheet__r.Total_Income_VAT__c, Pay_Sheet__r.Total_Deductions__c, 
                           Pay_Sheet__r.Net_Pay_Before_Fees__c, Pay_Sheet__r.Total_Income__c, Pay_Sheet__r.Total_Income_Gross__c,
                           aedCn7__CL_Account__c, Pay_Sheet__r.Total_Gross_Amount__c
                    FROM aedCn7__Client_Sales_Invoice_Header__c
                    WHERE Pay_Sheet__r.Depot_Code__c = :depotId
                          AND Pay_Sheet__r.Time_Period__c IN :selectedTimePeriod 
                          AND aedCn7__CL_Account__c =:mainContractorId
                          AND Pay_Sheet__r.Document_Summary__c = 'To be Processed'
                          AND CALENDAR_YEAR(Pay_Sheet__r.Pay_Date__c) = :Integer.valueOf(payYear)
                    ORDER BY Name, Pay_Sheet__r.Time_Period__c, aedCn7__CL_Invoice_Date__c
                    LIMIT 40000];

        // Group invoices into wrappers
        if(!CSIList.isEmpty()){
            Map<String, EndUserSummaryWrapper> groupedDataMap = new Map<String, EndUserSummaryWrapper>();
            for (aedCn7__Client_Sales_Invoice_Header__c invoice : CSIList) {
                String groupKey = invoice.Pay_Sheet__r.End_User__r.Name + ':' + invoice.aedCn7__CL_Analysis_1__r.Name + ':' + invoice.Pay_Sheet__r.Time_Period__r.Name;

                if (!groupedDataMap.containsKey(groupKey)) {
                    EndUserSummaryWrapper wrapper = new EndUserSummaryWrapper();
                    wrapper.endUser = invoice.Pay_Sheet__r.End_User__r.Name;
                    wrapper.depot = invoice.aedCn7__CL_Analysis_1__r.Name;
                    wrapper.timePeriod = invoice.Pay_Sheet__r.Time_Period__r.Name;
                    groupedDataMap.put(groupKey, wrapper);
                }

                EndUserSummaryWrapper currentWrapper = groupedDataMap.get(groupKey);
                currentWrapper.recordList.add(invoice);

                // Update wrapper totals
                if (invoice.aedCn7__CL_Total_Net_Amount__c != null) {
                    currentWrapper.totalNetAmount += invoice.Pay_Sheet__r.Total_Income__c;
                }
                if (invoice.Pay_Sheet__r.Total_Income_VAT__c != null) {
                    currentWrapper.totalVAT += invoice.Pay_Sheet__r.Total_Income_VAT__c;
                }
                if (invoice.Pay_Sheet__r.Total_Deductions__c != null) {
                    currentWrapper.totalDeduction += invoice.Pay_Sheet__r.Total_Deductions__c;
                }
                if (invoice.Pay_Sheet__r.Net_Pay_Before_Fees__c != null) {
                    currentWrapper.totalNotPayable += invoice.Pay_Sheet__r.Net_Pay_Before_Fees__c;
                }
                if (invoice.Pay_Sheet__r.Total_Gross_Amount__c != null) {
                    currentWrapper.totalGross += invoice.Pay_Sheet__r.Total_Gross_Amount__c;
                }
            }

            wrapperList = new List<EndUserSummaryWrapper>(groupedDataMap.values());

            // Update final totals and consolidate table records
            if(!wrapperList.isEmpty()){
                for(EndUserSummaryWrapper wrapperObj : wrapperList) {
                    if (wrapperObj.totalNetAmount != null) fianlNetAmount += wrapperObj.totalNetAmount;
                    if (wrapperObj.totalVAT != null) finalVAT += wrapperObj.totalVAT;
                    if (wrapperObj.totalGross != null) finalGross += wrapperObj.totalGross;
                    if (wrapperObj.totalDeduction != null) finalDeduction += wrapperObj.totalDeduction;
                    if (wrapperObj.totalNotPayable != null) finalNotPayable += wrapperObj.totalNotPayable;
                    if(wrapperObj.recordList.size() > 0){
                        tableRecordList.addAll(wrapperObj.recordList);    
                    }
                }
            }
        }
    }

    // Format date for PDF output
    private String formatDate(Date formatdate) {
        if (formatdate == null) return '';
        DateTime dt = DateTime.newInstance(formatdate.year(), formatdate.month(), formatdate.day());
        return dt.format('dd/MM/yyyy');
    }
}