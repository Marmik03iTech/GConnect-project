public class InvoicesController {
    public aedCn7__Client_Sales_Invoice_Header__c salesInvoice { get; set; }
    public List<aedCn7__Client_Sales_Invoice_Transactions__c> salesInvoiceTransactions { get; set; }
    public List<Pay_Sheet__c> paySheet { get; set; } 
    public List<Deduction> deductionsProductList { get; set; }
    public Account accountData { get; set; }
    public aedCn7__Client_Fee_Invoice_Header__c feeInvoiceData { get; set; }
    public List<aedCn7__Client_Fee_Invoice_Header__c> feeInvoiceDataList { get; set; }
    public List<aedCn7__Client_Fee_Invoice_Transactions__c> feeInvoiceTransactions { get; set; }
    public Decimal totalPrice { get; set; } 
    public Decimal totalVAT { get; set; } 
    public Decimal totalgross { get; set; }
    public Decimal totalFeePrice { get; set; } 
    public Decimal totalFeegross { get; set; }
    public Decimal totalFeeVAT { get; set; }
    public Decimal netTotalAmount { get; set; }
    public String salesInvoiceName { get; set; }
    public String dueDate { get; private set; }
    public String remittanceDate { get; private set; } 
    public Integer rowCount { get; set; } 
    
    
    public InvoicesController(ApexPages.StandardController stdController) {
        
        Id salesInvoiceId = stdController.getId(); 
        
        salesInvoice = [SELECT Id, Name,Pay_Sheet__r.Time_Period__r.Name,Pay_Sheet__r.Pay_Date__c,Pay_Sheet__r.Remittance_invoice_number__c,Pay_Sheet__r.Net_Remittance_Amount__c,aedCn7__CL_Account__r.Address_Line_1__c,aedCn7__CL_Account__r.Town__c,aedCn7__CL_Account__r.Postcode__c,aedCn7__CL_Account__r.Phone,Pay_Sheet__c,aedCn7__Client_Account_Lookup__c, aedCn7__CL_Analysis_2__r.Pay_Date__c  FROM aedCn7__Client_Sales_Invoice_Header__c WHERE Id = :salesInvoiceId LIMIT 1];
        remittanceDate = formatDate(salesInvoice.Pay_Sheet__r.Pay_Date__c);
        
        
        
        if (salesInvoice.aedCn7__CL_Analysis_2__r.Pay_Date__c != null){
            dueDate = formatDate(salesInvoice.aedCn7__CL_Analysis_2__r.Pay_Date__c);
        }
        
        if (salesInvoice != null){
            accountData = [SELECT Id,Name,Email__c,Generate_ID__c,aed0n7__VAT_Registration_Number__c,URT_Number_Entry__c,End_User__r.Name,Main_Contractor__r.name,SC_Depot__r.name,Address_Line_1__c,Address_Line_2__c,Postcode__c,Town__c FROM Account WHERE Id =: salesInvoice.aedCn7__Client_Account_Lookup__c]; 
        }
        
        
        // Check if invoiceHeaders list is not empty
        if (salesInvoice != null) {
            // Query the Invoice Transactions based on the first invoice header ID
            salesInvoiceTransactions = [SELECT Id, Name,aedCn7__CL_Product__r.Name, aedCn7__CL_Quantity__c, aedCn7__CL_Unit_Price__c, aedCn7__CL_Sale_VAT__r.aed0n7__Rate__c FROM aedCn7__Client_Sales_Invoice_Transactions__c WHERE aedCn7__Client_Sales_Invoice_Header__c =:salesInvoice.Id AND aedCn7__CL_Unit_Price__c != 0.00];
            
            // Initialize totalPrice
            totalPrice = 0;
            totalVAT = 0;
            totalgross = 0;
            
            if(salesInvoiceTransactions.size() > 0) {
                // Calculate the total price for each transaction
                for (aedCn7__Client_Sales_Invoice_Transactions__c sit : salesInvoiceTransactions) {
                    totalPrice += sit.aedCn7__CL_Quantity__c * sit.aedCn7__CL_Unit_Price__c;
                    totalVAT += (sit.aedCn7__CL_Sale_VAT__r.aed0n7__Rate__c / 100) * (sit.aedCn7__CL_Quantity__c * sit.aedCn7__CL_Unit_Price__c);
                    totalgross += (sit.aedCn7__CL_Quantity__c * sit.aedCn7__CL_Unit_Price__c + (sit.aedCn7__CL_Sale_VAT__r.aed0n7__Rate__c / 100) * (sit.aedCn7__CL_Quantity__c * sit.aedCn7__CL_Unit_Price__c));
                }
            }
        } else { 
            salesInvoiceTransactions = new List<aedCn7__Client_Sales_Invoice_Transactions__c>();
        } 
        
        if (salesInvoice.Pay_Sheet__c != null) {
            paySheet = [SELECT Id,Deduction_1__c,Deduction_1__r.Name,Deduction_1_Price__c,Deduction_1_Quantity__c,Deduction_2__c,Deduction_2__r.Name,Deduction_2_Price__c,
                        Deduction_2_Quantity__c,Deduction_3__c,Deduction_3__r.Name,Deduction_3_Price__c,Deduction_3_Quantity__c,Deduction_4__c,Deduction_4__r.Name,Deduction_4_Price__c,
                        Deduction_4_Quantity__c,Deduction_5__c,Deduction_5__r.Name,Deduction_5_Price__c,Deduction_5_Quantity__c,Deduction_6__c,Deduction_6__r.Name,Deduction_6_Price__c,
                        Deduction_6_Quantity__c,Deduction_7__c,Deduction_7__r.Name,Deduction_7_Price__c,Deduction_7_Quantity__c,Deduction_8__c,Deduction_8__r.Name,Deduction_8_Price__c,
                        Deduction_8_Quantity__c,Deduction_9__c,Deduction_9__r.Name,Deduction_9_Price__c,Deduction_9_Quantity__c,Deduction_10__c,Deduction_10__r.Name,Deduction_10_Price__c,
                        Deduction_10_Quantity__c,Deduction_11__c,Deduction_11__r.Name,Deduction_11_Price__c,Deduction_11_Quantity__c,Deduction_12__c,Deduction_12__r.Name,
                        Deduction_12_Price__c,Deduction_12_Quantity__c,
                        Deduction_1__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_1__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_1__r.aed0n7__Product_Type__c,
                        Deduction_2__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_2__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_2__r.aed0n7__Product_Type__c,
                        Deduction_3__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_3__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_3__r.aed0n7__Product_Type__c,
                        Deduction_4__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_4__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_4__r.aed0n7__Product_Type__c,
                        Deduction_5__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_5__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_5__r.aed0n7__Product_Type__c,
                        Deduction_6__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_6__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_6__r.aed0n7__Product_Type__c,
                        Deduction_7__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_7__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_7__r.aed0n7__Product_Type__c,
                        Deduction_8__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_8__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_8__r.aed0n7__Product_Type__c,
                        Deduction_9__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_9__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_9__r.aed0n7__Product_Type__c,
                        Deduction_10__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_10__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_10__r.aed0n7__Product_Type__c,
                        Deduction_11__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_11__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_11__r.aed0n7__Product_Type__c,
                        Deduction_12__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_12__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_12__r.aed0n7__Product_Type__c
                        FROM Pay_Sheet__c 
                        WHERE Id =: salesInvoice.Pay_Sheet__c];
            
            deductionsProductList = new List<Deduction>();
            
            if (paySheet.size() > 0) {
                Pay_Sheet__c paySheet = paySheet[0];
                addDeduction(paySheet.Deduction_1__c, paySheet.Deduction_1__r.Name, paySheet.Deduction_1_Price__c, paySheet.Deduction_1_Quantity__c,paySheet.Deduction_1__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_1__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_1__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_2__c, paySheet.Deduction_2__r.Name, paySheet.Deduction_2_Price__c, paySheet.Deduction_2_Quantity__c,paySheet.Deduction_2__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_2__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_2__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_3__c, paySheet.Deduction_3__r.Name, paySheet.Deduction_3_Price__c, paySheet.Deduction_3_Quantity__c,paySheet.Deduction_3__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_3__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_3__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_4__c, paySheet.Deduction_4__r.Name, paySheet.Deduction_4_Price__c, paySheet.Deduction_4_Quantity__c,paySheet.Deduction_4__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_4__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_4__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_5__c, paySheet.Deduction_5__r.Name, paySheet.Deduction_5_Price__c, paySheet.Deduction_5_Quantity__c,paySheet.Deduction_5__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_5__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_5__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_6__c, paySheet.Deduction_6__r.Name, paySheet.Deduction_6_Price__c, paySheet.Deduction_6_Quantity__c,paySheet.Deduction_6__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_6__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_6__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_7__c, paySheet.Deduction_7__r.Name, paySheet.Deduction_7_Price__c, paySheet.Deduction_7_Quantity__c,paySheet.Deduction_7__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_7__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_7__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_8__c, paySheet.Deduction_8__r.Name, paySheet.Deduction_8_Price__c, paySheet.Deduction_8_Quantity__c,paySheet.Deduction_8__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_8__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_8__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_9__c, paySheet.Deduction_9__r.Name, paySheet.Deduction_9_Price__c, paySheet.Deduction_9_Quantity__c, paySheet.Deduction_9__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_9__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_9__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_10__c, paySheet.Deduction_10__r.Name, paySheet.Deduction_10_Price__c, paySheet.Deduction_10_Quantity__c,paySheet.Deduction_10__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_10__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_10__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_11__c, paySheet.Deduction_11__r.Name, paySheet.Deduction_11_Price__c, paySheet.Deduction_11_Quantity__c,paySheet.Deduction_11__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_11__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_11__r.aed0n7__Product_Type__c);
                addDeduction(paySheet.Deduction_12__c, paySheet.Deduction_12__r.Name, paySheet.Deduction_12_Price__c, paySheet.Deduction_12_Quantity__c,paySheet.Deduction_12__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_12__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_12__r.aed0n7__Product_Type__c);
            }
            if(deductionsProductList.size()>0){
                for (Deduction DPList : deductionsProductList) {
                    totalPrice -= (DPList.quantity * DPList.price);
                    totalVAT -= ((DPList.vatRate != null ? DPList.vatRate : 0.00) / 100) * (DPList.quantity * DPList.price);
                    totalgross -= (DPList.quantity * DPList.price + ((DPList.vatRate != null ? DPList.vatRate : 0.00)/ 100) * (DPList.quantity * DPList.price));
                }
            } 
            
        } 
        
        if (salesInvoice.Pay_Sheet__c != null && salesInvoice != null) {
            
            feeInvoiceDataList = [SELECT Id,Name,aedCn7__CL_Analysis_2__r.Name,Pay_Sheet__c,aedCn7__CL_Due_On__c,aedCn7__CL_Account__r.name,aedCn7__CL_Account__r.Address_Line_1__c,aedCn7__CL_Account__r.Town__c,aedCn7__CL_Account__r.Postcode__c,aedCn7__CL_Account__r.Email__c FROM aedCn7__Client_Fee_Invoice_Header__c WHERE Pay_Sheet__c =: salesInvoice.Pay_Sheet__c Limit 1];
            if(feeInvoiceDataList.size() > 0) {
                feeInvoiceData = feeInvoiceDataList[0];
            }
            
            
        } 
        if (feeInvoiceData != null) {
            feeInvoiceTransactions = [SELECT Id, Name,aedCn7__CL_Product__r.Name, aedCn7__CL_Quantity__c, aedCn7__CL_Unit_Price__c, aedCn7__CL_Sale_VAT__r.aed0n7__Rate__c FROM aedCn7__Client_Fee_Invoice_Transactions__c WHERE aedCn7__Client_Fee_Invoice_Header__c =: feeInvoiceData.Id AND aedCn7__CL_Unit_Price__c != 0.00];
            
            totalFeePrice = 0;
            totalFeeVAT = 0;
            totalFeegross = 0; 
            netTotalAmount = 0; 
            
            if(feeInvoiceTransactions.size() > 0) { 
                for (aedCn7__Client_Fee_Invoice_Transactions__c fit : feeInvoiceTransactions) {
                    totalFeePrice += fit.aedCn7__CL_Quantity__c * fit.aedCn7__CL_Unit_Price__c;
                    totalFeeVAT += (fit.aedCn7__CL_Sale_VAT__r.aed0n7__Rate__c / 100) * (fit.aedCn7__CL_Quantity__c * fit.aedCn7__CL_Unit_Price__c);
                    totalFeegross += (fit.aedCn7__CL_Quantity__c * fit.aedCn7__CL_Unit_Price__c + ((fit.aedCn7__CL_Sale_VAT__r.aed0n7__Rate__c != null ? fit.aedCn7__CL_Sale_VAT__r.aed0n7__Rate__c : 0.00) / 100) * (fit.aedCn7__CL_Quantity__c * fit.aedCn7__CL_Unit_Price__c));
                } 
            }
        }
        
        netTotalAmount = (totalgross != null ? totalgross : 0.00) + (totalFeegross != null ? totalFeegross : 0.00);
        
    }  
    
    private void addDeduction(String deductionProductId,String deductionProductName, Decimal price, Decimal quantity, Decimal salesVATRate, Decimal purchaseVATRate,String productType) {
        if (deductionProductId != null && deductionProductName!= null && price != null && price != 0.00 && quantity != null) {
            
            Decimal vatRate;
            if (productType == 'Sales' || productType == 'Sales & Purchase') {
                vatRate = salesVATRate;
            } else {
                vatRate = purchaseVATRate;
            }
            deductionsProductList.add(new Deduction(deductionProductId, deductionProductName, price, quantity, vatRate));
        }
    } 
    
    private String formatDate(Date formatdate) {
        if (formatdate == null) return '';
        DateTime dt = DateTime.newInstance(formatdate.year(), formatdate.month(), formatdate.day());
        
        return dt.format('dd/MM/yyyy');
    }
    
    
    // Inner class to represent a deduction
    public class Deduction {
        public String deductionProductId { get; set; }
        public String deductionProductName { get; set; }
        public Decimal price { get; set; }
        public Decimal quantity { get; set; }
        public Decimal vatRate { get; set; }
        
        public Deduction(String deductionProductId, String deductionProductName, Decimal price, Decimal quantity, Decimal vatRate) {
            this.deductionProductId = deductionProductId;
            this.deductionProductName = deductionProductName;
            this.price = price;
            this.quantity = quantity;
            this.vatRate = (vatRate != null? vatRate: 0 );
        } 
    } 
    
}