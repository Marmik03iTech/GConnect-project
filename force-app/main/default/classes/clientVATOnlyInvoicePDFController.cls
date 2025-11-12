public with sharing class clientVATOnlyInvoicePDFController {
    
    
    public Id accountId { get; set; }
    public Date fromDate { get; set; }
    public Date toDate { get; set; }
    public String currentDate { get; set; }
    
    public Account accRec { get; set; }
    public Decimal totalNet { get; set; } 
    public Decimal totalVAT { get; set; } 
    public Decimal totalgross { get; set; }
    public List<DescDataWrapper> descList { get; set; }
    
    

    public clientVATOnlyInvoicePDFController(ApexPages.StandardController stdController) {
        //this.stdController = stdController;
        
        String idParam = ApexPages.currentPage().getParameters().get('id');
        String fromDateString = ApexPages.currentPage().getParameters().get('fromdate');
        String toDateString = ApexPages.currentPage().getParameters().get('todate');
        if (idParam != null) {
            accountId = Id.valueOf(idParam);
        }
        if (fromDateString != null && fromDateString != '') {
            fromDate = Date.valueOf(fromDateString);
        }
        if (toDateString != null && toDateString != '') {
            toDate = Date.valueOf(toDateString);
        }
        getcurrentFormattedDate();
        fetchVatOnlyData();
    }

   public void getcurrentFormattedDate() {
        Date today = Date.today(); 
        DateTime dt = DateTime.newInstance(today.year(), today.month(), today.day());
        currentDate =  dt.format('dd/MM/yyyy');  
    }
    
    private String formatDate(Date formatdate) {
        if (formatdate == null) return '';
        DateTime dt = DateTime.newInstance(formatdate.year(), formatdate.month(), formatdate.day());
        
        return dt.format('dd/MM/yyyy');
    }

    public void fetchVatOnlyData(){
		List<aedCn7__Client_Sales_Invoice_Header__c> kiList = [SELECT Id, Name, aedCn7__CL_Total_Tax_Payable__c, aedCn7__CL_Total_Net_Amount__c,aedCn7__CL_Currency_Exchange_Rate__c, Pay_Sheet__r.Total_Income__c,
                                                                   aedCn7__CL_Analysis_1__c,aedCn7__CL_Analysis_2__c, Pay_Sheet__r.Pay_Date__c
                                                               FROM aedCn7__Client_Sales_Invoice_Header__c 
                                                               WHERE aedCn7__Client_Account_Lookup__c =: accountId
                                                                 and aedCn7__CL_Total_Tax_Payable__c = 0
                                                     			WITH SECURITY_ENFORCED];  
        
        List<Account> accountData = [SELECT Id, Name, Generate_ID__c, Address_Line_1__c, Address_Line_2__c, Postcode__c, Main_Contractor__c, Main_Contractor__r.Address_Line_1__c, Main_Contractor__r.Address_Line_2__c,
												 Main_Contractor__r.Postcode__c, Main_Contractor__r.Name, VAT_Number_Entry__c, Sort_Code__c From Account 
                                                               WHERE Id =: accountId WITH SECURITY_ENFORCED];
        if(accountData.size() > 0){
            accRec = accountData[0];
        }
        totalNet = 0;
        totalVAT = 0;
        totalgross = 0;
        
        if(kiList.size() > 0){
            descList = new List<DescDataWrapper>();
            for(aedCn7__Client_Sales_Invoice_Header__c ki : kiList){
                Decimal netAmt = ki.Pay_Sheet__r.Total_Income__c;
                Decimal vatAmt = (ki.Pay_Sheet__r.Total_Income__c*0.2);
                Decimal grossAmt = ((ki.Pay_Sheet__r.Total_Income__c*0.2) + ki.Pay_Sheet__r.Total_Income__c);
                String invoiceDate = formatDate(ki.Pay_Sheet__r.Pay_Date__c);
                
                totalNet += ki.Pay_Sheet__r.Total_Income__c;
                totalVAT += (ki.Pay_Sheet__r.Total_Income__c*0.2);
                totalgross += ((ki.Pay_Sheet__r.Total_Income__c*0.2) + ki.Pay_Sheet__r.Total_Income__c);
                descList.add(new DescDataWrapper(ki.Id, invoiceDate,vatAmt, netAmt, grossAmt));
                
            }
        }
        
    }
    
    public class DescDataWrapper {
        public String invId { get; set; }
        public String invoiceDate { get; set; }
        public Decimal vatAmount { get; set; }
        public Decimal netAmount { get; set; }
        public Decimal grossAmount { get; set; }
        
        public DescDataWrapper(String invId, String invoiceDate, Decimal vatAmount, Decimal netAmount, Decimal grossAmount) {
            this.invId = invId;
            this.invoiceDate = invoiceDate;
            this.vatAmount = vatAmount;
            this.netAmount = netAmount;
            this.grossAmount = grossAmount;
        } 
    } 
    
}