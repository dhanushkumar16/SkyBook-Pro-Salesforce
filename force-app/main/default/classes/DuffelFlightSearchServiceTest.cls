@isTest
private class DuffelFlightSearchServiceTest {

    @isTest
    static void testSearchEconomy(){

        Test.setMock(
            HttpCalloutMock.class,
            new DuffelFlightSearchMock()
        );

        Test.startTest();

        List<FlightOfferWrapper> result =
            DuffelFlightSearchService.searchFlights(

                'HYD',
                'DEL',
                Date.today().addDays(5),
                2,
                'Economy'
            );

        Test.stopTest();

        System.assertEquals(1,result.size());

        FlightOfferWrapper f=result[0];

        System.assertEquals('offer123',f.offerId);
        System.assertEquals('5000.00',f.totalAmount);
        System.assertEquals('USD',f.currencyCode);
        System.assertEquals('Air India',f.airlineName);
        System.assertEquals('AI',f.carrierCode);
        System.assertEquals('101',f.flightNumber);
        System.assertEquals('HYD',f.origin);
        System.assertEquals('DEL',f.destination);
        System.assertEquals('Economy',f.seatClass);
        System.assertEquals(2,f.seatsAvailable);
        System.assertEquals('PT2H',f.duration);

        System.assertEquals(
            1,
            f.segments.size()
        );
    }

    @isTest
    static void testSearchBusiness(){

        Test.setMock(
            HttpCalloutMock.class,
            new DuffelFlightSearchMock()
        );

        Test.startTest();

        List<FlightOfferWrapper> result =
            DuffelFlightSearchService.searchFlights(

                'HYD',
                'DEL',
                Date.today().addDays(3),
                1,
                'Business'
            );

        Test.stopTest();

        System.assertEquals(
            'Business',
            result[0].seatClass
        );
    }

    @isTest
    static void testSearchFirst(){

        Test.setMock(
            HttpCalloutMock.class,
            new DuffelFlightSearchMock()
        );

        Test.startTest();

        List<FlightOfferWrapper> result =
            DuffelFlightSearchService.searchFlights(

                'HYD',
                'DEL',
                Date.today().addDays(3),
                1,
                'First'
            );

        Test.stopTest();

        System.assertEquals(
            'First Class',
            result[0].seatClass
        );
    }

    @isTest
    static void testDefaultValues(){

        Test.setMock(
            HttpCalloutMock.class,
            new DuffelFlightSearchMock()
        );

        Test.startTest();

        List<FlightOfferWrapper> result =
            DuffelFlightSearchService.searchFlights(

                'HYD',
                'DEL',
                Date.today().addDays(2),
                null,
                null
            );

        Test.stopTest();

        System.assertEquals(
            'Economy',
            result[0].seatClass
        );

        System.assertEquals(
            1,
            result[0].seatsAvailable
        );
    }

   @isTest
static void testFailure(){

    Test.setMock(
        HttpCalloutMock.class,
        new DuffelFlightSearchFailureMock()
    );

    Test.startTest();

    List<FlightOfferWrapper> result =
        DuffelFlightSearchService.searchFlights(

            'HYD',
            'DEL',
            Date.today(),
            1,
            'Economy'
        );

    Test.stopTest();

    System.assertEquals(
        0,
        result.size()
    );
}
}