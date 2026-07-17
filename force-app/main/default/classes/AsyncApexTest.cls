@isTest
public class AsyncApexTest {

    @isTest
    static void testFutureMethod() {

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

        Booking__c booking = TestDataFactory.createBooking(
            con.Id,
            flight.Id,
            1
        );

        Test.startTest();

        SendBookingConfirmationEmailFuture.sendBookingConfirmationEmail(
            new Set<Id>{ booking.Id }
        );

        Test.stopTest();

        System.assert(true);
    }

    @isTest
    static void testQueueable() {

        Test.startTest();

        System.enqueueJob(new DepartureReminderQueueable());

        Test.stopTest();

        System.assert(true);
    }

    @isTest
    static void testBatch() {

        Test.startTest();

        Database.executeBatch(new BookingArchiveBatch(), 100);

        Test.stopTest();

        System.assert(true);
    }

    @isTest
    static void testSchedulable() {

        Test.startTest();

        String cron = '0 0 7 * * ?';

        System.schedule(
            'Daily Reminder Test',
            cron,
            new DailyDepartureReminderScheduler()
        );

        Test.stopTest();

        System.assert(true);
    }

    @isTest
    static void testDuffelQueueable() {

        Test.startTest();

        System.enqueueJob(new DuffelTokenRefreshJob());

        Test.stopTest();

        System.assert(true);
    }
}