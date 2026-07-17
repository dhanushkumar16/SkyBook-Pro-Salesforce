@isTest
public class DepartureReminderServiceTest {

    @isTest
    static void testGetTomorrowDepartures() {

        // Create Account
        Account acc = TestDataFactory.createAccount('SkyBook');

        // Create Contact
        Contact con = TestDataFactory.createContact(
            acc.Id,
            'Dhanush',
            'Kumar'
        );

        // Create Flight departing tomorrow
        Flight__c flight = TestDataFactory.createFlight(
            'DEL',
            'BOM',
            System.now().addDays(1)
        );

        // Create Booking
        Booking__c booking = TestDataFactory.createBooking(
            con.Id,
            flight.Id,
            1
        );

        booking.Booking_Status__c = 'Confirmed';
        update booking;

        Test.startTest();

        List<Booking__c> bookings =
            DepartureReminderService.getTomorrowDepartures();

        Test.stopTest();

        System.assertEquals(1, bookings.size());
        System.assertEquals(booking.Id, bookings[0].Id);
    }

    @isTest
    static void testNoTomorrowDepartures() {

        Test.startTest();

        List<Booking__c> bookings =
            DepartureReminderService.getTomorrowDepartures();

        Test.stopTest();

        System.assertNotEquals(null, bookings);
        System.assertEquals(0, bookings.size());
    }
}