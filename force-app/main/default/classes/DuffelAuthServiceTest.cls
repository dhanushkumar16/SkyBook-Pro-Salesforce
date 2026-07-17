@isTest
public class DuffelAuthServiceTest {

    @isTest
    static void testGetAccessToken() {

        Test.startTest();

        String token = DuffelAuthService.getAccessToken();

        Test.stopTest();

        System.assertNotEquals(
            null,
            token,
            'Token should not be null'
        );

        System.assert(
            token.length() > 0,
            'Token should not be empty'
        );
    }
}