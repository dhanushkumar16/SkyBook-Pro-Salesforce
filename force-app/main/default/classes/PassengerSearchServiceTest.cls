@isTest
public class PassengerSearchServiceTest {

    @isTest
    static void testSearchPassengerFound() {

    Account acc = TestDataFactory.createAccount('SkyBook');

    Contact con = TestDataFactory.createContact(
        acc.Id,
        'Dhanush',
        'Kumar'
    );

    // Tell SOSL which records to return
    Test.setFixedSearchResults(new List<Id>{con.Id});

    Test.startTest();

    List<List<SObject>> results =
        PassengerSearchService.searchPassenger('Dhanush');

    Test.stopTest();

    System.assertNotEquals(null, results);

    List<Contact> contacts = (List<Contact>)results[0];

    System.assertEquals(1, contacts.size());
    System.assertEquals(con.Id, contacts[0].Id);
}
    @isTest
    static void testSearchPassengerNotFound() {

        Test.startTest();

        List<List<SObject>> results =
            PassengerSearchService.searchPassenger('XYZ123');

        Test.stopTest();

        System.assertNotEquals(null, results);

        List<Contact> contacts = (List<Contact>)results[0];

        System.assertEquals(0, contacts.size());
    }
}