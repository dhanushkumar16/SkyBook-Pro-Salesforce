public with sharing class DepartureReminderService {

    @AuraEnabled(cacheable=true)
    public static List<Booking__c> getTomorrowDepartures() {

        return [
            SELECT Id,
                   Name
            FROM Booking__c
            WHERE Flight__r.Departure_DateTime__c = TOMORROW
            AND Booking_Status__c = 'Confirmed'
        ];
    }
}