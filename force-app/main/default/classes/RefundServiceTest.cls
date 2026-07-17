@isTest
private class RefundServiceTest {

    @testSetup
    static void setupData() {

        Account acc = new Account(
            Name = 'Test Account'
        );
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
            Departure_DateTime__c = System.now().addDays(2),
            Arrival_DateTime__c = System.now().addDays(2).addHours(2),
            Duffel_Offer_ID__c = 'TEST001',
            Status__c = 'Active'
        );
        insert flight;

        // Booking with Refund
        Booking__c booking1 = new Booking__c(
            Passenger__c = con.Id,
            Flight__c = flight.Id,
            Booking_Date__c = Date.today(),
            Booking_Status__c = 'Cancelled',
            Seat_Class__c = 'Economy',
            Number_of_Seats__c = 1,
            Base_Fare__c = 5000,
            Taxes_Fees__c = 500
        );
        insert booking1;

        // Booking without Refund
        Booking__c booking2 = new Booking__c(
            Passenger__c = con.Id,
            Flight__c = flight.Id,
            Booking_Date__c = Date.today(),
            Booking_Status__c = 'Confirmed',
            Seat_Class__c = 'Economy',
            Number_of_Seats__c = 1,
            Base_Fare__c = 4000,
            Taxes_Fees__c = 400
        );
        insert booking2;

        Refund__c refund = new Refund__c(
            Booking__c = booking1.Id,
            Refund_Status__c = 'Processing',
            Refund_Amount__c = 1500,
            Requested_Date__c = Date.today()
        );
        insert refund;
    }

    @isTest
    static void testGetRefundStatus() {

        Booking__c booking = [
            SELECT Id
            FROM Booking__c
            WHERE Booking_Status__c = 'Cancelled'
            LIMIT 1
        ];

        Test.startTest();

        String status =
            RefundService.getRefundStatus(booking.Id);

        Test.stopTest();

        System.assertEquals(
            'Processing',
            status
        );
    }

    @isTest
    static void testNoRefundStatus() {

        Booking__c booking = [
            SELECT Id
            FROM Booking__c
            WHERE Booking_Status__c = 'Confirmed'
            LIMIT 1
        ];

        Test.startTest();

        String status =
            RefundService.getRefundStatus(booking.Id);

        Test.stopTest();

        System.assertEquals(
            'No Refund',
            status
        );
    }
}