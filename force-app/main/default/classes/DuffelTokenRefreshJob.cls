public class DuffelTokenRefreshJob implements Queueable {

    public void execute(QueueableContext context) {

        // Get Duffel API Token from Custom Metadata
        String token = DuffelAuthService.getAccessToken();

        if(String.isBlank(token)){
            System.debug('Duffel API Token not found.');
            return;
        }

        System.debug('Duffel API Token Loaded Successfully.');
        System.debug('Token : ' + token);

        // Here you can call Duffel API in future
        // Example:
        // HttpRequest req = new HttpRequest();
        // req.setHeader('Authorization','Bearer ' + token);

        System.debug('Duffel Queueable Job Completed.');
    }
}