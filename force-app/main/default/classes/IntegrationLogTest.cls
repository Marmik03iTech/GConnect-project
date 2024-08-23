@isTest
Public class IntegrationLogTest {
    
    @isTest
    static void testCreateInformationLog() {
        // Test data
        String apexClass = 'TestClass';
        String method = 'testMethod';
        String requestBody = 'Test request body';
        String responseBody = 'Test response body';
        
        // Call the createInformationLog method
        IntegrationLog__c infoLog = IntegrationLog.createInformationLog(apexClass, method, requestBody, responseBody);
        
        // Verify the log fields
        System.assertEquals(apexClass, infoLog.ApexClass__c);
        System.assertEquals(method, infoLog.Method__c);
        System.assertEquals(requestBody, infoLog.RequestBody__c);
        System.assertEquals(responseBody, infoLog.ResponseBody__c);
        System.assertEquals('Information', infoLog.Type__c);
    }
    
    @isTest
    static void testCreateErrorLog() {
        // Test data
        String apexClass = 'TestClass';
        String method = 'testMethod';
        String requestBody = 'Test request body';
        String responseBody = 'Test response body';
        String error = 'Test error message';
        
        // Call the createErrorLog method
        IntegrationLog__c errorLog = IntegrationLog.createErrorLog(apexClass, method, requestBody, responseBody, error);
        
        // Verify the log fields
        System.assertEquals(apexClass, errorLog.ApexClass__c);
        System.assertEquals(method, errorLog.Method__c);
        System.assertEquals(requestBody, errorLog.RequestBody__c);
        System.assertEquals(responseBody, errorLog.ResponseBody__c);
        System.assertEquals('Error', errorLog.Type__c);
        System.assertEquals(error, errorLog.Exception__c);
    }

}