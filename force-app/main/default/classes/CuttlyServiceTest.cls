@isTest
public class CuttlyServiceTest {
    
    @isTest
    static void testShortUrlCallout() {
        // Prepare test data
        String longUrl = 'https://www.example.com';
        String customUrl = 'https://www.example1.com';
         
        // Mock response data 
        CuttlyResponseWrapper mockResponse = new CuttlyResponseWrapper();
       // mockResponse.url = 'https://devapp.generateconnect.co.uk/s/'; 
        String mockResponseBody = JSON.serialize(mockResponse); 
        
         // Set mock callout response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponseBody));
        
        // Call the method to be tested
        Test.startTest();
        String shortLink = CuttlyService.shortUrl(longUrl, customUrl);
        Test.stopTest();
         
        // Verify the result
        System.assertNotEquals('https://cutt.ly/abcdef', shortLink);
    } 
    
    // Inner class to mock HTTP callout response
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public String responseBody;
        
        MockHttpResponseGenerator(String responseBody) {
            this.responseBody = responseBody;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody(responseBody);
            return res;
        }
    }
    
}