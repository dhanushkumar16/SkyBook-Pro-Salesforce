public with sharing class DuffelAuthService {

    public static String getAccessToken() {

        Duffel_Config__mdt config =
            Duffel_Config__mdt.getInstance('Default');

        if(config == null){
            throw new AuraHandledException(
                'Duffel Configuration Missing'
            );
        }

        return config.API_Token__c;
    }
}