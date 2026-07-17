public class BookingTriggerHandler {

    // Recursion Guard
    public static Boolean isRunning = false;

    // BEFORE INSERT
    public static void beforeInsert(List<Booking__c> bookingList){

        for(Booking__c b : bookingList){

            if(b.Booking_Date__c == null){
                b.Booking_Date__c = Date.today();
            }

            if(b.Agent__c == null){
                b.Agent__c = UserInfo.getUserId();
            }

            if(String.isBlank(b.Booking_Status__c)){
                b.Booking_Status__c = 'Draft';
            }
        }
    }

    // BEFORE UPDATE
    public static void beforeUpdate(
        List<Booking__c> bookingList,
        Map<Id, Booking__c> oldMap){

        Set<Id> bookingIds = new Set<Id>();

        for(Booking__c b : bookingList){
            bookingIds.add(b.Id);
        }

        Map<Id,Integer> passengerCountMap = new Map<Id,Integer>();

        for(AggregateResult ar : [

            SELECT Booking__c bookingId,
                   COUNT(Id) total
            FROM Passenger_Detail__c
            WHERE Booking__c IN :bookingIds
            GROUP BY Booking__c

        ]){

            passengerCountMap.put(
                (Id)ar.get('bookingId'),
                Integer.valueOf(ar.get('total'))
            );
        }

        for(Booking__c b : bookingList){

            Booking__c oldBooking = oldMap.get(b.Id);

            if(oldBooking.Booking_Status__c == 'Cancelled'
                && b.Booking_Status__c == 'Confirmed'){

                b.addError(
                    'Cancelled booking cannot be confirmed.'
                );
            }

            Integer passengerCount = passengerCountMap.containsKey(b.Id)
                ? passengerCountMap.get(b.Id)
                : 0;

            if(b.Number_of_Seats__c < passengerCount){

                b.addError(
                    'Number of Seats cannot be less than Passenger Details.'
                );
            }
        }
    }

    // AFTER INSERT
    public static void afterInsert(List<Booking__c> bookingList){

        // No action required.
        // BookingService inserts the booking as Draft.
        // Confirmation email is sent in afterUpdate when
        // the booking becomes Confirmed.
    }

    // AFTER UPDATE
    public static void afterUpdate(
        List<Booking__c> bookingList,
        Map<Id, Booking__c> oldMap){

        if(isRunning){
            return;
        }

        isRunning = true;

        try{

            List<Refund__c> refundList = new List<Refund__c>();
            List<Booking__c> confirmedBookings = new List<Booking__c>();

            for(Booking__c b : bookingList){

                Booking__c oldBooking = oldMap.get(b.Id);

                // Send confirmation email only when
                // Booking Status changes to Confirmed
                if(oldBooking.Booking_Status__c != 'Confirmed'
                    && b.Booking_Status__c == 'Confirmed'){

                    confirmedBookings.add(b);
                }

                // Create refund when booking is cancelled
                if(oldBooking.Booking_Status__c != 'Cancelled'
                    && b.Booking_Status__c == 'Cancelled'){

                    Refund__c refund = new Refund__c();

                    refund.Booking__c = b.Id;
                    refund.Refund_Amount__c =
                        (b.Total_Amount__c == null)
                            ? 0
                            : b.Total_Amount__c * 0.80;
                    refund.Refund_Status__c = 'Initiated';
                    refund.Requested_Date__c = Date.today();

                    refundList.add(refund);
                }
            }

            if(!refundList.isEmpty()){
                insert refundList;
            }

            if(!confirmedBookings.isEmpty()){
                BookingEmailService.sendConfirmationEmail(
                    confirmedBookings
                );
            }

        } finally{
            isRunning = false;
        }
    }
}