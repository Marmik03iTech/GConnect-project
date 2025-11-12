public class InvoicesController {
    // --- Properties ---
    public aedCn7__Client_Sales_Invoice_Header__c salesInvoice { get; set; }
    public List<aedCn7__Client_Sales_Invoice_Transactions__c> salesInvoiceTransactions { get; set; }
    public List<Pay_Sheet__c> paySheetIncomeProducts { get; set; } 
    public List<IncomeProduct> incomeProductList { get; set; }
    public List<Pay_Sheet__c> paySheet { get; set; } 
    public List<Deduction> deductionsProductList { get; set; }
    public Account accountData { get; set; }
    public aedCn7__Client_Fee_Invoice_Header__c feeInvoiceData { get; set; }
    public List<aedCn7__Client_Fee_Invoice_Header__c> feeInvoiceDataList { get; set; }
    public List<aedCn7__Client_Fee_Invoice_Transactions__c> feeInvoiceTransactions { get; set; }

    // --- Totals and financial fields ---
    public Decimal totalPrice { get; set; } 
    public Decimal totalVAT { get; set; } 
    public Decimal totalgross { get; set; }
    public Decimal totalProductNet { get; set; }
    public Decimal totalProductTax { get; set; }
    public Decimal totalProductGross { get; set; }
    public Decimal totalDeduction { get; set; }
    public Decimal totalSalesDuePayment { get; set; }
    public Decimal totalFeePrice { get; set; } 
    public Decimal totalFeegross { get; set; }
    public Decimal totalFeeVAT { get; set; }
    public Decimal netTotalAmount { get; set; }

    // --- Other properties ---
    public String productName { get; set; }
    public String salesInvoiceName { get; set; }
    public String dueDate { get; private set; }
    public String remittanceDate { get; private set; } 
    public Integer rowCount { get; set; } 
    public String invoiceDate { get; set; }
    public String clientAccountId { get; set; }

    // --- UI control flags ---
    public boolean showLessVAT { get; set; }
    public boolean showFeeInvoice { get; set; }
    public boolean showFeeRemittanceData { get; set; }
    public boolean showFeeRemittanceDataPaid { get; set; }
    public boolean showDeduction { get; set; }

    public boolean mcShowAddress1 { get; set; }
    public boolean mcShowAddress2 { get; set; }
    public boolean mcShowPostcode { get; set; }
    public boolean mcShowTown { get; set; }

    public boolean scShowAddress1 { get; set; }
    public boolean scShowAddress2 { get; set; }
    public boolean scShowPostcode { get; set; }
    public boolean scShowTown { get; set; }

    public boolean feesScShowAddress1 { get; set; }
    public boolean feesScShowAddress2 { get; set; }
    public boolean feesScShowPostcode { get; set; }
    public boolean feesScShowTown { get; set; }
    
    // --- Constructor ---
    public InvoicesController(ApexPages.StandardController stdController) {
        
        Id salesInvoiceId = stdController.getId(); 
        // --- Load Sales Invoice Header ---
        salesInvoice = [SELECT Id, Name,Pay_Sheet__r.Time_Period__r.Name,Pay_Sheet__r.Pay_Date__c,Pay_Sheet__r.Remittance_invoice_number__c, aedCn7__CL_Analysis_1__r.Name,
                        Pay_Sheet__r.Net_Remittance_Amount__c,aedCn7__CL_Account__r.Address_Line_1__c,aedCn7__CL_Account__r.Town__c,aedCn7__CL_Account__r.Address_Line_2__c,
                        aedCn7__CL_Account__r.Postcode__c,aedCn7__CL_Account__r.Phone,Pay_Sheet__c,aedCn7__Client_Account_Lookup__c,
                        aedCn7__CL_Analysis_2__r.Pay_Date__c, Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c, Pay_Sheet__r.Fee_Invoice_created__c,
                        Pay_Sheet__r.VAT_Registered__c, Pay_Sheet__r.VAT_Number__c, Pay_Sheet__r.Client_Account__r.aedCn7__VAT_Registered__c, Pay_Sheet__r.Client_Account__r.aedCn7__Client_VAT_Number__c
                        FROM aedCn7__Client_Sales_Invoice_Header__c
                        WHERE Id = :salesInvoiceId LIMIT 1];
        remittanceDate = formatDate(salesInvoice.Pay_Sheet__r.Pay_Date__c);
        invoiceDate = formatDate(Date.Today());
        
         // --- Initialize UI flags ---
        showFeeRemittanceData = false;
        showFeeInvoice = false;
        showFeeRemittanceDataPaid = false;
        showDeduction = false;
        
        mcShowAddress1 = false;
        mcShowAddress2 = false;
        mcShowTown = false;
        mcShowPostcode = false;
        
        scShowAddress1 = false;
        scShowAddress2 = false;
        scShowTown = false;
        scShowPostcode = false;
        
        feesScShowAddress1 = false;
        feesScShowAddress2 = false;
        feesScShowTown = false;
        feesScShowPostcode = false;
        
        if (salesInvoice.aedCn7__CL_Analysis_2__r.Pay_Date__c != null){
            dueDate = formatDate(salesInvoice.aedCn7__CL_Analysis_2__r.Pay_Date__c);
        }
        // --- Load Account related to Sales Invoice ---
        if (salesInvoice != null){
            accountData = [SELECT Id,Name,Email__c,Generate_ID__c,Bank_Account_No__c,aed0n7__VAT_Registration_Number__c,Sort_Code__c,URT_Number_Entry__c,End_User__r.Name,Main_Contractor__r.name,SC_Depot__r.name,Address_Line_1__c,Address_Line_2__c,Postcode__c,Town__c, SC_Product__r.Name FROM Account WHERE Id =: salesInvoice.aedCn7__Client_Account_Lookup__c]; 
            scShowAddress1 = String.isNotBlank(accountData.Address_Line_1__c);
            scShowAddress2 = String.isNotBlank(accountData.Address_Line_2__c);
            scShowTown = String.isNotBlank(accountData.Town__c);
            scShowPostcode = String.isNotBlank(accountData.Postcode__c);
        }
        
        mcShowAddress1 = String.isNotBlank(salesInvoice.aedCn7__CL_Account__r.Address_Line_1__c);
        mcShowAddress2 = String.isNotBlank(salesInvoice.aedCn7__CL_Account__r.Address_Line_2__c);
        mcShowTown = String.isNotBlank(salesInvoice.aedCn7__CL_Account__r.Town__c);
        mcShowPostcode = String.isNotBlank(salesInvoice.aedCn7__CL_Account__r.Postcode__c);
        
        // --- Load Sales Invoice Transactions ---
        if (salesInvoice != null) {
            salesInvoiceTransactions = [SELECT Id, Name, aedCn7__CL_Analysis_1__r.Name, aedCn7__CL_Product__r.Name, aedCn7__CL_Quantity__c, aedCn7__CL_Unit_Price__c, aedCn7__CL_Sale_VAT__r.aed0n7__Rate__c FROM aedCn7__Client_Sales_Invoice_Transactions__c WHERE aedCn7__Client_Sales_Invoice_Header__c =:salesInvoice.Id AND aedCn7__CL_Unit_Price__c != 0.00 LIMIT 1 ];
             
            if (salesInvoice.Pay_Sheet__c != null) {
                paySheetIncomeProducts = [Select Id, Income_1__c, Income_1__r.Name, Income_1_Quantity__c, Income_1_Price__c, Income_1_VAT__c, Income_1_Net_Amount__c,Income_1_Gross__c, 
                                          Income_2__c, Income_2__r.Name, Income_2_Quantity__c, Income_2_Price__c, Income_2_VAT__c, Income_2_Net_Amount__c,Income_2_Gross__c,
                                          Income_3__c, Income_3__r.Name, Income_3_Quantity__c, Income_3_Price__c, Income_3_VAT__c, Income_3_Net_Amount__c,Income_3_Gross__c,
                                          Income_4__c, Income_4__r.Name, Income_4_Quantity__c, Income_4_Price__c, Income_4_VAT__c, Income_4_Net_Amount__c,Income_4_Gross__c,
                                          Income_5__c, Income_5__r.Name, Income_5_Quantity__c, Income_5_Price__c, Income_5_VAT__c, Income_5_Net_Amount__c,Income_5_Gross__c,
                                          Income_6__c, Income_6__r.Name, Income_6_Quantity__c, Income_6_Price__c, Income_6_VAT__c, Income_6_Net_Amount__c,Income_6_Gross__c,
                                          Income_7__c, Income_7__r.Name, Income_7_Quantity__c, Income_7_Price__c, Income_7_VAT__c, Income_7_Net_Amount__c,Income_7_Gross__c,
                                          Income_8__c, Income_8__r.Name, Income_8_Quantity__c, Income_8_Price__c, Income_8_VAT__c, Income_8_Net_Amount__c,Income_8_Gross__c,
                                          Income_9__c, Income_9__r.Name, Income_9_Quantity__c, Income_9_Price__c, Income_9_VAT__c, Income_9_Net_Amount__c,Income_9_Gross__c,
                                          Income_10__c, Income_10__r.Name, Income_10_Quantity__c, Income_10_Price__c, Income_10_VAT__c, Income_10_Net_Amount__c,Income_10_Gross__c,
                                          Income_11__c, Income_11__r.Name, Income_11_Quantity__c, Income_11_Price__c, Income_11_VAT__c, Income_11_Net_Amount__c,Income_11_Gross__c,
                                          Income_12__c, Income_12__r.Name, Income_12_Quantity__c, Income_12_Price__c, Income_12_VAT__c, Income_12_Net_Amount__c,Income_12_Gross__c, Fee_Invoice_created__c
                                          FROM Pay_Sheet__c WHERE Id =: salesInvoice.Pay_Sheet__c Limit 1];    
            }
            incomeProductList = new List<IncomeProduct>();
            // --- Load PaySheet Income Products ---
            if (paySheetIncomeProducts.size() > 0) {
                Pay_Sheet__c paySheet = paySheetIncomeProducts[0];
                // --- Add income products ---
                addIncomeProduct(paySheet.Income_1__c, paySheet.Income_1__r.Name, paySheet.Income_1_Price__c, paySheet.Income_1_Quantity__c,paySheet.Income_1_VAT__c,paySheet.Income_1_Net_Amount__c,paySheet.Income_1_Gross__c);
                addIncomeProduct(paySheet.Income_2__c, paySheet.Income_2__r.Name, paySheet.Income_2_Price__c, paySheet.Income_2_Quantity__c,paySheet.Income_2_VAT__c,paySheet.Income_2_Net_Amount__c,paySheet.Income_2_Gross__c);
                addIncomeProduct(paySheet.Income_3__c, paySheet.Income_3__r.Name, paySheet.Income_3_Price__c, paySheet.Income_3_Quantity__c,paySheet.Income_3_VAT__c,paySheet.Income_3_Net_Amount__c,paySheet.Income_3_Gross__c);
                addIncomeProduct(paySheet.Income_4__c, paySheet.Income_4__r.Name, paySheet.Income_4_Price__c, paySheet.Income_4_Quantity__c,paySheet.Income_4_VAT__c,paySheet.Income_4_Net_Amount__c,paySheet.Income_4_Gross__c);
                addIncomeProduct(paySheet.Income_5__c, paySheet.Income_5__r.Name, paySheet.Income_5_Price__c, paySheet.Income_5_Quantity__c,paySheet.Income_5_VAT__c,paySheet.Income_5_Net_Amount__c,paySheet.Income_5_Gross__c);
                addIncomeProduct(paySheet.Income_6__c, paySheet.Income_6__r.Name, paySheet.Income_6_Price__c, paySheet.Income_6_Quantity__c,paySheet.Income_6_VAT__c,paySheet.Income_6_Net_Amount__c,paySheet.Income_6_Gross__c);
                addIncomeProduct(paySheet.Income_7__c, paySheet.Income_7__r.Name, paySheet.Income_7_Price__c, paySheet.Income_7_Quantity__c,paySheet.Income_7_VAT__c,paySheet.Income_7_Net_Amount__c,paySheet.Income_7_Gross__c);
                addIncomeProduct(paySheet.Income_8__c, paySheet.Income_8__r.Name, paySheet.Income_8_Price__c, paySheet.Income_8_Quantity__c,paySheet.Income_8_VAT__c,paySheet.Income_8_Net_Amount__c,paySheet.Income_8_Gross__c);
                addIncomeProduct(paySheet.Income_9__c, paySheet.Income_9__r.Name, paySheet.Income_9_Price__c, paySheet.Income_9_Quantity__c,paySheet.Income_9_VAT__c,paySheet.Income_9_Net_Amount__c,paySheet.Income_9_Gross__c);
                addIncomeProduct(paySheet.Income_10__c, paySheet.Income_10__r.Name, paySheet.Income_10_Price__c, paySheet.Income_10_Quantity__c,paySheet.Income_10_VAT__c,paySheet.Income_10_Net_Amount__c,paySheet.Income_10_Gross__c);
                addIncomeProduct(paySheet.Income_11__c, paySheet.Income_11__r.Name, paySheet.Income_11_Price__c, paySheet.Income_11_Quantity__c,paySheet.Income_11_VAT__c,paySheet.Income_11_Net_Amount__c,paySheet.Income_11_Gross__c);
                addIncomeProduct(paySheet.Income_12__c, paySheet.Income_12__r.Name, paySheet.Income_12_Price__c, paySheet.Income_12_Quantity__c,paySheet.Income_12_VAT__c,paySheet.Income_12_Net_Amount__c,paySheet.Income_12_Gross__c);
            }
            
            // --- Initialize totals ---
            totalPrice = 0;
            totalVAT = 0;
            totalgross = 0;
            
            totalProductNet = 0;
            totalProductTax = 0;
            totalProductGross = 0;
            totalDeduction = 0;
            
            totalSalesDuePayment = 0;
            
            showFeeInvoice = salesInvoice.Pay_Sheet__r.Fee_Invoice_created__c;
            // --- VAT and Fee logic ---
            if(salesInvoice.Pay_Sheet__r.Client_Account__r.aedCn7__VAT_Registered__c == 'VAT Registered' && salesInvoice.Pay_Sheet__r.Client_Account__r.aedCn7__Client_VAT_Number__c != null && salesInvoice.Pay_Sheet__r.Generate_Product__r.Is_Accountancy__c){
                showLessVAT = true;    
            }
            else{
                showLessVAT = false; 
            }
            
            if( showFeeInvoice){
                showFeeRemittanceData = true;    
            }
            else{
                showFeeRemittanceData = false; 
            }
            if(showLessVAT && showFeeInvoice){
            //if(showFeeInvoice){    
                showFeeRemittanceDataPaid = true;
            }else{
                showFeeRemittanceDataPaid = false;
            }
            
            if(incomeProductList.size() > 0) {
               // --- Calculate totals for income products ---
                for (IncomeProduct sit : incomeProductList) {
                    totalProductNet += sit.netAmount;
                    totalProductTax += sit.vatRate;
                    totalProductGross += sit.grossAmount;
                }
            }
            
        } else { 
            salesInvoiceTransactions = new List<aedCn7__Client_Sales_Invoice_Transactions__c>();
        } 
        
        // --- Load PaySheet Deductions ---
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
                        Deduction_12__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,Deduction_12__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,Deduction_12__r.aed0n7__Product_Type__c,
                        Deduction_1_Gross__c,Deduction_2_Gross__c,Deduction_3_Gross__c,Deduction_4_Gross__c,Deduction_5_Gross__c,Deduction_6_Gross__c,
                        Deduction_7_Gross__c,Deduction_8_Gross__c,Deduction_9_Gross__c,Deduction_10_Gross__c,Deduction_11_Gross__c,Deduction_12_Gross__c
                        FROM Pay_Sheet__c 
                        WHERE Id =: salesInvoice.Pay_Sheet__c Limit 1];
            
            deductionsProductList = new List<Deduction>();
            
            if (paySheet.size() > 0) {
                Pay_Sheet__c paySheet = paySheet[0];
                // --- Add deductions ---
                addDeduction(paySheet.Deduction_1__c, paySheet.Deduction_1__r.Name, paySheet.Deduction_1_Price__c, paySheet.Deduction_1_Quantity__c,paySheet.Deduction_1__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_1__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_1__r.aed0n7__Product_Type__c, paySheet.Deduction_1_Gross__c);
                addDeduction(paySheet.Deduction_2__c, paySheet.Deduction_2__r.Name, paySheet.Deduction_2_Price__c, paySheet.Deduction_2_Quantity__c,paySheet.Deduction_2__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_2__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_2__r.aed0n7__Product_Type__c, paySheet.Deduction_2_Gross__c);
                addDeduction(paySheet.Deduction_3__c, paySheet.Deduction_3__r.Name, paySheet.Deduction_3_Price__c, paySheet.Deduction_3_Quantity__c,paySheet.Deduction_3__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_3__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_3__r.aed0n7__Product_Type__c, paySheet.Deduction_3_Gross__c);
                addDeduction(paySheet.Deduction_4__c, paySheet.Deduction_4__r.Name, paySheet.Deduction_4_Price__c, paySheet.Deduction_4_Quantity__c,paySheet.Deduction_4__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_4__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_4__r.aed0n7__Product_Type__c, paySheet.Deduction_4_Gross__c);
                addDeduction(paySheet.Deduction_5__c, paySheet.Deduction_5__r.Name, paySheet.Deduction_5_Price__c, paySheet.Deduction_5_Quantity__c,paySheet.Deduction_5__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_5__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_5__r.aed0n7__Product_Type__c, paySheet.Deduction_5_Gross__c);
                addDeduction(paySheet.Deduction_6__c, paySheet.Deduction_6__r.Name, paySheet.Deduction_6_Price__c, paySheet.Deduction_6_Quantity__c,paySheet.Deduction_6__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_6__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_6__r.aed0n7__Product_Type__c, paySheet.Deduction_6_Gross__c);
                addDeduction(paySheet.Deduction_7__c, paySheet.Deduction_7__r.Name, paySheet.Deduction_7_Price__c, paySheet.Deduction_7_Quantity__c,paySheet.Deduction_7__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_7__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_7__r.aed0n7__Product_Type__c, paySheet.Deduction_7_Gross__c);
                addDeduction(paySheet.Deduction_8__c, paySheet.Deduction_8__r.Name, paySheet.Deduction_8_Price__c, paySheet.Deduction_8_Quantity__c,paySheet.Deduction_8__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_8__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_8__r.aed0n7__Product_Type__c, paySheet.Deduction_8_Gross__c);
                addDeduction(paySheet.Deduction_9__c, paySheet.Deduction_9__r.Name, paySheet.Deduction_9_Price__c, paySheet.Deduction_9_Quantity__c, paySheet.Deduction_9__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_9__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_9__r.aed0n7__Product_Type__c, paySheet.Deduction_9_Gross__c);
                addDeduction(paySheet.Deduction_10__c, paySheet.Deduction_10__r.Name, paySheet.Deduction_10_Price__c, paySheet.Deduction_10_Quantity__c,paySheet.Deduction_10__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_10__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_10__r.aed0n7__Product_Type__c, paySheet.Deduction_10_Gross__c);
                addDeduction(paySheet.Deduction_11__c, paySheet.Deduction_11__r.Name, paySheet.Deduction_11_Price__c, paySheet.Deduction_11_Quantity__c,paySheet.Deduction_11__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_11__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_11__r.aed0n7__Product_Type__c, paySheet.Deduction_11_Gross__c);
                addDeduction(paySheet.Deduction_12__c, paySheet.Deduction_12__r.Name, paySheet.Deduction_12_Price__c, paySheet.Deduction_12_Quantity__c,paySheet.Deduction_12__r.aed0n7__Purchase_VAT_code__r.aed0n7__Rate__c,paySheet.Deduction_12__r.aed0n7__Sales_VAT_Code__r.aed0n7__Rate__c,paySheet.Deduction_12__r.aed0n7__Product_Type__c, paySheet.Deduction_12_Gross__c);
            }
            
            if(deductionsProductList.size()>0){
                // --- Calculate totals for deductions ---
                for (Deduction DPList : deductionsProductList) {
                    totalPrice -= (DPList.quantity * DPList.price);
                    totalVAT -= ((DPList.vatRate != null ? DPList.vatRate : 0.00) / 100) * (DPList.quantity * DPList.price);
                    totalgross -= (DPList.quantity * DPList.price + ((DPList.vatRate != null ? DPList.vatRate : 0.00)/ 100) * (DPList.quantity * DPList.price));
                    
                    totalDeduction += DPList.grossRate;
                }
                showDeduction = true;
            } 
            totalSalesDuePayment = (totalProductGross - totalDeduction);
            
        } 
        
        // --- Load Fee Invoice ---
        if (salesInvoice.Pay_Sheet__c != null && salesInvoice != null) {
            
            feeInvoiceDataList = [SELECT Id,Name,aedCn7__CL_Analysis_2__r.Name,aedCn7__CL_Account__r.Address_Line_2__c,Pay_Sheet__c,aedCn7__CL_Due_On__c,aedCn7__CL_Account__r.name,aedCn7__CL_Account__r.Address_Line_1__c,aedCn7__CL_Account__r.Town__c,aedCn7__CL_Account__r.Postcode__c,aedCn7__CL_Account__r.Email__c FROM aedCn7__Client_Fee_Invoice_Header__c WHERE Pay_Sheet__c =: salesInvoice.Pay_Sheet__c Limit 1];
            if(feeInvoiceDataList.size() > 0) {
                feeInvoiceData = feeInvoiceDataList[0];
                
                feesScShowAddress1 = String.isNotBlank(feeInvoiceData.aedCn7__CL_Account__r.Address_Line_1__c);
                feesScShowAddress2 = String.isNotBlank(feeInvoiceData.aedCn7__CL_Account__r.Address_Line_2__c);
                feesScShowTown = String.isNotBlank(feeInvoiceData.aedCn7__CL_Account__r.Town__c);
                feesScShowPostcode = String.isNotBlank(feeInvoiceData.aedCn7__CL_Account__r.Postcode__c);
            }
        } 
        // --- Load Fee Invoice Transactions ---
        if (feeInvoiceData != null) {
            feeInvoiceTransactions = [SELECT Id, Name,aedCn7__CL_Product__r.Name, aedCn7__CL_Quantity__c, aedCn7__CL_Unit_Price__c, aedCn7__CL_Sale_VAT__r.aed0n7__Rate__c FROM aedCn7__Client_Fee_Invoice_Transactions__c WHERE aedCn7__Client_Fee_Invoice_Header__c =: feeInvoiceData.Id AND aedCn7__CL_Unit_Price__c != 0.00];
            
            productName  = feeInvoiceTransactions[0].aedCn7__CL_Product__r.Name;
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
        netTotalAmount =  salesInvoice.Pay_Sheet__r.Net_Remittance_Amount__c;
    }  
    
    // --- Add a deduction to the list ---
    @TestVisible
    private void addDeduction(String deductionProductId,String deductionProductName, Decimal price, Decimal quantity, Decimal purchaseVATRate, Decimal salesVATRate,String productType, Decimal grossRate) {
        if (deductionProductId != null && deductionProductName!= null && grossRate != null && grossRate != 0.00) {
            
            Decimal vatRate;
            if (productType == 'Sales' || productType == 'Sales & Purchases') {
                vatRate = salesVATRate;
            } else {
                vatRate = purchaseVATRate;
            }
            deductionsProductList.add(new Deduction(deductionProductId, deductionProductName, price,(Integer) quantity, vatRate, grossRate));
        }
    } 
    
    // --- Add an income product to the list ---
    @TestVisible
    private void addIncomeProduct(String incomeProductId,String incomeProductName, Decimal price, Decimal quantity, Decimal vatRate, Decimal netAmount, Decimal grossAmount) {
        
        if (incomeProductId != null && incomeProductName!= null && grossAmount != null && grossAmount != 0.00) {
            incomeProductList.add(new IncomeProduct(incomeProductId, incomeProductName, price,(Integer) quantity, vatRate, netAmount, grossAmount));
        }
    } 
    
    // --- Helper method to format dates ---
    private String formatDate(Date formatdate) {
        if (formatdate == null) return '';
        DateTime dt = DateTime.newInstance(formatdate.year(), formatdate.month(), formatdate.day());
        return dt.format('dd/MM/yyyy');
    }
    
    
    // --- Inner class for Deduction ---
    public class Deduction {
        public String deductionProductId { get; set; }
        public String deductionProductName { get; set; }
        public Decimal price { get; set; }
        public Integer quantity { get; set; }
        public Decimal vatRate { get; set; }
        public Decimal grossRate { get; set; }
        
        public Deduction(String deductionProductId, String deductionProductName, Decimal price, Integer quantity, Decimal vatRate, Decimal grossRate) {
            this.deductionProductId = deductionProductId;
            this.deductionProductName = deductionProductName;
            this.price = price;
            this.quantity = quantity;
            this.vatRate = (vatRate != null? vatRate: 0 );
            this.grossRate = (grossRate != null? grossRate: 0 );
        } 
    } 
    
    // --- Inner class for IncomeProduct ---
    public class IncomeProduct {
        public String incomeProductId { get; set; }
        public String incomeProductName { get; set; }
        public Decimal price { get; set; }
        public Integer quantity { get; set; }
        public Decimal vatRate { get; set; }
        public Decimal netAmount { get; set; }
        public Decimal grossAmount { get; set; }
        
        public IncomeProduct(String incomeProductId, String incomeProductName, Decimal price, Integer quantity, Decimal vatRate, Decimal netAmount, Decimal grossAmount) {
            this.incomeProductId = incomeProductId;
            this.incomeProductName = incomeProductName;
            this.price = price;
            this.quantity = quantity;
            this.vatRate = (vatRate != null? vatRate: 0 );
            this.netAmount = (netAmount != null? netAmount: 0 );
            this.grossAmount = (grossAmount != null? grossAmount: 0 );
        } 
    } 
    
    
}