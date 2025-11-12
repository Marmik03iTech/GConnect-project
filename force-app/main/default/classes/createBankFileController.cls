public class createBankFileController {
    
    public List<Pay_Sheet__c> selPSList;
    public boolean selectedData = false;
    public Set<Id> selIdsSet = new Set<Id>();
    
    /* For Visual Force Page */
    ApexPages.StandardSetController controller;
    
    /* Constructor for VF Page and get the selected records if there are*/
    public createBankFileController(ApexPages.StandardSetController stdSetController) {
        this.controller = stdSetController;
        
        // For getting the slected id only from the standard list view of object to list
        selPSList = (List<Pay_Sheet__c>)stdSetController.getSelected();
        if (!selPSList.isEmpty()) {
            selectedData = true;
            for (Pay_Sheet__c selId : selPSList) {
                // creating the set of selected Ids
                selIdsSet.add(selId.Id);
            }
        }
    }
    
    /* For List View Button */
    public PageReference redirect() {
        return new ApexPages.Action('{!list}').invoke();
    }          
    
    /* This is for Visual Force Page Calling and Downloading the File */
    public PageReference downloadFile() {
        String contentVersionId = createAccountDataFile();
        if (contentVersionId != null) {
            // Salesforce Base URL for initiating downloads of file versions
            PageReference content = new PageReference('/sfc/servlet.shepherd/version/download/' + contentVersionId);
            content.setRedirect(true);
            return content;
        } else {
            // Handle the scenario where contentVersionId is null
            // For example, redirect to an error page or display an error message
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Unable to generate file.'));
            return null; // Or return a different PageReference as needed
        }
    }
    
    /* For Getting the Data and creating the file */
    public String createAccountDataFile() {
        String fileData;
        List<Pay_Sheet__c> paySheetRecordList;
        
        if (selectedData == true) {
            if (!selIdsSet.isEmpty()) {
                // Get the Selected Data of Pay Sheet Object
                paySheetRecordList = [SELECT Id, Name, Net_Remittance_Amount__c, Client_Account__c, Client_Account__r.Name, Client_Account__r.Bank_Account_No__c, Client_Account__r.Sort_Code__c, Status__c 
                                      FROM Pay_Sheet__c WHERE Id IN :selIdsSet and Net_Remittance_Amount__c >= 0]; 
            } 
        } else {
            // Get all Pay Sheet Object Data 
            paySheetRecordList = [SELECT Id, Name, Net_Remittance_Amount__c, Client_Account__c, Client_Account__r.Name, Client_Account__r.Bank_Account_No__c, Client_Account__r.Sort_Code__c, Status__c 
                                  FROM Pay_Sheet__c where Net_Remittance_Amount__c >= 0];
        }
        
        // Create file Content in String
        String fileContent = '';
        // -- NOTE:: DO NOT REMOVE THE SPACE *************//
        String fixedValue1 = ' 99                  '; // <1-Space><2-"99"><18-Space> :: Total->21 Charecter 
        String fixedValue2 = 'GENERATECONNECTLTDGENERATECONNECTLTD'; // Total -> 36 Charecter
        
        if (!paySheetRecordList.isEmpty()) {
            for (Pay_Sheet__c paySheetRec: paySheetRecordList) {
                if(paySheetRec.Client_Account__r.Sort_Code__c != null &&  paySheetRec.Client_Account__r.Bank_Account_No__c != null){
                    paySheetRec.Bank_File_created__c = true;
                    paySheetRec.Status__c = 'Bank File created';
                    
                    String sortCode = paySheetRec.Client_Account__r.Sort_Code__c.replaceAll('-', '');
                    String amount = '';
                    String clientName = paySheetRec.Client_Account__r.Name;
                    if (clientName.length() > 18) { // If the length is greter than 18, trim it until it reaches 18 characters
                        clientName = clientName.substring(0, 18);
                    } 
                    else if (clientName.length() < 18) { // If the length is less than 18, add spaces until it reaches 18 characters
                        Integer spacesToAdd = 18 - clientName.length();
                        clientName += String.valueOf(' ').repeat(spacesToAdd);
                    }    
                    if (paySheetRec.Net_Remittance_Amount__c != null) {
                        amount = formatAmountTo11Chars(String.valueOf(paySheetRec.Net_Remittance_Amount__c));
                    }

                    //FORMAT: <6-A.Sort_Code__c><8-A.Bank_Account_No__c><1-Space><2-"99"><18-Space><11-P.Net_Remittance_Amount__c><36-"GENERATECONNECTLTDGENERATECONNECTLTD"><18- A.Name>[New Line] // TOTAL : 100 Char
                    fileContent += sortCode + paySheetRec.Client_Account__r.Bank_Account_No__c + fixedValue1 + amount + fixedValue2 + clientName + '\n';
                    
                }else{
                    paySheetRec.Bank_Data_Not_Available__c = true;
                }
            }
            
            paySheetRecordList = aed0n7.aedonAppExUtils.aedonUpdate(paySheetRecordList);
        }
        
        if (fileContent != null && fileContent != '') {
            // Create a Blob from the string
            Blob fileBlob = Blob.valueOf(fileContent);
            String fileName = 'PaySheetData_' + DateTime.now() + '.txt';
            
            // Create a ContentVersion record
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = fileName;
            contentVersion.PathOnClient = fileName;
            contentVersion.VersionData = fileBlob;
            insert contentVersion;
            return contentVersion.Id;
        }
        
        return null;
    }
    
    /* For Convert Amount Value to 11 Char String */
    public static String formatAmountTo11Chars(String amount) {
        // Separate the integer and decimal parts
        String[] parts = amount.split('\\.');
        
        // Initialize variables for integer and decimal parts
        String integerPart = parts[0];
        String decimalPart = '';
        
        // If there's a decimal part, capture it and ensure it's at most 2 characters long
        if (parts.size() > 1) {
            decimalPart = parts[1];
            // Ensure decimal part is at most 2 characters long
            if (decimalPart.length() > 2) {
                decimalPart = decimalPart.substring(0, 2);
            } else if (decimalPart.length() == 1) {
                decimalPart = decimalPart + '0'; // Ensure two decimal places
            }
        } else {
            decimalPart = '00'; // If no decimal part, default to '00'
        }
        
        // Special case handling
        if (integerPart.length() == 1 && decimalPart == '00') {
            // Swap integerPart and decimalPart
            decimalPart = integerPart;
            integerPart = '0';
        }
        
        // Format the integer part with leading zeros to ensure it is 9 characters long
        String formattedIntegerPart = integerPart.leftPad(9, '0').substring(0, 9);
        
        // Combine the integer part and decimal part
        String formattedNumber = formattedIntegerPart + decimalPart;
        
        // Ensure the total length of the formatted number is exactly 11 characters
        formattedNumber = formattedNumber.leftPad(11, '0').substring(0, 11);
        
        return formattedNumber;
    }
}