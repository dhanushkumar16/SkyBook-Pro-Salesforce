public with sharing class RecentBookingsService {

    @AuraEnabled(cacheable=true)
    public static List<Booking__c> getRecentBookings() {

        return [

            SELECT Id,
                   Name,
                   Booking_Status__c,
                   Total_Amount__c,
                   Booking_Date__c,
                   Passenger__r.Name,
                   Flight__r.Name

            FROM Booking__c

            ORDER BY CreatedDate DESC

            LIMIT 10
        ];
    }
}