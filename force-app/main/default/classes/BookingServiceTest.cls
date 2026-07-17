@isTest
private class BookingServiceTest {

    @testSetup
    static void setupData() {

        Account acc = new Account(
            Name = 'Test Account'
        );
        insert acc;

        Contact con = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john@test.com',
            AccountId = acc.Id
        );
        insert con;

        Flight__c flight = new Flight__c(
            Name='Air India AI202',
            Flight_Number__c='AI202',
            Airline_Name__c='Air India',
            Origin_Airport__c='HYD',
            Destination_Airport__c='DEL',
            Departure_DateTime__c=System.now().addDays(2),
            Arrival_DateTime__c=System.now().addDays(2).addHours(2),
            Duffel_Offer_ID__c='TEST001',
            Status__c='Active'
        );
        insert flight;
    }

    @isTest
    static void testCreateBookingExistingContactFlight(){

        Contact con=[
            SELECT Id
            FROM Contact
            LIMIT 1
        ];

        Flight__c flight=[
            SELECT Id
            FROM Flight__c
            LIMIT 1
        ];

        Test.startTest();

        BookingResult result=
            BookingService.createBooking(

                con.Id,
                flight.Id,

                'HYD',
                'DEL',
                'AI',
                'AI101',

                System.now().addDays(2),
                System.now().addDays(2).addHours(2),

                'Air India',
                '5000',
                'USD',

                1,
                'Economy',

                Date.newInstance(2000,1,1),
                'Adult',
                'P12345',
                'Vegetarian',
                'John',
                'Doe',
                'john@test.com',

                // Return Leg (not used — one-way test booking)
                null, null, null, null, null, null, null, null
            );

        Test.stopTest();

        System.assertNotEquals(null,result);
        System.assertNotEquals(null,result.bookingId);

        Booking__c booking=[
            SELECT Booking_Status__c,
                   Seat_Class__c
            FROM Booking__c
            WHERE Id=:result.bookingId
        ];

        System.assertEquals(
            'Confirmed',
            booking.Booking_Status__c
        );

        System.assertEquals(
            'Economy',
            booking.Seat_Class__c
        );
    }

    @isTest
    static void testCreateBookingNewContactNewFlight(){

        Test.startTest();

        BookingResult result=
            BookingService.createBooking(

                (Id)null,
                (Id)null,

                'HYD',
                'BLR',
                'AI',
                'AI202',

                System.now().addDays(5),
                System.now().addDays(5).addHours(2),

                'Air India',
                '6500',
                'USD',

                2,
                'Business',

                Date.newInstance(1999,5,5),
                'Adult',
                'P99999',
                'Vegetarian',
                'Dhanush',
                'Kumar',
                'dhanush@test.com',

                // Return Leg (not used — one-way test booking)
                null, null, null, null, null, null, null, null
            );

        Test.stopTest();

        System.assertNotEquals(
            null,
            result.bookingId
        );

        Contact c=[
            SELECT Id
            FROM Contact
            WHERE Email='dhanush@test.com'
            LIMIT 1
        ];

        System.assertNotEquals(null,c);

        Flight__c f=[
            SELECT Id
            FROM Flight__c
            WHERE Name= 'Air India AI202'
            LIMIT 1
        ];

        System.assertNotEquals(null,f);
    }

    @isTest
    static void testSeatClassFirst(){

        Contact con=[
            SELECT Id
            FROM Contact
            LIMIT 1
        ];

        Flight__c flight=[
            SELECT Id
            FROM Flight__c
            LIMIT 1
        ];

        Test.startTest();

        BookingResult result=
            BookingService.createBooking(

                con.Id,
                flight.Id,

                'HYD',
                'DEL',
                'AI',
                'AI101',

                System.now().addDays(1),
                System.now().addDays(1).addHours(2),

                'Air India',
                '8000',
                'USD',

                1,
                'First',

                Date.today().addYears(-25),
                'Adult',
                'PASS111',
                'Vegetarian',
                'John',
                'Doe',
                'john@test.com',

                // Return Leg (not used — one-way test booking)
                null, null, null, null, null, null, null, null
            );

        Test.stopTest();

        Booking__c booking=[
            SELECT Seat_Class__c
            FROM Booking__c
            WHERE Id=:result.bookingId
        ];

        System.assertEquals(
            'First Class',
            booking.Seat_Class__c
        );
    }

    @isTest
    static void testInvalidFare(){

        Contact con=[
            SELECT Id
            FROM Contact
            LIMIT 1
        ];

        Flight__c flight=[
            SELECT Id
            FROM Flight__c
            LIMIT 1
        ];

        Test.startTest();

        BookingResult result=
            BookingService.createBooking(

                con.Id,
                flight.Id,

                'HYD',
                'DEL',
                'AI',
                'AI101',

                System.now().addDays(2),
                System.now().addDays(2).addHours(2),

                'Air India',
                'INVALID',
                'USD',

                1,
                'Economy',

                Date.today().addYears(-30),
                'Adult',
                'PASS222',
                'Vegetarian',
                'John',
                'Doe',
                'john@test.com',

                // Return Leg (not used — one-way test booking)
                null, null, null, null, null, null, null, null
            );

        Test.stopTest();

        Booking__c booking=[
            SELECT Base_Fare__c
            FROM Booking__c
            WHERE Id=:result.bookingId
        ];

        System.assertEquals(
            0,
            booking.Base_Fare__c
        );
    }

}