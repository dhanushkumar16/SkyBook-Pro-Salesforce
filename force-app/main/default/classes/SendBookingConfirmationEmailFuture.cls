public class SendBookingConfirmationEmailFuture {

    @future(callout=false)
    public static void sendBookingConfirmationEmail(Set<Id> bookingIds) {

        List<Booking__c> bookings = [
            SELECT Id,
                   Name,
                   Passenger__r.Name,
                   Passenger__r.Email
            FROM Booking__c
            WHERE Id IN :bookingIds
        ];

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Booking__c b : bookings) {

            if (b.Passenger__r != null && b.Passenger__r.Email != null) {

                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

                mail.setToAddresses(new String[]{b.Passenger__r.Email});

                mail.setSubject('Booking Confirmation');

                mail.setPlainTextBody(
                    'Hello ' + b.Passenger__r.Name +
                    ',\n\nYour Booking ' + b.Name +
                    ' has been confirmed successfully.' +
                    '\n\nThank You.'
                );

                emails.add(mail);
            }
        }

        if (!emails.isEmpty()) {
            try {
                Messaging.sendEmail(emails);
                System.debug('Future Email Sent Successfully');
            } catch (Exception e) {
                System.debug('Future Email Error: ' + e.getMessage());
            }
        }
    }
}