@isTest
public class BookingItineraryServiceTest {

    @isTest
    static void testGetBooking() {

        // Create Contact
        Contact con = new Contact(
            LastName = 'Kasha',
            Email = 'test@test.com'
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

        Booking__c result =
            BookingItineraryService.getBooking(booking.Id);

        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(booking.Id, result.Id);
        System.assertEquals('Confirmed', result.Booking_Status__c);
        System.assertEquals('Economy', result.Seat_Class__c);
        System.assertEquals(5000, result.Base_Fare__c);
        
        System.assertEquals(flight.Name, result.Flight__r.Name);
        System.assertEquals(flight.Origin_Airport__c, result.Flight__r.Origin_Airport__c);
        System.assertEquals(flight.Destination_Airport__c, result.Flight__r.Destination_Airport__c);
        System.assertEquals(con.LastName, result.Passenger__r.Name);
    }
}