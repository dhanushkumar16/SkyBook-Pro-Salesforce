@isTest
public class TestDataFactory {

    // Create Account
    public static Account createAccount(String name) {

        Account acc = new Account(
            Name = name
        );

        insert acc;
        return acc;
    }

    // Create Contact (Passenger)
    public static Contact createContact(
        Id accountId,
        String firstName,
        String lastName
    ) {

        Contact con = new Contact(
            AccountId = accountId,
            FirstName = firstName,
            LastName = lastName,
            Email = 'test@test.com'
        );

        insert con;
        return con;
    }

    // Create Flight
    public static Flight__c createFlight(
        String origin,
        String destination,
        Datetime departure
    ) {

        Flight__c flight = new Flight__c(

            Name = 'Air India AI101',

            Flight_Number__c = 'AI101',

            Origin_Airport__c = origin,

            Destination_Airport__c = destination,

            Departure_DateTime__c = departure,

            Arrival_DateTime__c = departure.addHours(2),

            Airline_Name__c = 'Air India',

            Duration_Minutes__c = 120,

            Status__c = 'Active',

            Duffel_Offer_ID__c = 'TEST001'

        );

        insert flight;

        return flight;
    }

    // Create Booking
    public static Booking__c createBooking(
        Id passengerId,
        Id flightId,
        Integer seats
    ) {

        Booking__c booking = new Booking__c(

            Passenger__c = passengerId,

            Flight__c = flightId,

            Seat_Class__c = 'Economy',

            Number_of_Seats__c = seats,

            Base_Fare__c = 5000,

            Taxes_Fees__c = 500,

            Booking_Status__c = 'Confirmed',

            Booking_Date__c = Date.today(),

            Payment_Reference__c = 'PAY001'

          

        );

        insert booking;

        return booking;
    }

}