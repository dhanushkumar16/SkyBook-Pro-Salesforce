@isTest
public class DuffelFlightPricingServiceTest {

    @isTest
    static void testConfirmPriceSuccess() {

        Test.setMock(
            HttpCalloutMock.class,
            new DuffelFlightPricingMock()
        );

        Test.startTest();

        FlightOfferWrapper wrapper =
            DuffelFlightPricingService.confirmPrice(
                'offer_001'
            );

        Test.stopTest();

        System.assertNotEquals(null, wrapper);
        System.assertEquals('offer_001', wrapper.offerId);
        System.assertEquals('5500', wrapper.totalAmount);
        System.assertEquals('USD', wrapper.currencyCode);
        System.assertEquals('Economy', wrapper.seatClass);
        System.assertEquals('Air India', wrapper.airlineName);
        System.assertEquals('DEL', wrapper.origin);
        System.assertEquals('BOM', wrapper.destination);
    }

    @isTest
static void testConfirmPriceFailure() {

    Test.setMock(
        HttpCalloutMock.class,
        new DuffelFlightPricingFailureMock()
    );

    Boolean exceptionThrown = false;

    Test.startTest();

    try {

        DuffelFlightPricingService.confirmPrice(
            'offer_001'
        );

    } catch (Exception e) {

        exceptionThrown = true;
        System.debug(e.getMessage());
    }

    Test.stopTest();

    System.assertEquals(true, exceptionThrown);
    }
}