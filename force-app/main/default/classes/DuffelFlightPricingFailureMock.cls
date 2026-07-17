@isTest
global class DuffelFlightPricingFailureMock
implements HttpCalloutMock {

    global HttpResponse respond(HttpRequest req) {

        HttpResponse res = new HttpResponse();

        res.setStatusCode(500);

        res.setBody(
            '{"errors":[{"title":"Internal Error"}]}'
        );

        return res;
    }
}