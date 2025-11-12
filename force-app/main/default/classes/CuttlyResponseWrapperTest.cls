@isTest
private class CuttlyResponseWrapperTest {

    @isTest
    static void testParse() {
        // Test JSON string
        String jsonString = '{"url":{"status":1,"fullLink":"https://www.example.com","shortLink":"https://cutt.ly/abc123","title":"Example Title","processDate":"2022-04-06T12:00:00Z"}}';
        
        // Call the parse method
        CuttlyResponseWrapper wrapper = CuttlyResponseWrapper.parse(jsonString);

        // Verify the wrapper object
        System.assertNotEquals(null, wrapper, 'Expected wrapper object');
        System.assertNotEquals(null, wrapper.url, 'Expected url object');
        System.assertEquals(1, wrapper.url.status, 'Expected status value');
        System.assertEquals('https://www.example.com', wrapper.url.fullLink, 'Expected fullLink value');
        System.assertEquals('https://cutt.ly/abc123', wrapper.url.shortLink, 'Expected shortLink value');
        System.assertEquals('Example Title', wrapper.url.title, 'Expected title value');
        System.assertEquals('2022-04-06T12:00:00Z', wrapper.url.processDate, 'Expected processDate value');
    }
}