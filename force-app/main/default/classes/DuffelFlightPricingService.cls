public with sharing class DuffelFlightPricingService {

    @AuraEnabled(cacheable=false)
    public static FlightOfferWrapper confirmPrice(String offerId) {

        FlightOfferWrapper wrapper = new FlightOfferWrapper();

        try {

            Http http = new Http();
            HttpRequest req = new HttpRequest();

            req.setEndpoint(
                'callout:Duffel_API/air/offers/' + offerId
            );

            req.setMethod('GET');

            req.setHeader(
                'Duffel-Version',
                'v2'
            );
           

            HttpResponse res = http.send(req);

            System.debug('Status : ' + res.getStatusCode());
            System.debug('Body : ' + res.getBody());

            if(res.getStatusCode() == 200){

                Map<String,Object> response =
                    (Map<String,Object>)
                    JSON.deserializeUntyped(res.getBody());

                Map<String,Object> offer =
                    (Map<String,Object>)
                    response.get('data');

                wrapper.offerId =
                    String.valueOf(
                        offer.get('id')
                    );

                wrapper.totalAmount =
                    String.valueOf(
                        offer.get('total_amount')
                    );

                wrapper.currencyCode =
                    String.valueOf(
                        offer.get('total_currency')
                    );

                wrapper.seatClass = 'Economy';

                List<Object> slices =
                    (List<Object>)offer.get('slices');

                if(slices != null && !slices.isEmpty()){

                    Map<String,Object> slice =
                        (Map<String,Object>)slices[0];

                    wrapper.duration =
                        String.valueOf(
                            slice.get('duration')
                        );

                    List<Object> segments =
                        (List<Object>)slice.get('segments');

                    if(segments != null && !segments.isEmpty()){

                        Map<String,Object> segment =
                            (Map<String,Object>)segments[0];

                        Map<String,Object> carrier =
                            (Map<String,Object>)
                            segment.get('marketing_carrier');

                        Map<String,Object> origin =
                            (Map<String,Object>)
                            segment.get('origin');

                        Map<String,Object> destination =
                            (Map<String,Object>)
                            segment.get('destination');

                        wrapper.airlineName =
                            String.valueOf(
                                carrier.get('name')
                            );

                        wrapper.carrierCode =
                            String.valueOf(
                                carrier.get('iata_code')
                            );

                        wrapper.flightNumber =
                            String.valueOf(
                                segment.get(
                                    'marketing_carrier_flight_number'
                                )
                            );

                        wrapper.origin =
                            String.valueOf(
                                origin.get('iata_code')
                            );

                        wrapper.destination =
                            String.valueOf(
                                destination.get('iata_code')
                            );

                        wrapper.departureTime =
                            Datetime.valueOfGmt(
                                String.valueOf(
                                    segment.get('departing_at')
                                ).replace('T',' ')
                                 .replace('Z','')
                            );

                        wrapper.arrivalTime =
                            Datetime.valueOfGmt(
                                String.valueOf(
                                    segment.get('arriving_at')
                                ).replace('T',' ')
                                 .replace('Z','')
                            );
                    }
                }
            }
            else{

                throw new AuraHandledException(
                    'Unable to confirm price. Status : '
                    + res.getStatusCode()
                );
            }

        }
        catch(Exception e){

            throw new AuraHandledException(
                'Price Confirmation Failed : '
                + e.getMessage()
            );
        }

        return wrapper;
    }
}