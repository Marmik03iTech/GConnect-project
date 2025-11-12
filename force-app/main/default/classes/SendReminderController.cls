public class SendReminderController 
{
    
    @InvocableMethod(label='Send reminder SMS' description='Send reminder Message' category='sms')
    public static void sendSMS(List<SmsFlowInput> smsFlowInputList)
    {   
        for(SmsFlowInput smsFlowInput : smsFlowInputList)
        {
            sendSMStoCustomer(smsFlowInput.phone,smsFlowInput.message);
        }        
    }
    
    @future(callout=true)
    public static void sendSMStoCustomer(String phone, String message)
    {
        List<IntegrationLog__c> listIntegrationLogs = new List<IntegrationLog__c>(); 
        try{
            if(String.IsnotBlank(phone) && String.IsnotBlank(message))
            {
                String formatedPhone = formatPhoneE164(phone);
                if(String.IsnotBlank(formatedPhone))
                {
                    System.debug('formatedPhone--'+formatedPhone);
                    System.debug('message--'+message);
                    //String response=gams4sf.Messente.sendSMSMessage(formatedPhone,message);
                    //listIntegrationLogs.add(IntegrationLog.createInformationLog('SendReminderController','sendSMStoCustomer','Phone = '+phone+' & Message='+message,response));
                }       
            }
        }catch(Exception e){
            listIntegrationLogs.add(IntegrationLog.createErrorLog('SendReminderController','sendSMStoCustomer','Phone = '+phone+' & Message='+message,'',e.getMessage() +' '+e.getStackTraceString()));
        }
        
        //insert listIntegrationLogs;   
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
            formattedPhoneNumber='+' + formattedPhoneNumber;
            return formattedPhoneNumber;
        }
        
        return '';
    }

    public class SmsFlowInput {
        @InvocableVariable public String phone;
        @InvocableVariable public String message;
    } 
}