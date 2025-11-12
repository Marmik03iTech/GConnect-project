public class AddressAPIController {
	@AuraEnabled
    public static Map<String, Object> fetchAddress(String searchAddress) {
        PredictiveAddress__mdt metadataRecord = [SELECT Id, DeveloperName, URL__c, Key__c FROM PredictiveAddress__mdt WHERE DeveloperName = 'PredictiveAddress_Data' LIMIT 1];
        
        if (metadataRecord != null) {
            String endpoint = metadataRecord.URL__c + '/Search.json?key=' + metadataRecord.Key__c;
            
            String requestBody = '{"country": "GB", "search": "' + searchAddress + '"}';

            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setBody(requestBody);

            Http http = new Http();
            
            try {
                HttpResponse response = http.send(request);
                
                if (response.getStatusCode() == 200) {
                    Map<String, Object> jsonResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                    System.debug('jsonResponse@@ ' + jsonResponse);
                     return jsonResponse;
                } else {
                    System.debug('HTTP request failed with status code: ' + response.getStatusCode());
                }
            } catch (Exception e) {
                System.debug('Exception occurred: ' + e.getMessage());
            }
        } else {
            System.debug('No custom metadata record found.');
        }
        
        return null;
            
    }
    @AuraEnabled
    public static Map<String, Object> fetchFullAddress(String selectedAddress) {
        PredictiveAddress__mdt metadataRecord = [SELECT Id, DeveloperName, URL__c, Key__c FROM PredictiveAddress__mdt WHERE DeveloperName = 'PredictiveAddress_Data' LIMIT 1];
        
        if (metadataRecord != null) {
            String endpoint = metadataRecord.URL__c + '/Retrieve.json?key=' + metadataRecord.Key__c;
            
            String requestBody = '{"country": "GB", "id": "' + selectedAddress + '"}';

            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setBody(requestBody);

            Http http = new Http();
            
            try {
                HttpResponse response = http.send(request);
                
                if (response.getStatusCode() == 200) {
                    Map<String, Object> jsonResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                    System.debug('jsonResponse@@ ' + jsonResponse);
                     return jsonResponse;
                } else {
                    System.debug('HTTP request failed with status code: ' + response.getStatusCode());
                }
            } catch (Exception e) {
                System.debug('Exception occurred: ' + e.getMessage());
            }
        } else {
            System.debug('No custom metadata record found.');
        }
        
        return null;
            
    }
}