public class SendSMSQueueableJob implements Queueable, Database.AllowsCallouts {
    public List<String> applicationIds ;
    String section;
    public SendSMSQueueableJob(List<String> applicationIds, String section)
    {
        this.applicationIds = applicationIds ;
        this.section = section; 
    }
    public void execute(QueueableContext context) 
    {
        sendSMStoCustomer(applicationIds, section);
    }
    
    @future(callout=true)
    public static void sendSMStoCustomer(List<String> applicationIds, String section) {
        
        List<IntegrationLog__c> listIntegrationLogs = new List<IntegrationLog__c>();
        List<Application__c> listApplication=[SELECT Id, Client_Name__c, Main_Contractor__r.Name,Main_Contractor__r.SMS_Sender_Name__c,SubContractor_URL__c,Phone__c, Incident_URL__c  FROM Application__c Where id=:applicationIds]; 
        List<gams4sf.Messente.SMS> listMessages=new List<gams4sf.Messente.SMS>();
        try{
            for(Application__c app : listApplication){
                String phone,message;
                try{
                    phone=formatPhoneE164(app.Phone__c);
                    // if(section == 'newIncident'){
                    //     message=Label.SC_Incident_SMS;
                    //     message=message.replaceAll('\\{\\{Name\\}\\}',app.Client_Name__c);
                    //     message=message.replaceAll('\\{\\{URL\\}\\}',app.Incident_URL__c);
                    // }else{
                        message=Label.GC_Onboarding_SMS;
                        message=message.replaceAll('\\{\\{DSPName\\}\\}',app.Main_Contractor__r.Name);
                        message=message.replaceAll('\\{\\{URL\\}\\}',app.SubContractor_URL__c);
                    // }
                    
                    if(phone!=''){
                        if(String.isBlank(app.Main_Contractor__r.SMS_Sender_Name__c)){
                            listMessages.add(new gams4sf.Messente.SMS(phone,message,app.Id));
                        }else{
                            listMessages.add(new gams4sf.Messente.SMS(phone,message,app.Id,app.Main_Contractor__r.SMS_Sender_Name__c));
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
            listIntegrationLogs.add(IntegrationLog.createErrorLog('SendSMSQueueableJob','sendSMStoCustomer',JSON.serialize(applicationIds),'',e.getMessage() +' '+e.getStackTraceString()));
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
            formattedPhoneNumber='+91' + formattedPhoneNumber;
            //formattedPhoneNumber='+44' + formattedPhoneNumber; // Temp Comeent For testing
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