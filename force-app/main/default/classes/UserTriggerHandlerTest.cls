@isTest
public class UserTriggerHandlerTest {
    @isTest
    public static void testShareAccountsWithContractor() {
        
        Account acc1 = new Account(Name = 'Main Contractor 1');
        Account acc2 = new Account(Name = 'Main Contractor 2');
        insert new List<Account>{ acc1, acc2 };

        User user1 = new User(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john.doe1@example.com',
            Username = 'john.doe1@example.com.test',
            Alias = 'jdoe1',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1].Id
        );
        User user2 = new User(
            FirstName = 'Jane',
            LastName = 'Smith',
            Email = 'jane.smith@example.com',
            Username = 'jane.smith@example.com.test',
            Alias = 'jsmith',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = user1.ProfileId
        );

        insert new List<User>{ user1, user2 };


        List<User> updatedUsers = new List<User>{ user1, user2 };

        Map<Id, User> oldMap = new Map<Id, User>();
        for (User u : [SELECT Id, AccountId FROM User WHERE Id IN :updatedUsers]) {
            User oldUser = u.clone(false, false, false, false);
            
            oldMap.put(u.Id, oldUser);
        }

        Test.startTest();
        UserTriggerHandler.shareAccountsWithContractor(updatedUsers, oldMap);
        Test.stopTest();

    }
}