public class DepartureReminderQueueable implements Queueable {

    public void execute(QueueableContext qc) {

        List<Booking__c> bookings = [

            SELECT Id,
                   Name,
                   Booking_Status__c,
                   Passenger__r.Name,
                   Passenger__r.Email,
                   Flight__r.Departure_DateTime__c

            FROM Booking__c

            WHERE Booking_Status__c = 'Confirmed'
            AND Flight__r.Departure_DateTime__c = TOMORROW
        ];

        List<Messaging.SingleEmailMessage> emails =
            new List<Messaging.SingleEmailMessage>();

        for(Booking__c b : bookings){

            if(b.Passenger__r != null &&
               !String.isBlank(b.Passenger__r.Email)){

                Messaging.SingleEmailMessage mail =
                    new Messaging.SingleEmailMessage();

                mail.setToAddresses(
                    new String[]{b.Passenger__r.Email}
                );

                mail.setSubject('Flight Departure Reminder');

                mail.setPlainTextBody(

                    'Hello ' + b.Passenger__r.Name +

                    '\n\nThis is a reminder that your flight will depart tomorrow.' +

                    '\nBooking : ' + b.Name +

                    '\nDeparture : ' +
                    String.valueOf(b.Flight__r.Departure_DateTime__c) +

                    '\n\nPlease report to the airport at least 2 hours before departure.' +

                    '\n\nThank You.' +

                    '\nSkyBook Pro Team'

                );

                emails.add(mail);
            }
        }

        if(!emails.isEmpty()){

            try{

                Messaging.sendEmail(emails);

                System.debug(emails.size() +
                    ' Reminder Emails Sent Successfully.');

            }
            catch(Exception e){

                System.debug('Email Error : ' + e.getMessage());

            }

        }
        else{

            System.debug('No Bookings Found For Tomorrow.');

        }

    }
}