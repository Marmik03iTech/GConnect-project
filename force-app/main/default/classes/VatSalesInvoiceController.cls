public class VatSalesInvoiceController {
    
    public List<Pay_Sheet__c> selPSList;
    public String currentDate;
    public List<String> selIdList;
    public boolean selectedData = false;
    public Set<Id> selIdsSet = new Set<Id>();
    public List<IncomeProduct> productList { get; set; }
    public List<VatReportData> reportDataList { get; set; }
    
    
    ApexPages.StandardSetController controller;
    
    public VatSalesInvoiceController() {
        
        getcurrentFormattedDate();
        System.debug('currentDate-->'+ currentDate);
    }
    
    public VatSalesInvoiceController(ApexPages.StandardSetController stdSetController) {
        this.controller = stdSetController;
        
        // For getting the slected id only from the standard list view of object to list
        selPSList = (List<Pay_Sheet__c>)stdSetController.getSelected();
        if (!selPSList.isEmpty()) {
            selectedData = true;
            for (Pay_Sheet__c selId : selPSList) {
                selIdsSet.add(selId.Id);
            }
        }
        
        //selIdsSet.add('a3nS900000NuWsnIAF');
        System.debug('selIdsSet-->' + selIdsSet);
    }
    
    public String getCurrentDate() {
        return currentDate;
    }
    
    public PageReference redirect() {
        return new ApexPages.Action('{!list}').invoke();
    }   
    
    public PageReference createPDFFile() {
        System.debug('selIdsSet-->'+ Json.Serialize(selIdsSet));
        List<Id> selIdsList = new List<Id>(selIdsSet);
        
        selIdList = new List<String>();
        for (Id idVal : selIdsSet) {
            selIdList.add(String.valueOf(idVal)); 
        }
        System.debug('selIdList-->'+ Json.Serialize(selIdList));
        Map<String,Blob> blobIdMap = new Map<String,Blob>();
        for (String paysheetId : selIdList){
            PageReference pdf = Page.VatOnlyInvoicePDF;
        	pdf.getParameters().put('paySheetId', paysheetId); 
            Blob pdfBlob = Test.isRunningTest() ? Blob.valueOf('TEST') : pdf.getContentAsPDF();
			blobIdMap.put(paysheetId, pdfBlob);
        } 
        System.debug('blobIdMap-->'+ Json.Serialize(blobIdMap));
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        List<Pay_Sheet__c> paysheetData = [Select Id,Main_Contractor__r.aed0n7__Email__c FROM Pay_Sheet__c WHERE Id IN :selIdsSet ];
        System.debug('paysheetData-->'+ Json.Serialize(paysheetData));
        for(Pay_Sheet__c paysheetobj : paysheetData){
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        	mail.setToAddresses(new String[] {'marmik.kansara@itechcloudsolution.com'});
        	mail.setSubject('Important: VAT only Invoice PDF');
        	mail.setPlainTextBody('Please find attached your Invoice Summary.');
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName('VATonlyInvoice.pdf');
            efa.setBody(blobIdMap.get(paysheetobj.Id));
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] { efa });
            mail.setSaveAsActivity(false);
            emails.add(mail);
            
        }
        System.debug('emails-->'+ Json.Serialize(emails));
        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
        
        return null;
    }
    
    
    public PageReference sendMail() {
        String paySheetId = ApexPages.currentPage().getParameters().get('paySheetId');
        if (paySheetId== null) {
            return null;
        }
        
        List<Pay_Sheet__c> paySheetRecordList;
        System.debug('paySheetId-->'+ paySheetId);
        if (selectedData == false) {
            System.debug('selectedData-In ->'+ selectedData);
            if (paySheetId!=null){   
               
                paySheetRecordList = [Select Id,Client_Account__r.Name, Client_Account__r.Address_Line_1__c, Client_Account__r.Address_Line_2__c, Client_Account__r.Postcode__c , 
												Main_Contractor__c, Main_Contractor__r.Name, Main_Contractor__r.Address_Line_1__c,Main_Contractor__r.Address_Line_2__c, Main_Contractor__r.Postcode__c, G_Number__c,
												VAT_Number__c, Account_Number__c, Sort_Code__c, Pay_Date__c,
                                      			Income_1__c, Income_1__r.Name, Income_1_Quantity__c, Income_1_Price__c, Income_1_VAT__c, Income_1_Net_Amount__c,Income_1_Gross__c, 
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
                                           FROM Pay_Sheet__c WHERE Id =: paySheetId];  
                 
            } 
        } /*else {
            paySheetRecordList = [SELECT Id, Name, Net_Remittance_Amount__c, Client_Account__c, Client_Account__r.Name, Client_Account__r.Bank_Account_No__c, Client_Account__r.Sort_Code__c 
                                  FROM Pay_Sheet__c where Net_Remittance_Amount__c > 0];
        }*/
        
        
        
        Decimal totalNetAmount = 0;
        Decimal totalVAT = 0;
        Decimal totalGrossAmount = 0;
        System.debug('paySheetRecordList-->'+ Json.Serialize(paySheetRecordList));
        if (paySheetRecordList.size() > 0) {
            for(Pay_Sheet__c paySheet : paySheetRecordList){
                productList = new List<IncomeProduct>();
                
                
                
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
               
                //totalNetAmount = paySheet.Income_1_Net_Amount__c + paySheet.Income_2_Net_Amount__c +paySheet.Income_3_Net_Amount__c +paySheet.Income_4_Net_Amount__c +paySheet.Income_5_Net_Amount__c +paySheet.Income_6_Net_Amount__c +paySheet.Income_7_Net_Amount__c +paySheet.Income_8_Net_Amount__c +paySheet.Income_9_Net_Amount__c +paySheet.Income_10_Net_Amount__c +paySheet.Income_11_Net_Amount__c +paySheet.Income_12_Net_Amount__c;
                //totalVAT = paySheet.Income_1_VAT__c + paySheet.Income_2_VAT__c +paySheet.Income_3_VAT__c +paySheet.Income_4_VAT__c +paySheet.Income_5_VAT__c +paySheet.Income_6_VAT__c +paySheet.Income_7_VAT__c +paySheet.Income_8_VAT__c +paySheet.Income_9_VAT__c +paySheet.Income_10_VAT__c +paySheet.Income_12_VAT__c+paySheet.Income_12_VAT__c ;
                //totalGrossAmount = paySheet.Income_1_Gross__c + paySheet.Income_2_Gross__c +paySheet.Income_3_Gross__c +paySheet.Income_4_Gross__c +paySheet.Income_5_Gross__c +paySheet.Income_6_Gross__c +paySheet.Income_7_Gross__c +paySheet.Income_8_Gross__c +paySheet.Income_9_Gross__c +paySheet.Income_10_Gross__c +paySheet.Income_11_Gross__c +paySheet.Income_12_Gross__c;
                for (Integer i = 1; i <= 12; i++) {
                    totalNetAmount += paySheet.get('Income_' + i + '_Net_Amount__c') == null ? 0 : (Decimal) paySheet.get('Income_' + i + '_Net_Amount__c');
                    totalVAT += paySheet.get('Income_' + i + '_VAT__c') == null ? 0 : (Decimal) paySheet.get('Income_' + i + '_VAT__c');
                    totalGrossAmount += paySheet.get('Income_' + i + '_Gross__c') == null ? 0 : (Decimal) paySheet.get('Income_' + i + '_Gross__c');
                }
                
                createReportFile(productList, paySheet, totalNetAmount, totalVAT, totalGrossAmount);
            }
               // Pay_Sheet__c paySheet = paySheetRecordList[0];
                
         }
        
		System.debug('productList-->'+ Json.Serialize(productList));
        System.debug('reportDataList-->'+ Json.Serialize(reportDataList));
        return null;
    }
    
    private void addIncomeProduct(String incomeProductId,String incomeProductName, Decimal price, Decimal quantity, Decimal vatRate, Decimal netAmount, Decimal grossAmount) {
       
        if (incomeProductId != null && incomeProductName!= null && grossAmount != null && grossAmount != 0.00) {
            productList.add(new IncomeProduct(incomeProductId, incomeProductName, price, quantity, vatRate, netAmount, grossAmount));
        }
    } 
    
    private void createReportFile(List<IncomeProduct> productDataList, Pay_Sheet__c paySheetData,Decimal totalNetAmount, Decimal totalVAT , Decimal totalGrossAmount){
        
        
        if(!productDataList.isEmpty()){
            reportDataList =  new List<VatReportData>();
            
            reportDataList.add(
					new VatReportData(
                            paySheetData.Main_Contractor__r.Address_Line_1__c != null ? paySheetData.Main_Contractor__r.Address_Line_1__c : '',
                            paySheetData.Main_Contractor__r.Address_Line_2__c != null ? paySheetData.Main_Contractor__r.Address_Line_2__c : '',
                            paySheetData.Main_Contractor__r.Postcode__c != null ? paySheetData.Main_Contractor__r.Postcode__c : '',
                            paySheetData.Main_Contractor__r.Name != null ? paySheetData.Main_Contractor__r.Name : '',
                            paySheetData.Client_Account__r.Address_Line_1__c != null ? paySheetData.Client_Account__r.Address_Line_1__c : '',
                            paySheetData.Client_Account__r.Address_Line_1__c != null ? paySheetData.Client_Account__r.Address_Line_1__c : '',
                            paySheetData.Client_Account__r.Postcode__c != null ? paySheetData.Client_Account__r.Postcode__c : '',
                            paySheetData.Client_Account__r.Name != null ? paySheetData.Client_Account__r.Name : '',
                        	paySheetData.Pay_Date__c,
                            String.valueOf(paySheetData.VAT_Number__c), 
                            paySheetData.G_Number__c,   
                        	String.valueOf(paySheetData.Account_Number__c),
                        	String.valueOf(paySheetData.Sort_Code__c),
                            totalNetAmount, totalVAT, totalGrossAmount,
                            productDataList
                        )
				);
        }
    }
    
    public void getcurrentFormattedDate() {
        Date today = Date.today(); 
        DateTime dt = DateTime.newInstance(today.year(), today.month(), today.day());
        currentDate =  dt.format('dd/MM/yyyy');  // Proper Date Formatting
    }
    
    public String formatDate(Date formatdate) {
        if (formatdate == null) return '';
        DateTime dt = DateTime.newInstance(formatdate.year(), formatdate.month(), formatdate.day());
        return dt.format('dd/MM/yyyy');
    }
    
    public class IncomeProduct {
        public String incomeProductId { get; set; }
        public String incomeProductName { get; set; }
        public Decimal price { get; set; }
        public Decimal quantity { get; set; }
        public Decimal vatRate { get; set; }
        public Decimal netAmount { get; set; }
        public Decimal grossAmount { get; set; }
        
        public IncomeProduct(String incomeProductId, String incomeProductName, Decimal price, Decimal quantity, Decimal vatRate, Decimal netAmount, Decimal grossAmount) {
            this.incomeProductId = incomeProductId;
            this.incomeProductName = incomeProductName;
            this.price = price;
            this.quantity = quantity;
            this.vatRate = (vatRate != null? vatRate: 0 );
            this.netAmount = (netAmount != null? netAmount: 0 );
            this.grossAmount = (grossAmount != null? grossAmount: 0 );
        } 
    } 
    
    
    public class VatReportData {
        public String fromAddressLine1 { get; set; }
        public String fromAddressLine2 { get; set; }
        public String fromAddressCity { get; set; }
        public String fromAccountName { get; set; }
        public String toAddressLine1 { get; set; }
        public String toAddressLine2 { get; set; }
        public String toAddressCity { get; set; }
        public String toAccountName { get; set; }
        public String dueDate { get; set; }
        public String vatNumber { get; set; }
        public String gNumber { get; set; }

        public Decimal totalNet { get; set; }
        public Decimal totalVat { get; set; }
        public Decimal totalGross { get; set; }
        public List<IncomeProduct> incomeProductList { get; set; }
        
        public String accountNumber { get; set; }
        public String sortCode { get; set; }
        
        public VatReportData(String fromAddressLine1, String fromAddressLine2, String fromAddressCity, String fromAccountName,
                             String toAddressLine1, String toAddressLine2, String toAddressCity, String toAccountName,
							 Date dueDate, String vatNumber, String gNumber,String accountNumber,String sortCode,
							 Decimal totalNet,Decimal totalVat, Decimal totalGross, List<IncomeProduct> incomeProductList
							) 
		{
            this.fromAddressLine1 = (fromAddressLine1 != null?fromAddressLine1:'');
            this.fromAddressLine2 = (fromAddressLine2!= null?fromAddressLine2:'');
            this.fromAddressCity = (fromAddressCity!= null?fromAddressCity:'');
            this.fromAccountName = (fromAccountName!= null?fromAccountName:'');
            
            this.toAddressLine1 = (toAddressLine1!= null?toAddressLine1:'');
            this.toAddressLine2 = (toAddressLine2!= null?toAddressLine2:'');
            this.toAddressCity = (toAddressCity!= null?toAddressCity:'');
            this.toAccountName = (toAccountName!= null?toAccountName:'');
            
			DateTime dt = DateTime.newInstance(dueDate.year(), dueDate.month(), dueDate.day());
        	String payDueDate =  dt.format('dd/MM/yyyy');            
            this.dueDate =  payDueDate;
            this.vatNumber = vatNumber;
            this.gNumber = gNumber;
            this.accountNumber = accountNumber;
            this.sortCode = sortCode;
            
            this.incomeProductList = incomeProductList;
            this.totalNet = (totalNet != null? totalNet: 0 );
            this.totalVat = (totalVat != null? totalVat: 0 );
            this.totalGross = (totalGross != null? totalGross: 0 );
        } 
    } 
}