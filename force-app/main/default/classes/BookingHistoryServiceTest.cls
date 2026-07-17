@isTest
public class BookingHistoryServiceTest {

    @isTest
    static void testGetMyBookings() {

        Contact con = new Contact(
            FirstName = 'Dhanush',
            LastName = 'Kumar',
            Email = 'dhanush@test.com'
        );
        insert con;

        Flight__c flight = new Flight__c(
            Name = 'Air India AI101',
            Flight_Number__c = 'AI101',
            Airline_Name__c = 'Air India',
            Origin_Airport__c = 'HYD',
            Destination_Airport__c = 'DEL',
            Departure_DateTime__c = System.now().addDays(5),
            Arrival_DateTime__c = System.now().addDays(5).addHours(2),
            Duffel_Offer_ID__c = 'TEST001',
            Status__c = 'Active'
        );
        insert flight;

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

        List<Booking__c> bookings = BookingHistoryService.getMyBookings();

        Test.stopTest();

        System.assertEquals(1, bookings.size());
        System.assertEquals('Confirmed', bookings[0].Booking_Status__c);
    }

    @isTest
    static void testCancelBooking() {

        Contact con = new Contact(
            FirstName = 'Dhanush',
            LastName = 'Kumar',
            Email = 'dhanush@test.com'
        );
        insert con;

        Flight__c flight = new Flight__c(
            Name = 'Air India AI101',
            Flight_Number__c = 'AI101',
            Airline_Name__c = 'Air India',
            Origin_Airport__c = 'HYD',
            Destination_Airport__c = 'DEL',
            Departure_DateTime__c = System.now().addDays(3),
            Arrival_DateTime__c = System.now().addDays(3).addHours(2),
            Duffel_Offer_ID__c = 'TEST002',
            Status__c = 'Active'
        );
        insert flight;

        Booking__c booking = new Booking__c(
            Passenger__c = con.Id,
            Flight__c = flight.Id,
            Booking_Status__c = 'Confirmed',
            Booking_Date__c = Date.today(),
            Seat_Class__c = 'Economy',
            Base_Fare__c = 4500,
            Number_of_Seats__c = 1,
            Agent__c = UserInfo.getUserId()
        );
        insert booking;

        Test.startTest();

        BookingHistoryService.cancelBooking(
            booking.Id,
            'Passenger Request'
        );

        Test.stopTest();

        Booking__c updatedBooking = [
            SELECT Booking_Status__c,
                   Cancellation_Reason__c
            FROM Booking__c
            WHERE Id = :booking.Id
        ];

        System.assertEquals('Cancelled', updatedBooking.Booking_Status__c);
        System.assertEquals('Passenger Request', updatedBooking.Cancellation_Reason__c);
    }
}