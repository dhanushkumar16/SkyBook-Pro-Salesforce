@isTest
global class DuffelFlightSearchMock implements HttpCalloutMock {

    global HttpResponse respond(HttpRequest req) {

        HttpResponse res = new HttpResponse();

        res.setStatusCode(201);

        res.setBody(
        '{'+
        '"data":{'+
            '"offers":['+
                '{'+
                    '"id":"offer123",'+
                    '"total_amount":"5000.00",'+
                    '"total_currency":"USD",'+
                    '"available_services":[{}],'+
                    '"slices":['+
                        '{'+
                            '"duration":"PT2H",'+
                            '"segments":['+
                                '{'+
                                    '"marketing_carrier":{'+
                                        '"name":"Air India",'+
                                        '"iata_code":"AI"'+
                                    '},'+
                                    '"marketing_carrier_flight_number":"101",'+
                                    '"origin":{"iata_code":"HYD"},'+
                                    '"destination":{"iata_code":"DEL"},'+
                                    '"departing_at":"2026-08-01T10:00:00Z",'+
                                    '"arriving_at":"2026-08-01T12:00:00Z"'+
                                '}'+
                            ']'+
                        '}'+
                    ']'+
                '}'+
            ']'+
        '}'+
        '}'
        );

        return res;
    }
}