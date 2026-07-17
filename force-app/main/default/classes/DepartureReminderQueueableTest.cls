@isTest
public class DepartureReminderQueueableTest {

    @isTest
    static void testDepartureReminderQueueable() {

        // Create Contact
        Contact con = new Contact(
            FirstName = 'Dhanush',
            LastName = 'Kumar',
            Email = 'dhanush@test.com'
        );
        insert con;

        // Create Flight (Departure Tomorrow)
        Flight__c flight = new Flight__c(
            Name = 'Air India AI101',
            Flight_Number__c = 'AI101',
            Airline_Name__c = 'Air India',
            Origin_Airport__c = 'HYD',
            Destination_Airport__c = 'DEL',
            Departure_DateTime__c = System.now().addDays(1),
            Arrival_DateTime__c = System.now().addDays(1).addHours(2),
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

        System.enqueueJob(new DepartureReminderQueueable());

        Test.stopTest();

        // Verify Booking Exists
        Booking__c result = [
            SELECT Id,
                   Booking_Status__c,
                   Passenger__r.Email,
                   Flight__r.Departure_DateTime__c
            FROM Booking__c
            WHERE Id = :booking.Id
        ];

        System.assertEquals('Confirmed', result.Booking_Status__c);
        System.assertEquals('dhanush@test.com', result.Passenger__r.Email);
        System.assertEquals(
            Date.today().addDays(1),
            result.Flight__r.Departure_DateTime__c.date()
        );

        // Verify Queueable Executed
        AsyncApexJob job = [
            SELECT Status
            FROM AsyncApexJob
            WHERE JobType = 'Queueable'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];

        System.assertEquals('Completed', job.Status);
    }
}