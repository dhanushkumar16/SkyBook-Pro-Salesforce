global class BookingArchiveBatch implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext bc) {

        return Database.getQueryLocator(
            'SELECT Id, Name, Booking_Date__c, Booking_Status__c, Archive__c ' +
            'FROM Booking__c ' +
            'WHERE Booking_Date__c < LAST_N_YEARS:2 ' +
            'AND Booking_Status__c IN (\'Confirmed\', \'Cancelled\')'
        );

    }

    global void execute(Database.BatchableContext bc, List<Booking__c> scope) {

        for (Booking__c booking : scope) {
            booking.Archive__c = true;
        }

        if (!scope.isEmpty()) {
            update scope;
        }

        System.debug(scope.size() + ' Bookings Archived Successfully.');

    }

    global void finish(Database.BatchableContext bc) {

        System.debug('Booking Archive Batch Completed.');

    }
}