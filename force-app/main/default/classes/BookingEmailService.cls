public class BookingEmailService {

    public static void sendConfirmationEmail(List<Booking__c> bookingList){

        Set<Id> contactIds = new Set<Id>();

        for(Booking__c b : bookingList){
            if(b.Passenger__c != null){
                contactIds.add(b.Passenger__c);
            }
        }

        Map<Id, Contact> contactMap = new Map<Id, Contact>(
            [SELECT Id, Name, Email
             FROM Contact
             WHERE Id IN :contactIds]
        );

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for(Booking__c b : bookingList){

            Contact c = contactMap.get(b.Passenger__c);

            if(c != null && c.Email != null){

                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

                mail.setToAddresses(new String[]{c.Email});

                mail.setSubject('Booking Confirmed');

                mail.setPlainTextBody(
                    'Hello ' + c.Name +
                    ',\n\nYour Booking ' + b.Name +
                    ' has been confirmed successfully.' +
                    '\n\nThank You.'
                );

                emails.add(mail);
            }
        }

        if(!emails.isEmpty()){

            try{
                Messaging.sendEmail(emails);
                System.debug('Emails sent successfully.');
            }
            catch(Exception e){
                System.debug('Email sending failed: ' + e.getMessage());
            }
        }
    }
}