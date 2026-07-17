@isTest
public class RecentBookingsServiceTest {

    @isTest
    static void testGetRecentBookings() {

        // Create Contact
        Contact con = new Contact(
            FirstName = 'Dhanush',
            LastName = 'Kumar',
            Email = 'dhanush@test.com'
        );
        insert con;

        // Create Flight
        Flight__c flight = new Flight__c(
            Name = 'Air India AI101',
            Flight_Number__c = 'AI101',
            Airline_Name__c = 'Air India',
            Origin_Airport__c = 'HYD',
            Destination_Airport__c = 'DEL',
            Departure_DateTime__c = System.now().addDays(5),
            Arrival_DateTime__c = System.now().addDays(5).addHours(2),
            Duffel_Offer_ID__c = 'TEST123',
            Status__c = 'Active'
        );
        insert flight;

        // Create Booking
        Booking__c booking = new Booking__c(
            Passenger__c = con.Id,
            Flight__c = flight.Id,
            Booking_Status__c = 'Confirmed',
            Booking_Date__c = Date.today(),
            Seat_Class__c = 'Economy',
            Base_Fare__c = 5000,
            Number_of_Seats__c = 1,
            Agent__c = UserInfo.getUserId()
        );
        insert booking;

        Test.startTest();

        List<Booking__c> bookings =
            RecentBookingsService.getRecentBookings();

        Test.stopTest();

        System.assert(bookings.size() > 0,
            'No bookings were returned.');

        Boolean found = false;

        for (Booking__c b : bookings) {

            if (b.Id == booking.Id) {

                found = true;

                System.assertEquals(
                    'Confirmed',
                    b.Booking_Status__c
                );

                System.assertEquals(
                    'Dhanush Kumar',
                    b.Passenger__r.Name
                );

                System.assertEquals(
                    'Air India AI101',
                    b.Flight__r.Name
                );
            }
        }

        System.assert(
            found,
            'Inserted booking was not returned by the service.'
        );
    }
}