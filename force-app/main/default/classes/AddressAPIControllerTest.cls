@isTest
public class AddressAPIControllerTest {
    
    public class MockHttpResponseGeneratorAddress implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"country": "GB","search": " test "}');
            return res;
        }
    }
    
    @isTest
    static void testFetchFullAddress() {
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGeneratorAddress());
        
        Test.startTest();
        	Map<String, Object> result = AddressAPIController.fetchAddress('TestSelectedAddress');
        	Map<String, Object> result1 = AddressAPIController.fetchFullAddress('TestSelectedAddress');
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(null, result, 'Expected non-null result');
        // Add more assertions based on the expected behavior of the method
    }
}