@isTest
public class BookingTriggerTest {

    @isTest
    static void testBookingInsert() {

        // Create test data
        Account acc = TestDataFactory.createAccount('SkyBook');

        Contact con = TestDataFactory.createContact(
            acc.Id,
            'Dhanush',
            'Kumar'
        );

        Flight__c flight = TestDataFactory.createFlight(
            'DEL',
            'BOM',
            System.now().addDays(2)
        );

        Test.startTest();

        Booking__c booking = TestDataFactory.createBooking(
            con.Id,
            flight.Id,
            2
        );

        Test.stopTest();

        booking = [
            SELECT Id,
                   Booking_Status__c
            FROM Booking__c
            WHERE Id = :booking.Id
        ];

        System.assertEquals(
            'Confirmed',
            booking.Booking_Status__c
        );
    }

}