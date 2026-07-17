public with sharing class PassengerSearchService {

    @AuraEnabled(cacheable=true)
    public static List<List<SObject>> searchPassenger(
        String searchTerm
    ) {

        return [
            FIND :searchTerm
            IN ALL FIELDS
            RETURNING

            Contact(
                Id,
                Name,
                Email
            ),

            Booking__c(
                Name,
                Booking_Status__c
            )
        ];
    }
}