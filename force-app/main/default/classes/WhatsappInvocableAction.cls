global class WhatsappInvocableAction {
    
	@InvocableMethod(label='Send WhatsApp Messages' description='Sends WhatsApp messages to a list of Accounts with a specified template type')
    public static void sendWhatsApps(List<WhatsAppInput> inputs) {
		
        List<gams4sf.Messente.WhatsApp> messagesToSendList = new List<gams4sf.Messente.WhatsApp>();
        List<IntegrationLog__c> listIntegrationLogs = new List<IntegrationLog__c>();
        
		String templateName = null;
        Set<String> accountIdSet = new Set<String>();
        List<Account> accountDataList = new List<Account>();

        Map<String, String> whatsappConfig = new Map<String, String>();
        for (Whatsapp_Config_Setting__mdt setting : [SELECT DeveloperName, Value__c FROM Whatsapp_Config_Setting__mdt]) {
            whatsappConfig.put(setting.DeveloperName, setting.Value__c);
        }
        String senderNumber = whatsappConfig.get('Sender_Number');
        String language = whatsappConfig.get('Language');
        
        for (WhatsAppInput input : inputs) {
            
            if (String.isNotBlank(input.accountId)) {
                accountIdSet.add(input.accountId);
            }
            if (templateName == null && String.isNotBlank(input.templateType)) {
               templateName = whatsappConfig.get(input.templateType);
            }
        }
        if(!accountIdSet.isEmpty()){
            accountDataList = [SELECT Name, Phone FROM Account WHERE Id IN :accountIdSet];
        }
        if (String.isNotBlank(whatsappConfig.get('Default_Receiver'))) {
            String defaultRcvrNumber = whatsappConfig.get('Default_Receiver');
            gams4sf.Messente.WhatsAppParameter textParam = new gams4sf.Messente.WhatsAppParameter('text', 'User', 1);
            gams4sf.Messente.WhatsApp message = new gams4sf.Messente.WhatsApp(
                templateName, language, defaultRcvrNumber, senderNumber, 
                new List<gams4sf.Messente.WhatsAppParameter>(), 
                new List<gams4sf.Messente.WhatsAppParameter>{textParam}, 
                new List<gams4sf.Messente.WhatsAppParameter>()
            );
            messagesToSendList.add(message);
        } else {
            if (!accountDataList.isEmpty()) {
                for (Account accRec : accountDataList) {
                    gams4sf.Messente.WhatsAppParameter textParam = new gams4sf.Messente.WhatsAppParameter('text', accRec.Name, 1);
                    gams4sf.Messente.WhatsApp message = new gams4sf.Messente.WhatsApp(
                        templateName, language, accRec.Phone, senderNumber, 
                        new List<gams4sf.Messente.WhatsAppParameter>(), 
                        new List<gams4sf.Messente.WhatsAppParameter>{textParam}, 
                        new List<gams4sf.Messente.WhatsAppParameter>()
                    );
                    messagesToSendList.add(message);
                }
            }
        }
        try {
            gams4sf.Messente.sendWhatsAppMessages(messagesToSendList);  
        } catch (Exception e) {
            System.debug('Error during WhatsApp callout: ' + e.getMessage());
            listIntegrationLogs.add(IntegrationLog.createErrorLog('WhatsappInvocableAction','sendWhatsApps',JSON.serialize(inputs),'',e.getMessage() +' '+e.getStackTraceString()));
        }
        if(listIntegrationLogs.size()>0){
            insert listIntegrationLogs;
        }
    }
    
    global class WhatsAppInput {
        @InvocableVariable(label='Account ID' description='Account ID to send WhatsApp messages to' required=true)
        public Id accountId;

        @InvocableVariable(label='Template Type' description='The template type to use for the WhatsApp messages' required=true)
        public String templateType;
    }
}