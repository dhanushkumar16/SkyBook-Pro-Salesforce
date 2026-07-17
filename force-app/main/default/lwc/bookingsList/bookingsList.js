import { LightningElement, wire } from 'lwc';

import getRecentBookings
from '@salesforce/apex/RecentBookingsService.getRecentBookings';

import { refreshApex } from '@salesforce/apex';

import { subscribe, MessageContext }
from 'lightning/messageService';

import CANCELLATION_EVENT
from '@salesforce/messageChannel/CancellationEvent__c';

import BOOKING_UPDATE_EVENT
from '@salesforce/messageChannel/BookingUpdateEvent__c';

const COLUMNS = [

    {
        label:'PNR',
        fieldName:'Name'
    },

    {
        label:'Passenger',
        fieldName:'passengerName'
    },

    {
        label:'Flight',
        fieldName:'flightName'
    },

    {
        label:'Status',
        fieldName:'Booking_Status__c'
    },

    {
        label:'Amount',
        fieldName:'Total_Amount__c',
        type:'currency',
        typeAttributes: {
            currencyCode: 'USD'
        }
    },

    {
        label:'Booking Date',
        fieldName:'Booking_Date__c',
        type:'date'
    }

];

export default class BookingsList extends LightningElement {

    columns = COLUMNS;

    bookings=[];

    wiredResult;

    subscription = null;
    cancelSubscription = null;

    @wire(MessageContext)
    messageContext;

    connectedCallback() {

        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                BOOKING_UPDATE_EVENT,
                () => {
                    refreshApex(this.wiredResult);
                }
            );
        }

        if (!this.cancelSubscription) {
            this.cancelSubscription = subscribe(
                this.messageContext,
                CANCELLATION_EVENT,
                () => {
                    refreshApex(this.wiredResult);
                }
            );
        }

    }

    @wire(getRecentBookings)

    wiredBookings(result){

        this.wiredResult = result;

        const { data, error } = result;

        if(data){

            this.bookings = data.map(row=>{

                return{

                    ...row,

                    passengerName: row.Passenger__r
                        ? row.Passenger__r.Name
                        : '',

                    flightName: row.Flight__r
                        ? row.Flight__r.Name
                        : ''

                };

            });

        }

        else if(error){

            console.error(error);

        }

    }

}