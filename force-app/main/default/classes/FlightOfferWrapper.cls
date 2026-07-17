public class FlightOfferWrapper {

    // Salesforce Flight Record Id
    @AuraEnabled
    public Id flightId;

    @AuraEnabled
    public String offerId;

    @AuraEnabled
    public String flightNumber;

    // Airline Name
    @AuraEnabled
    public String airlineName;

    // Carrier Code
    @AuraEnabled
    public String carrierCode;

    @AuraEnabled
    public String origin;

    @AuraEnabled
    public String destination;

    @AuraEnabled
    public Datetime departureTime;

    @AuraEnabled
    public Datetime arrivalTime;

    @AuraEnabled
    public String duration;

    @AuraEnabled
    public String totalAmount;

    @AuraEnabled
    public String currencyCode;

    @AuraEnabled
    public Integer seatsAvailable;

    @AuraEnabled
    public String seatClass;

    @AuraEnabled
    public List<SegmentWrapper> segments;

    public FlightOfferWrapper() {

        segments = new List<SegmentWrapper>();

    }

    public class SegmentWrapper {

        @AuraEnabled
        public String departureAirport;

        @AuraEnabled
        public String arrivalAirport;

        @AuraEnabled
        public Datetime departureTime;

        @AuraEnabled
        public Datetime arrivalTime;

        @AuraEnabled
        public String carrierCode;

        @AuraEnabled
        public String flightNumber;

    }

}