public class GenerateSessionUsingName {
    @InvocableMethod(label='Generate Session using Session Configuration name')
    //@InvocableMethod(label='KYC AML Check')
    public static void generateSessionConfigurationURL(List<SessionConfigurationWrapper>
                                                       sessionConfigList){
                                                           if(!sessionConfigList.isEmpty()){
                                                               String clientName = sessionConfigList.get(0).clientName;
                                                               String clientEmail = sessionConfigList.get(0).clientEmail;
                                                               String sessionConfigName = sessionConfigList.get(0).sessionConfigurationName;
                                                               String recordId = sessionConfigList.get(0).recordId;
                                                               String recordName = sessionConfigList.get(0).recordName;
                                                               String writeBackId = sessionConfigList.get(0).writeBackId;
                                                               sendSession(clientName, clientEmail, sessionConfigName,recordId,recordName,writeBackId);
                                                           }
                                                       }
    /*@future(callout=true)
    public static void sendSession(String clientName, String clientEmail, String sessionConfigurationName,String recordId,String recordName, String writeBackId){
        try{
            List<YotiIDV__Session_Configuration__c> sessionConfigList = [SELECT Name, YotiIDV__Email_Body__c,
                                                                         YotiIDV__Email_Subject__c, YotiIDV__Email_Template_Id__c FROM YotiIDV__Session_Configuration__c WHERE
                                                                         Name=:sessionConfigurationName LIMIT 1];
            //fetching contact 
            Contact con = [Select Id from Contact Limit 1];
                        
            YotiIDV.VerificationProcessSetupController.SessionInput sess = new YotiIDV.VerificationProcessSetupController.SessionInput();
            sess.clientEmail = clientEmail;
            sess.clientName = clientName;
            sess.configNameOrJson = sessionConfigurationName;
            sess.recordId = recordId;
            sess.recordName = recordName;
            sess.writeBackId = writeBackId;
            
            YotiIDV.VerificationProcessSetupController.SessionInfo sessionResp = YotiIDV.VerificationProcessSetupController.createSession(sess);
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            if(sessionResp.statusCode==200 || Test.isRunningTest() == true){
                //fetching account details
            	Account acc = [Select Id, First_Name__c from Account where Id =: recordId];
                
                //fetching orgwideemail
                OrgWideEmailAddress orgAdd = [select Id, Address, DisplayName from OrgWideEmailAddress where Address = 'no-reply@generateconnect.co.uk' Limit 1];

                //fetching email template
            	EmailTemplate emailTemplate = [SELECT Id, Subject, HtmlValue, Body FROM EmailTemplate WHERE Id =: sessionConfigList.get(0).YotiIDV__Email_Template_Id__c];
                String emailBody = emailTemplate.HtmlValue != null ? emailTemplate.HtmlValue : emailTemplate.Body;
                if (emailBody != null) {
                    emailBody = emailBody.replace('{!Account.First_Name__c}', acc.First_Name__c);
                    emailBody = emailBody.replace('{!yoti_Session_Url}', sessionResp.sessionURL);
                }
                
                //String emailSubject = sessionConfigList.get(0).YotiIDV__Email_Subject__c;
                //String emailBody = sessionConfigList.get(0).YotiIDV__Email_Body__c.replace('|URL|',sessionResp.sessionURL);
                mail.setToAddresses(new List<String>{clientEmail});
                mail.setTemplateId(sessionConfigList.get(0).YotiIDV__Email_Template_Id__c);
                mail.setTargetObjectId(con.Id);
                mail.setTreatTargetObjectAsRecipient(false);
                mail.setOrgWideEmailAddressId(orgAdd.Id);
                mail.setHtmlBody(emailBody);
                mail.setSubject(emailTemplate.Subject);
                //mail.setHTMLBody(emailBody);
                
                Messaging.SendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[]  { mail });
                
            } else {
                throw new CustomException(sessionResp.statusCode+'\n'+sessionResp.message);
            }
        } catch(Exception e){
            //code to handle exception
        }
    }*/
    
    @future(callout=true)
    public static void sendSession(String clientName, String clientEmail, String sessionConfigurationName,String recordId,String recordName, String writeBackId){
        try{
            List<YotiIDV__Session_Configuration__c> sessionConfigList = [SELECT Name, YotiIDV__Email_Body__c,
                                                                         YotiIDV__Email_Subject__c, YotiIDV__Email_Template_Id__c FROM YotiIDV__Session_Configuration__c WHERE
                                                                         Name=:sessionConfigurationName LIMIT 1];
            //fetching contact 
            Contact con = [Select Id from Contact Limit 1];
                        
            YotiIDV.VerificationProcessSetupController.SessionInput sess = new YotiIDV.VerificationProcessSetupController.SessionInput();
            sess.clientEmail = clientEmail;
            sess.clientName = clientName;
            sess.configNameOrJson = sessionConfigurationName;
            sess.recordId = recordId;
            sess.recordName = recordName;
            sess.writeBackId = writeBackId;
            
            YotiIDV.VerificationProcessSetupController.SessionInfo sessionResp = YotiIDV.VerificationProcessSetupController.createSession(sess);
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            if(sessionResp.statusCode==200 || Test.isRunningTest() == true){
                //fetching account details
            	Account acc = [Select Id, First_Name__c from Account where Id =: recordId];
                acc.Yoti_Email_Sent__c = 'Pending';
                acc.Yoti_Session_URL__c = sessionResp.sessionURL;
                update acc;
                
            } else {
                throw new CustomException(sessionResp.statusCode+'\n'+sessionResp.message);
            }
        } catch(Exception e){
            //code to handle exception
        }
    }
    

    public class SessionConfigurationWrapper {
        @InvocableVariable(label='Client Email')
        public String clientEmail;
        @InvocableVariable(label='Client Name')
        public String clientName;
        @InvocableVariable(label='Session Configuration Name')
        public String sessionConfigurationName;
        @InvocableVariable(label='recordId')
        public String recordId;
        @InvocableVariable(label='recordName')
        public String recordName;
        @InvocableVariable(label='writeBackId')
        public String writeBackId;
    }
    
    public class CustomException extends Exception{}
    
    
}