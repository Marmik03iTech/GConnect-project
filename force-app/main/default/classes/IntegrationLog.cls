public class IntegrationLog {
    public static IntegrationLog__c createInformationLog(String ApexClass, String Method, String RequestBody, String ResponseBody){
        IntegrationLog__c integrationLog = new IntegrationLog__c(
            ApexClass__c = ApexClass,
            Method__c = Method,
            RequestBody__c = RequestBody,
            ResponseBody__c = ResponseBody,
            Type__c = 'Information'
        );
        
        return integrationLog;
    }
    public static IntegrationLog__c createErrorLog(String ApexClass, String Method, String RequestBody, String ResponseBody, String Error){
        IntegrationLog__c integrationLog = new IntegrationLog__c(
            ApexClass__c = ApexClass,
            Method__c = Method,
            RequestBody__c = RequestBody,
            ResponseBody__c = ResponseBody,
            Type__c = 'Error',
            Exception__c = Error  
        );
        return integrationLog;
    }
    
}