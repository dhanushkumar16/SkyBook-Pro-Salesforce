public with sharing class RevenueAnalyticsService {

    public static List<AggregateResult> getMonthlyRevenue() {

        return [
            SELECT CALENDAR_MONTH(Booking_Date__c) month,
                   SUM(Total_Amount__c) revenue
            FROM Booking__c
            GROUP BY CALENDAR_MONTH(Booking_Date__c)
        ];
    }
}