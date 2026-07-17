@isTest
public class RevenueAnalyticsServiceTest {

    @isTest
    static void testGetMonthlyRevenue() {

        // Create Account
        Account acc = TestDataFactory.createAccount('SkyBook');

        // Create Contact
        Contact con = TestDataFactory.createContact(
            acc.Id,
            'Dhanush',
            'Kumar'
        );

        // Create Flight
        Flight__c flight = TestDataFactory.createFlight(
            'DEL',
            'BOM',
            System.now().addDays(1)
        );

        // Create Bookings
        Booking__c booking1 = TestDataFactory.createBooking(
            con.Id,
            flight.Id,
            2
        );

        Booking__c booking2 = TestDataFactory.createBooking(
            con.Id,
            flight.Id,
            1
        );

        Test.startTest();

        List<AggregateResult> results =
            RevenueAnalyticsService.getMonthlyRevenue();

        Test.stopTest();

        System.assertNotEquals(null, results);
        System.assert(results.size() > 0);

        AggregateResult ar = results[0];

        System.assertNotEquals(
            null,
            ar.get('month')
        );

        System.assertNotEquals(
            null,
            ar.get('revenue')
        );
    }
}