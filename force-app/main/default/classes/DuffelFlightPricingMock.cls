@isTest
global class DuffelFlightPricingMock implements HttpCalloutMock {

    global HttpResponse respond(HttpRequest req) {

        HttpResponse res = new HttpResponse();

        res.setStatusCode(200);

        res.setHeader(
            'Content-Type',
            'application/json'
        );

        res.setBody(
        '{' +
            '"data":{' +
                '"id":"offer_001",' +
                '"total_amount":"5500",' +
                '"total_currency":"USD",' +
                '"slices":[' +
                    '{' +
                        '"duration":"PT2H",' +
                        '"segments":[' +
                            '{' +
                                '"marketing_carrier":{' +
                                    '"name":"Air India",' +
                                    '"iata_code":"AI"' +
                                '},' +
                                '"marketing_carrier_flight_number":"101",' +
                                '"origin":{' +
                                    '"iata_code":"DEL"' +
                                '},' +
                                '"destination":{' +
                                    '"iata_code":"BOM"' +
                                '},' +
                                '"departing_at":"2026-08-10T10:00:00Z",' +
                                '"arriving_at":"2026-08-10T12:00:00Z"' +
                            '}' +
                        ']' +
                    '}' +
                ']' +
            '}' +
        '}'
        );

        return res;
    }
}