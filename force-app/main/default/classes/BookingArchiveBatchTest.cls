@isTest
private class BookingArchiveBatchTest {

    @testSetup
    static void setupData() {

        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Contact con = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            AccountId = acc.Id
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

        // Old Confirmed Booking (Should Archive)
        Booking__c b1 = new Booking__c(
            Passenger__c = con.Id,
            Flight__c = flight.Id,
            Booking_Date__c = Date.today().addYears(-3),
            Booking_Status__c = 'Confirmed',
            Seat_Class__c = 'Economy',
            Number_of_Seats__c = 1,
            Base_Fare__c = 5000,
            Archive__c = false
        );

        // Old Cancelled Booking (Should Archive)
        Booking__c b2 = new Booking__c(
            Passenger__c = con.Id,
            Flight__c = flight.Id,
            Booking_Date__c = Date.today().addYears(-3),
            Booking_Status__c = 'Cancelled',
            Seat_Class__c = 'Economy',
            Number_of_Seats__c = 1,
            Base_Fare__c = 4500,
            Archive__c = false
        );

        // Recent Booking (Should NOT Archive)
        Booking__c b3 = new Booking__c(
            Passenger__c = con.Id,
            Flight__c = flight.Id,
            Booking_Date__c = Date.today(),
            Booking_Status__c = 'Confirmed',
            Seat_Class__c = 'Economy',
            Number_of_Seats__c = 1,
            Base_Fare__c = 4000,
            Archive__c = false
        );

        insert new List<Booking__c>{b1, b2, b3};
    }

    @isTest
    static void testBookingArchiveBatch() {

        Test.startTest();

        Database.executeBatch(new BookingArchiveBatch(), 200);

        Test.stopTest();

        List<Booking__c> bookings = [
            SELECT Archive__c,
                   Booking_Status__c,
                   Booking_Date__c
            FROM Booking__c
            ORDER BY Booking_Date__c
        ];

        Integer archivedCount = 0;

        for(Booking__c b : bookings){

            if(b.Booking_Date__c < Date.today().addYears(-2)
                &&
               (b.Booking_Status__c == 'Confirmed'
                ||
                b.Booking_Status__c == 'Cancelled')){

                System.assertEquals(
                    true,
                    b.Archive__c
                );

                archivedCount++;

            }
            else{

                System.assertEquals(
                    false,
                    b.Archive__c
                );

            }
        }

        System.assertEquals(
            2,
            archivedCount
        );
    }
}