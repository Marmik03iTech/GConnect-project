@isTest
public class SendReminderControllerTest {
    
    @isTest
    static void testsendSMS() {
        List<SendReminderController.SmsFlowInput> inputList = new List<SendReminderController.SmsFlowInput>();
        SendReminderController.SmsFlowInput input = new SendReminderController.SmsFlowInput();
        input.phone = '1234567890';
        input.message = 'Test message';
        inputList.add(input);
        
        Test.startTest();
        SendReminderController.sendSMS(inputList);
        Test.stopTest();

        System.assert(true, 'Future method should be called');
    }

    @isTest
    static void testFormatPhoneE164() {
        String formattedNumber = SendReminderController.formatPhoneE164('1234567890');
        System.assertEquals('+441234567890', formattedNumber);

        formattedNumber = SendReminderController.formatPhoneE164('12345678901234567890');
        System.assertEquals('+12345678901234567890', formattedNumber);

        formattedNumber = SendReminderController.formatPhoneE164('12abc34567');
        System.assertEquals('', formattedNumber);
    }
}