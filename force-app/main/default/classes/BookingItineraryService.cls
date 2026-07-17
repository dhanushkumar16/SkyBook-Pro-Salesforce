public with sharing class BookingItineraryService {

    @AuraEnabled(cacheable=true)
    public static Booking__c getBooking(Id bookingId) {

        return [

            SELECT
                Id,
                Name,
                Booking_Status__c,
                Booking_Date__c,
                Seat_Class__c,
                Base_Fare__c,
                Total_Amount__c,

                Passenger__r.Name,

                Flight__r.Name,
                Flight__r.Origin_Airport__c,
                Flight__r.Destination_Airport__c,
                Flight__r.Departure_DateTime__c,
                Flight__r.Arrival_DateTime__c

            FROM Booking__c

            WHERE Id = :bookingId

            LIMIT 1

        ];

    }

}