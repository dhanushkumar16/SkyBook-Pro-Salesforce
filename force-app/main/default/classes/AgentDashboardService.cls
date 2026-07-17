public with sharing class AgentDashboardService {
    
    public class DashboardWrapper {
        @AuraEnabled
        public Integer todaysBookings;
        
        @AuraEnabled
        public Decimal todaysRevenue;
        
        @AuraEnabled
        public Integer pendingGroupApprovals;
        
        @AuraEnabled
        public Integer activeCancellationCases;
        
        @AuraEnabled
        public Integer totalBookings;
        
        @AuraEnabled
        public Integer confirmedBookings;
        
        @AuraEnabled
        public Integer cancelledBookings;
        
        @AuraEnabled
        public Decimal revenue;
        
        @AuraEnabled
        public Decimal refunds;
    }
    
    @AuraEnabled(cacheable=true)
    public static DashboardWrapper getDashboardData(){
        
        DashboardWrapper wrap = new DashboardWrapper();
        wrap.todaysBookings =
            [
            SELECT COUNT()
            FROM Booking__c
            WHERE Booking_Date__c = TODAY
        ];
        AggregateResult todayRevenue =
            [
            SELECT SUM(Total_Amount__c) total
            FROM Booking__c
            WHERE Booking_Date__c = TODAY
            AND Booking_Status__c = 'Confirmed'
        ];
        
        wrap.todaysRevenue =
            (Decimal)todayRevenue.get('total');
        
        if(wrap.todaysRevenue == null){
            
            wrap.todaysRevenue = 0;
            
        }
        wrap.activeCancellationCases =
            [
            SELECT COUNT()
            FROM Refund__c
            WHERE Refund_Status__c != 'Completed'
        ];
        wrap.pendingGroupApprovals =
            [
            SELECT COUNT()
            FROM Booking__c
            WHERE Number_of_Seats__c >= 10
            AND Booking_Status__c = 'Draft'
        ];
        
        wrap.totalBookings =
            [
            SELECT COUNT()
            FROM Booking__c
        ];
        
        wrap.confirmedBookings =
            [
            SELECT COUNT()
            FROM Booking__c
            WHERE Booking_Status__c='Confirmed'
        ];
        
        wrap.cancelledBookings =
            [
            SELECT COUNT()
            FROM Booking__c
            WHERE Booking_Status__c='Cancelled'
        ];
        
        AggregateResult revenue =
            [
            SELECT SUM(Total_Amount__c) total
            FROM Booking__c
            WHERE Booking_Status__c='Confirmed'
        ];
        
        wrap.revenue = (Decimal)revenue.get('total');
        
        if (wrap.revenue == null) {
            wrap.revenue = 0;
        }
        
        AggregateResult refund =
            [
            SELECT SUM(Refund_Amount__c) total
            FROM Refund__c
        ];
        
        wrap.refunds = (Decimal)refund.get('total');
        
        if (wrap.refunds == null) {
            wrap.refunds = 0;
        }
        
        return wrap;
        
    }
    
}