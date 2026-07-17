@isTest
private class AgentDashboardServiceTest {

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

        // Confirmed Booking
        Booking__c b1 = new Booking__c(
            Passenger__c = con.Id,
            Flight__c = flight.Id,
            Booking_Date__c = Date.today(),
            Booking_Status__c = 'Confirmed',
            Seat_Class__c = 'Economy',
            Number_of_Seats__c = 1,
            Base_Fare__c = 5000,
            Taxes_Fees__c = 500
        );

        // Cancelled Booking
        Booking__c b2 = new Booking__c(
            Passenger__c = con.Id,
            Flight__c = flight.Id,
            Booking_Date__c = Date.today(),
            Booking_Status__c = 'Cancelled',
            Seat_Class__c = 'Economy',
            Number_of_Seats__c = 1,
            Base_Fare__c = 3000,
            Taxes_Fees__c = 300
        );

        // Draft Group Booking
        Booking__c b3 = new Booking__c(
            Passenger__c = con.Id,
            Flight__c = flight.Id,
            Booking_Date__c = Date.today(),
            Booking_Status__c = 'Draft',
            Seat_Class__c = 'Economy',
            Number_of_Seats__c = 10,
            Base_Fare__c = 1200,
            Taxes_Fees__c = 120
        );

        insert new List<Booking__c>{ b1, b2, b3 };

        Refund__c refund = new Refund__c(
            Booking__c = b2.Id,
            Refund_Status__c = 'Processing',
            Refund_Amount__c = 1500,
            Requested_Date__c = Date.today()
        );

        insert refund;
    }

    @isTest
    static void testGetDashboardData() {

        Test.startTest();

        AgentDashboardService.DashboardWrapper result =
            AgentDashboardService.getDashboardData();

        Test.stopTest();

        System.assertNotEquals(null, result);

        System.assertEquals(
            3,
            result.todaysBookings
        );

        System.assertEquals(
            5500,
            result.todaysRevenue
        );

        System.assertEquals(
            1,
            result.pendingGroupApprovals
        );

        System.assertEquals(
            1,
            result.activeCancellationCases
        );

        System.assertEquals(
            3,
            result.totalBookings
        );

        System.assertEquals(
            1,
            result.confirmedBookings
        );

        System.assertEquals(
            1,
            result.cancelledBookings
        );

        System.assertEquals(
            5500,
            result.revenue
        );

        System.assertEquals(
            1500,
            result.refunds
        );
    }
}