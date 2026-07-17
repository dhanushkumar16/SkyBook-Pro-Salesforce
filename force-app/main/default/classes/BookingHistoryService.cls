public with sharing class BookingHistoryService {

    @AuraEnabled(cacheable=true)
    public static List<Booking__c> getMyBookings() {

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
                Flight__r.Departure_DateTime__c

            FROM Booking__c

            WHERE Agent__c = :UserInfo.getUserId()

            ORDER BY Booking_Date__c DESC, CreatedDate DESC

        ];

    }
    @AuraEnabled(cacheable=true)
    public static List<Flight_Segment__c> getBookingSegments(Id bookingId) {

        return [

            SELECT
                Id,
                Segment_Order__c,
                Origin__c,
                Destination__c,
                Carrier_Code__c,
                Flight_Number__c,
                Departure_DateTime__c,
                Arrival_DateTime__c

            FROM Flight_Segment__c

            WHERE Booking__c = :bookingId

            ORDER BY Segment_Order__c ASC

        ];

    }

@AuraEnabled
public static void cancelBooking(Id bookingId, String reason) {

    Booking__c booking = [

        SELECT Id,
               Booking_Status__c,
               Cancellation_Reason__c

        FROM Booking__c

        WHERE Id = :bookingId

        LIMIT 1

    ];

    booking.Booking_Status__c = 'Cancelled';
    booking.Cancellation_Reason__c = reason;

    update booking;

}

}