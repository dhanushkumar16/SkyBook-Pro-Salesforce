public with sharing class RefundService {

    @AuraEnabled(cacheable=true)
    public static String getRefundStatus(Id bookingId) {

        List<Refund__c> refunds = [

            SELECT Refund_Status__c

            FROM Refund__c

            WHERE Booking__c = :bookingId

            ORDER BY CreatedDate DESC

            LIMIT 1

        ];

        if (refunds.isEmpty()) {

            return 'No Refund';

        }

        return refunds[0].Refund_Status__c;

    }

}