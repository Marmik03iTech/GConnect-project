public class FinalRevisedSummaryPDFController {
    
    public List<AggregatedResult> aggregatedResults { get; private set; }
    public Decimal grandTotalNetAmount { get; private set; }
    public Decimal grandTotalVat { get; private set; }
    public Decimal grandTotalAmount { get; private set; }
    
    
    public FinalRevisedSummaryPDFController(ApexPages.StandardSetController controller) {
        
        aggregatedResults = new List<AggregatedResult>();
        grandTotalNetAmount = 0;
        grandTotalVat = 0;
        grandTotalAmount = 0;
        aggregateData();
    }
    // Wrapper class for end user aggregation
    public class AggregatedResult {
        public String endUserName { get; set; }
        public List<AnalysisWrapper> analysisList { get; set; }
        public Decimal totalNetAmount { get; set; }
        public Decimal totalVat { get; set; }
        public Decimal totalAmount { get; set; }
        public String DspName { get; set; }
        public String payDate { get; set; }
        public String week { get; set; }
        public String weekDescription { get; set; }
        
        public AggregatedResult(String endUserName,String payDate, String DspName, String week, String weekDescription) {
            this.endUserName = endUserName;
            this.analysisList = new List<AnalysisWrapper>();
            this.totalNetAmount = 0;
            this.totalVat = 0;
            this.totalAmount = 0;
            this.payDate = payDate;
            this.DspName = DspName;
            this.week = week;
            this.weekDescription = weekDescription;
        }
    }
    
    // Wrapper class for individual analysis lines
    public class AnalysisWrapper {
        public String analysisName { get; set; }
        public Decimal totalNetAmount { get; set; }
        public Decimal vat { get; set; }
        public Decimal totalAmount { get; set; }
        
        public AnalysisWrapper(String analysisName, Decimal totalNetAmount, Decimal vat) {
            this.analysisName = analysisName;
            this.totalNetAmount = totalNetAmount;
            this.vat = vat;
            this.totalAmount = calculateTotalAmount(totalNetAmount, vat);
        }
        
        private Decimal calculateTotalAmount(Decimal netAmount, Decimal vatAmount) {
            netAmount = (netAmount == null) ? 0 : netAmount; // Default netAmount to 0 if null
            vatAmount = (vatAmount == null) ? 0 : vatAmount; // Default VAT to 0 if null
            return netAmount + vatAmount;
        }
    }
    // Aggregate invoice data by End User and Analysis
    public void aggregateData() {
        
        
        String accountId = ApexPages.currentPage().getParameters().get('accountId');
        
        
        List<aedCn7__Client_Sales_Invoice_Header__c> invoiceHeaders = [
            SELECT Id, Pay_Sheet__r.End_User__r.Name,Pay_Sheet__r.Pay_Date__c, Pay_Sheet__r.Main_Contractor__c, Pay_Sheet__r.Main_Contractor__r.Name, Pay_Sheet__r.Main_Contractor__r.aed0n7__Email__c, Pay_Sheet__r.Total_VAT__c,Pay_Sheet__r.Time_Period__r.Name, aedCn7__CL_Analysis_1__r.Name,Pay_Sheet__r.Time_Period__r.aed0n7__Description__c, aedCn7__CL_Total_Net_Amount__c 
            FROM aedCn7__Client_Sales_Invoice_Header__c 
            WHERE Pay_Sheet__r.End_User__c != null AND aedCn7__CL_Analysis_1__c != null AND aedCn7__CL_Total_Net_Amount__c != null AND Pay_Sheet__r.Main_Contractor__c =: accountId
        ];
        
        Map<String, AggregatedResult> aggregatedResultsMap = new Map<String, AggregatedResult>();
        
        for (aedCn7__Client_Sales_Invoice_Header__c record : invoiceHeaders) {
            String endUserName = record.Pay_Sheet__r.End_User__r.Name;
            String analysisName = record.aedCn7__CL_Analysis_1__r.Name;
            String payDate = formatDate(record.Pay_Sheet__r.Pay_Date__c); 
            String week = record.Pay_Sheet__r.Time_Period__r.Name;
            String weekDescription = record.Pay_Sheet__r.Time_Period__r.aed0n7__Description__c;
            String DspName = record.Pay_Sheet__r.Main_Contractor__r.Name;
            
            Decimal netAmount = (record.aedCn7__CL_Total_Net_Amount__c == null) ? 0 : record.aedCn7__CL_Total_Net_Amount__c;
            Decimal vat = (record.Pay_Sheet__r.Total_VAT__c == null) ? 0 : record.Pay_Sheet__r.Total_VAT__c;
            
            if (!aggregatedResultsMap.containsKey(endUserName)) {
                aggregatedResultsMap.put(endUserName, new AggregatedResult(endUserName,payDate,DspName,week,weekDescription));
            }
            
            AggregatedResult aggregatedResult = aggregatedResultsMap.get(endUserName);
            
            boolean found = false;
            for (AnalysisWrapper wrapper : aggregatedResult.analysisList) {
                if (wrapper.analysisName == analysisName) {
                    wrapper.totalNetAmount += netAmount;
                    wrapper.vat += vat;
                    wrapper.totalAmount = wrapper.calculateTotalAmount(wrapper.totalNetAmount, wrapper.vat);
                    found = true;
                    break;
                }
            }
            
            if (!found) {
                aggregatedResult.analysisList.add(new AnalysisWrapper(analysisName, netAmount, vat));
            }
            
            // Update the aggregated totals for this end user
            aggregatedResult.totalNetAmount += netAmount;
            aggregatedResult.totalVat += vat;
            aggregatedResult.totalAmount += netAmount + vat;
        }
        // Update grand totals
        for (AggregatedResult result : aggregatedResultsMap.values()) {
            grandTotalNetAmount += result.totalNetAmount;
            grandTotalVat += result.totalVat;
            grandTotalAmount += result.totalAmount;
        }
        
        aggregatedResults.addAll(aggregatedResultsMap.values());
    }
    
    
    // Helper method to format dates
    private String formatDate(Date formatdate) {
        if (formatdate == null) return '';
        DateTime dt = DateTime.newInstance(formatdate.year(), formatdate.month(), formatdate.day());
        
        return dt.format('dd/MM/yyyy');
    }
}