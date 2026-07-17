public with sharing class DuffelFlightSearchService {

    @AuraEnabled(cacheable=false)
    public static List<FlightOfferWrapper> searchFlights(

        String origin,
        String destination,
        Date departureDate,
        Integer adults,
        String cabinClass

    ) {

        List<FlightOfferWrapper> flightOffers =
            new List<FlightOfferWrapper>();

        try{

            Http http = new Http();

            HttpRequest req = new HttpRequest();

            req.setEndpoint('callout:Duffel_API/air/offer_requests');

            req.setMethod('POST');

            req.setHeader(
                'Content-Type',
                'application/json'
            );

            req.setHeader(
                'Duffel-Version',
                'v2'
            );

            if(adults == null || adults <= 0){

                adults = 1;

            }

            if(String.isBlank(cabinClass)){

                cabinClass = 'economy';

            }

            List<String> passengerList =
                new List<String>();

            for(Integer i = 0; i < adults; i++){

                passengerList.add(
                    '{"type":"adult"}'
                );

            }

            String passengersJson =
                String.join(
                    passengerList,
                    ','
                );

            String requestBody =

                '{' +

                '"data":{' +

                '"slices":[{' +

                '"origin":"' +
                origin +
                '",' +

                '"destination":"' +
                destination +
                '",' +

                '"departure_date":"' +
                String.valueOf(departureDate) +
                '"' +

                '}],' +

                '"passengers":[' +
                passengersJson +
                '],' +

                '"cabin_class":"' +
                cabinClass.toLowerCase() +
                '"' +

                '}' +

                '}';

            req.setBody(requestBody);

            HttpResponse res =
                http.send(req);

            System.debug(
                'STATUS : ' +
                res.getStatusCode()
            );

            System.debug(
                'BODY : ' +
                res.getBody()
            );

            if(res.getStatusCode() == 201){

                Map<String,Object> response =

                    (Map<String,Object>)
                    JSON.deserializeUntyped(
                        res.getBody()
                    );

                Map<String,Object> data =

                    (Map<String,Object>)
                    response.get('data');

                List<Object> offers =

                    (List<Object>)
                    data.get('offers');

                for(Object obj : offers){

                    Map<String,Object> offer =

                        (Map<String,Object>)
                        obj;

                    FlightOfferWrapper wrapper =
                        new FlightOfferWrapper();
                                            // Offer Id
                    wrapper.offerId =
                        String.valueOf(
                            offer.get('id')
                        );

                    // Total Fare
                    wrapper.totalAmount =
                        String.valueOf(
                            offer.get('total_amount')
                        );

                    // Currency
                    wrapper.currencyCode =
                        String.valueOf(
                            offer.get('total_currency')
                        );

                    // ---------------------------------
                    // Seat Class Mapping
                    // ---------------------------------

                    
                    if(String.isBlank(cabinClass)){
                        wrapper.seatClass = 'Economy';
                    }
                    else if(cabinClass.equalsIgnoreCase('first')){
                        wrapper.seatClass = 'First Class';
                    }
                    else if(cabinClass.equalsIgnoreCase('business')){
                        wrapper.seatClass = 'Business';
                    }
                    else{
                        wrapper.seatClass = 'Economy';
                    }

                    // Seats Available
                    if(offer.containsKey('available_services')){

                        wrapper.seatsAvailable = adults;

                    }

                    List<Object> slices =

                        (List<Object>)
                        offer.get('slices');

                    if(slices != null &&
                       !slices.isEmpty()){

                        Map<String,Object> slice =

                            (Map<String,Object>)
                            slices[0];

                        wrapper.duration =
                            String.valueOf(
                                slice.get('duration')
                            );

                        List<Object> segments =

                            (List<Object>)
                            slice.get('segments');

                        Integer order = 1;

                        for(Object segObj : segments){

                            Map<String,Object> segment =

                                (Map<String,Object>)
                                segObj;

                            Map<String,Object> marketingCarrier =

                                (Map<String,Object>)
                                segment.get(
                                    'marketing_carrier'
                                );

                            Map<String,Object> originAirport =

                                (Map<String,Object>)
                                segment.get(
                                    'origin'
                                );

                            Map<String,Object> destinationAirport =

                                (Map<String,Object>)
                                segment.get(
                                    'destination'
                                );

                            if(order == 1){

                                wrapper.airlineName =
                                    String.valueOf(
                                        marketingCarrier.get(
                                            'name'
                                        )
                                    );

                                wrapper.carrierCode =
                                    String.valueOf(
                                        marketingCarrier.get(
                                            'iata_code'
                                        )
                                    );

                                wrapper.flightNumber =
                                    String.valueOf(
                                        segment.get(
                                            'marketing_carrier_flight_number'
                                        )
                                    );

                                wrapper.origin =
                                    String.valueOf(
                                        originAirport.get(
                                            'iata_code'
                                        )
                                    );

                                wrapper.destination =
                                    String.valueOf(
                                        destinationAirport.get(
                                            'iata_code'
                                        )
                                    );

                                String departTime =
                                    String.valueOf(
                                        segment.get(
                                            'departing_at'
                                        )
                                    );

                                String arriveTime =
                                    String.valueOf(
                                        segment.get(
                                            'arriving_at'
                                        )
                                    );

                                wrapper.departureTime =
                                    Datetime.valueOfGmt(

                                        departTime
                                            .replace('T',' ')
                                            .replace('Z','')

                                    );

                                wrapper.arrivalTime =
                                    Datetime.valueOfGmt(

                                        arriveTime
                                            .replace('T',' ')
                                            .replace('Z','')

                                    );
                                                             }

                            // -----------------------------
                            // Segment Details
                            // -----------------------------

                            FlightOfferWrapper.SegmentWrapper sw =
                                new FlightOfferWrapper.SegmentWrapper();

                            sw.departureAirport =
                                String.valueOf(
                                    originAirport.get(
                                        'iata_code'
                                    )
                                );

                            sw.arrivalAirport =
                                String.valueOf(
                                    destinationAirport.get(
                                        'iata_code'
                                    )
                                );

                            sw.carrierCode =
                                String.valueOf(
                                    marketingCarrier.get(
                                        'iata_code'
                                    )
                                );

                            sw.flightNumber =
                                String.valueOf(
                                    segment.get(
                                        'marketing_carrier_flight_number'
                                    )
                                );

                            String dep =
                                String.valueOf(
                                    segment.get(
                                        'departing_at'
                                    )
                                );

                            String arr =
                                String.valueOf(
                                    segment.get(
                                        'arriving_at'
                                    )
                                );

                            sw.departureTime =
                                Datetime.valueOfGmt(
                                    dep.replace('T',' ')
                                       .replace('Z','')
                                );

                            sw.arrivalTime =
                                Datetime.valueOfGmt(
                                    arr.replace('T',' ')
                                       .replace('Z','')
                                );

                            wrapper.segments.add(sw);

                            order++;

                        } // End Segment Loop

                    } // End Slice Check

                    // Add Wrapper to Result List
                    flightOffers.add(wrapper);

                } // End Offer Loop
                
                            } // End Status Code Check

        }
        catch(Exception e){

            System.debug(
                'Duffel Error : ' +
                e.getMessage()
            );

            throw new AuraHandledException(

                'Unable to search flights. ' +
                e.getMessage()

            );

        }

        return flightOffers;

    }

}