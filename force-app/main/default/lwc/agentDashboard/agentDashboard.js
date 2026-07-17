import { LightningElement, wire } from 'lwc';

import getDashboardData
from '@salesforce/apex/AgentDashboardService.getDashboardData';

import { refreshApex } from '@salesforce/apex';

import { subscribe, MessageContext }
from 'lightning/messageService';

import CANCELLATION_EVENT
from '@salesforce/messageChannel/CancellationEvent__c';

import BOOKING_UPDATE_EVENT
from '@salesforce/messageChannel/BookingUpdateEvent__c';

export default class AgentDashboard extends LightningElement {

    dashboard = {
    todaysBookings: 0,
    todaysRevenue: 0,
    pendingGroupApprovals: 0,
    activeCancellationCases: 0,

    totalBookings: 0,
    confirmedBookings: 0,
    cancelledBookings: 0,
    revenue: 0,
    refunds: 0
};

    wiredResult;

    subscription = null;
    bookingSubscription = null;

    @wire(MessageContext)
    messageContext;

    @wire(getDashboardData)
    wiredDashboard(result){

        this.wiredResult = result;

        const { data, error } = result;

        if(data){

            this.dashboard = data;

        }

        else if(error){

            console.error(error);

        }

    }

    connectedCallback(){

        this.subscribeToMessage();

    }

    subscribeToMessage(){
        if(this.subscription){
            return;
        }

        this.subscription = subscribe(

            this.messageContext,

            CANCELLATION_EVENT,

            () => {

                refreshApex(this.wiredResult);

            }

        );

        if (this.bookingSubscription) {
            return;
        }

        this.bookingSubscription = subscribe(

            this.messageContext,

            BOOKING_UPDATE_EVENT,

            () => {

                refreshApex(this.wiredResult);

            }

        );

    }
    handleSearchFlight() {

        this.dispatchEvent(
            new CustomEvent('searchflight', {
                bubbles: true,
                composed: true
            })
        );

    }

}