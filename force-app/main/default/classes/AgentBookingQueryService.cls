public with sharing class AgentBookingQueryService {

    @AuraEnabled(cacheable=true)
    public static List<Booking__c> getConfirmedBookingsByAgent(Id userId) {

        return [
            SELECT Id,
                   Name,
                   Total_Amount__c
            FROM Booking__c
            WHERE Agent__c = :userId
            AND Booking_Status__c = 'Confirmed'
        ];
    }
}