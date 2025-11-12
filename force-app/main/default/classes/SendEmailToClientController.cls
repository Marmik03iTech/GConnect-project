public class SendEmailToClientController {

    @InvocableMethod(label='Send Email' description='Send email to selected client account' category='email')
    public static void sendEamil(List<FlowInputValues> flowInputs){
        
        String templateName = System.label.Account_Bulk_Email_Template_Name; 
        EmailTemplate emailTemp = new EmailTemplate();
        if(templateName != null){
            emailTemp = [SELECT Id, Body, HtmlValue FROM EmailTemplate WHERE DeveloperName = :templateName];
        }
        
        List<Account> selectedAccountRecords = new List<Account>();
        if(flowInputs[0].accountIdList != null){
        	selectedAccountRecords = [SELECT Id, First_Name__c, Email__c FROM Account WHERE Id IN: flowInputs[0].accountIdList];    
        }
         
        List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
        if(!selectedAccountRecords.isEmpty() && emailTemp != null){
            for(Account selAccount : selectedAccountRecords){
                if(selAccount.Email__c != null){

                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setTemplateId(emailTemp.Id);
                    email.setWhatId(selAccount.Id); 
                    email.setToAddresses(new String[] { selAccount.Email__c });
                    email.setSubject(flowInputs[0].emailSubject);
                    String  htmlBody = emailTemp.HtmlValue.replace('{!AccountName}', selAccount.First_Name__c).replace('{!emailBody}', flowInputs[0].emailBody);
                    email.setHtmlBody(htmlBody);
                    emailList.add(email);
                    
                }
            }
        }
        if(!emailList.isEmpty()){
            Messaging.sendEmail(emailList);
        }
        
    }
    
    public class FlowInputValues {
        @InvocableVariable
        @AuraEnabled
        public List<String> accountIdList;
    
        @InvocableVariable
        @AuraEnabled
        public String emailSubject;
        
        @InvocableVariable
        @AuraEnabled
        public String emailBody;
    }
    
}