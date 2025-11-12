global class WhatsAppCalloutFuture {
    
    @future(callout=true)
    global static void sendWhatsApps(List<Id> accountIds) {
        List<IntegrationLog__c> listIntegrationLogs = new List<IntegrationLog__c>();
        Map<String, String> whatsappConfig = new Map<String, String>();
        for (Whatsapp_Config_Setting__mdt setting : [SELECT DeveloperName, Value__c FROM Whatsapp_Config_Setting__mdt]) {
            whatsappConfig.put(setting.DeveloperName, setting.Value__c);
        }
        
        String senderNumber = whatsappConfig.get('Sender_Number');
        String language = whatsappConfig.get('Language');
        String templateName = whatsappConfig.get('Template_Name');
        
        List<Account> accountDataList = [SELECT Name, Phone FROM Account WHERE Id in :accountIds];
        List<gams4sf.Messente.WhatsApp> messagesToSendList = new List<gams4sf.Messente.WhatsApp>();
        // In Metadata 'Whatsapp_Config_Setting__mdt', Make it 'Default_Receiver' Empty , This is just for Test 
        if (String.isNotBlank(whatsappConfig.get('Default_Receiver'))){
            String DefaultRcvrNumber = whatsappConfig.get('Default_Receiver');
            gams4sf.Messente.WhatsAppParameter textParam = new gams4sf.Messente.WhatsAppParameter('text', 'User', 1);
            gams4sf.Messente.WhatsApp message = new gams4sf.Messente.WhatsApp(templateName, language, DefaultRcvrNumber, senderNumber, new List<gams4sf.Messente.WhatsAppParameter>(), new List<gams4sf.Messente.WhatsAppParameter>{textParam}, new List<gams4sf.Messente.WhatsAppParameter>());
            messagesToSendList.add(message);
        }else{
            if(!accountDataList.isEmpty()){
                for(Account accRec : accountDataList) {
                    gams4sf.Messente.WhatsAppParameter textParam = new gams4sf.Messente.WhatsAppParameter('text', accRec.Name, 1);
                    gams4sf.Messente.WhatsApp message = new gams4sf.Messente.WhatsApp(templateName, language, accRec.Phone, senderNumber, new List<gams4sf.Messente.WhatsAppParameter>(), new List<gams4sf.Messente.WhatsAppParameter>{textParam}, new List<gams4sf.Messente.WhatsAppParameter>());
                    messagesToSendList.add(message);
                }    
            }
        }
        
        try {
            System.debug('messagesToSendList: ' + messagesToSendList);
            gams4sf.Messente.sendWhatsAppMessages(messagesToSendList);  
        } catch (Exception e) {
            System.debug('Error during WhatsApp callout: ' + e.getMessage());
            listIntegrationLogs.add(IntegrationLog.createErrorLog('WhatsAppCalloutFuture','sendWhatsApps',JSON.serialize(accountIds),'',e.getMessage() +' '+e.getStackTraceString()));
        }
        if(listIntegrationLogs.size()>0){
            insert listIntegrationLogs;
        }
    }
}