public with sharing class BookingService {
    
    @AuraEnabled(cacheable=false)
    public static BookingResult createBooking(
        
    Id contactId,
    Id flightId,
    
    String origin,
    String destination,
    String carrierCode,
    String flightNumber,
    Datetime departureTime,
    Datetime arrivalTime,
    
    String airlineName,
    String totalAmount,
    String currencyCode,
    
    Integer seats,
    String seatClass,
    
    Date dateOfBirth,
    String passengerType,
    String passportNumber,
    String mealPreference,
    String firstName,
    String lastName,
    String email,

    // ---------------------------------------
    // Return Leg (Round-Trip only — all optional)
    // ---------------------------------------
    String returnOrigin,
    String returnDestination,
    String returnCarrierCode,
    String returnFlightNumber,
    Datetime returnDepartureTime,
    Datetime returnArrivalTime,
    String returnAirlineName,
    String returnTotalAmount
    ){
        
        try{
            
            System.debug('========== BOOKING INPUT ==========');
            System.debug('Contact Id : ' + contactId);
            System.debug('Flight Id : ' + flightId);
            System.debug('Origin : ' + origin);
            System.debug('Destination : ' + destination);
            System.debug('Carrier : ' + carrierCode);
            System.debug('Flight : ' + flightNumber);
            System.debug('Departure : ' + departureTime);
            System.debug('Arrival : ' + arrivalTime);
            
            if(contactId == null){
                
                Contact conNew = new Contact();
                
                conNew.FirstName = firstName;
                conNew.LastName = lastName;
                conNew.Email = email;
                
                
                insert conNew;
                
                contactId = conNew.Id;
            }
            
            if(flightId == null){
                
                Flight__c flight = new Flight__c();
                
                flight.Name = airlineName + ' ' + flightNumber;

                flight.Flight_Number__c = flightNumber;
                
                flight.Airline_Name__c = airlineName;
                
                flight.Origin_Airport__c = origin;
                
                flight.Destination_Airport__c = destination;
                
                flight.Departure_DateTime__c = departureTime;
                
                flight.Arrival_DateTime__c = arrivalTime;
                
                flight.Duffel_Offer_ID__c = 'TEMP-' + DateTime.now().getTime();
                
                flight.Status__c = 'Active';
                
                insert flight;
                
                flightId = flight.Id;
            }
            
            Contact con = [

                SELECT Id,
                       FirstName,
                       LastName,
                       Email

                FROM Contact

                WHERE Id = :contactId

                LIMIT 1

            ];
            
            Decimal fare = 0;
            
            try{
                
                if(!String.isBlank(totalAmount)){
                    
                    fare = Decimal.valueOf(totalAmount);
                    
                }
                
            }catch(Exception ex){
                
                fare = 0;
                
            }

            Boolean isRoundTrip = !String.isBlank(returnFlightNumber);

            if(isRoundTrip){

                try{

                    if(!String.isBlank(returnTotalAmount)){

                        fare += Decimal.valueOf(returnTotalAmount);

                    }

                }catch(Exception ex){
                    // Ignore — keep outbound fare only
                }

            }
            
            Booking__c booking = new Booking__c();
            
            booking.Passenger__c = contactId;
            
            booking.Flight__c = flightId;
            
            String bookingSeatClass = 'Economy';
            
            
            if(!String.isBlank(seatClass)){
                
                if(seatClass.toLowerCase().contains('first')){
                    
                    bookingSeatClass = 'First Class';
                    
                }
                else if(seatClass.toLowerCase().contains('business')){
                    
                    bookingSeatClass = 'Business';
                    
                }
                
            }
            
            booking.Seat_Class__c = bookingSeatClass;
            
            booking.Number_of_Seats__c = seats;
            
            booking.Base_Fare__c = fare;
            
            booking.Booking_Status__c = 'Draft';
            
            booking.Booking_Date__c = Date.today();
            
            booking.Agent__c = UserInfo.getUserId();
            
            insert booking;
            Passenger_Detail__c passenger = new Passenger_Detail__c();
            
            passenger.Booking__c = booking.Id;
            
            passenger.First_Name__c = con.FirstName;
            
            passenger.Last_Name__c = con.LastName;
            
            passenger.Date_of_Birth__c = dateOfBirth;
            
            passenger.Passenger_Type__c = passengerType;
            
            passenger.Passport_Number__c = passportNumber;
            
            passenger.Meal_Preference__c = mealPreference;
            
            insert passenger;
            
            Flight_Segment__c segment = new Flight_Segment__c();
            
            //segment.Name = origin + ' to ' + destination;
            
            segment.Booking__c = booking.Id;
            
            segment.Segment_Order__c = 1;
            
            segment.Origin__c = origin;
            
            segment.Destination__c = destination;
            
            segment.Carrier_Code__c = carrierCode;
            
            segment.Flight_Number__c = flightNumber;
            
            segment.Departure_DateTime__c = departureTime;
            
            segment.Arrival_DateTime__c = arrivalTime;
            
            insert segment;

            if(isRoundTrip){

                Flight_Segment__c returnSegment = new Flight_Segment__c();

                returnSegment.Booking__c = booking.Id;

                returnSegment.Segment_Order__c = 2;

                returnSegment.Origin__c = returnOrigin;

                returnSegment.Destination__c = returnDestination;

                returnSegment.Carrier_Code__c = returnCarrierCode;

                returnSegment.Flight_Number__c = returnFlightNumber;

                returnSegment.Departure_DateTime__c = returnDepartureTime;

                returnSegment.Arrival_DateTime__c = returnArrivalTime;

                insert returnSegment;

            }
            
            booking.Booking_Status__c = 'Confirmed';
            
            update booking;
            
            booking = [SELECT Id, Name FROM Booking__c WHERE Id = :booking.Id];
            
            BookingResult result = new BookingResult();
            
            result.bookingId = booking.Id;
            
            result.bookingName = booking.Name;
            
            return result;
            
        }
       catch(DmlException e){
            
            System.debug('DML ERROR');
            System.debug(e.getDmlMessage(0));
            
            throw new AuraHandledException(
                'DML Error : ' + e.getDmlMessage(0)
                );
        }
        
        catch(Exception e){
            
            System.debug('GENERAL ERROR');
            System.debug(e.getMessage());
            System.debug(e.getStackTraceString());
            
            throw new AuraHandledException(
                'Booking Failed : ' + e.getMessage()
                );
            
        }
        
    }
    
}