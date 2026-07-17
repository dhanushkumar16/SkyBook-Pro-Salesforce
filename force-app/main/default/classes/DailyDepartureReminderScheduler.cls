global class DailyDepartureReminderScheduler
implements Schedulable{

    global void execute(SchedulableContext sc){

        System.enqueueJob(
            new DepartureReminderQueueable()
        );

    }

}