public class SendSMSQueueableJob implements Queueable, Database.AllowsCallouts {
    public List<String> accountIds ; 
    public SendSMSQueueableJob(List<String> accountIds)
    {
        this.accountIds = accountIds ;
    }
    public void execute(QueueableContext context) 
    {
        sendSMStoCustomer(accountIds);
    }
    
    @future(callout=true)
    public static void sendSMStoCustomer(List<String> accountIds) {
        
        List<IntegrationLog__c> listIntegrationLogs = new List<IntegrationLog__c>();
        List<Account> listAccount=[SELECT Id,Main_Contractor__r.Name,Main_Contractor__r.SMS_Sender_Name__c,SubContractor_URL__c,phone FROM Account Where id=:accountIds]; 
        List<gams4sf.Messente.SMS> listMessages=new List<gams4sf.Messente.SMS>();
        try{
            for(Account acc : listAccount){
                String phone,message;
                try{
                    phone=formatPhoneE164(acc.Phone);
                    message=Label.GC_Onboarding_SMS;
                    message=message.replaceAll('\\{\\{DSPName\\}\\}',acc.Main_Contractor__r.Name);
                    message=message.replaceAll('\\{\\{URL\\}\\}',acc.SubContractor_URL__c);
                    if(phone!=''){
                        if(String.isBlank(acc.Main_Contractor__r.SMS_Sender_Name__c)){
                            listMessages.add(new gams4sf.Messente.SMS(phone,message,acc.Id));
                        }else{
                            listMessages.add(new gams4sf.Messente.SMS(phone,message,acc.Id,acc.Main_Contractor__r.SMS_Sender_Name__c));
                        }
                        
                        //String response=gams4sf.Messente.sendSMSMessage(phone,message);
                        //listIntegrationLogs.add(IntegrationLog.createInformationLog('SendSMSQueueableJob','sendSMStoCustomer','Phone = '+phone+' & Message='+message,response));
                    }
                }catch(Exception e){
                    //listIntegrationLogs.add(IntegrationLog.createErrorLog('SendSMSQueueableJob','sendSMStoCustomer','Phone = '+phone+' & Message='+message,'',e.getMessage() +' '+e.getStackTraceString()));
                }
            }
            gams4sf.Messente.sendAndLogSMSMessages(listMessages);
        }catch(Exception e){
            listIntegrationLogs.add(IntegrationLog.createErrorLog('SendSMSQueueableJob','sendSMStoCustomer',JSON.serialize(accountIds),'',e.getMessage() +' '+e.getStackTraceString()));
        }
        if(listIntegrationLogs.size()>0){
            insert listIntegrationLogs;
        }
        
    }
    
    public static string formatPhoneE164(String phoneNumber) {      
        // remove all non numeric
        String formattedPhoneNumber = phoneNumber.replaceAll('[^0-9]', '');
        
        // 10 digit: reformat +1 appended
        if (formattedPhoneNumber.length() == 10) {
            formattedPhoneNumber='+44' + formattedPhoneNumber;
            return formattedPhoneNumber;
        }
        else if (formattedPhoneNumber.length() >10) {
            if (formattedPhoneNumber.length() == 11 && formattedPhoneNumber.startsWith('0')) {
                formattedPhoneNumber = formattedPhoneNumber.substring(1);
            }
            formattedPhoneNumber='+' + formattedPhoneNumber;
            return formattedPhoneNumber;
        }
        
        return '';
    }
}