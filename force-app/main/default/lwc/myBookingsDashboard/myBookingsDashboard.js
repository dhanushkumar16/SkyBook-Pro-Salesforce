import cancelBooking
    from '@salesforce/apex/BookingHistoryService.cancelBooking';

import { refreshApex }
    from '@salesforce/apex';

import { ShowToastEvent }
    from 'lightning/platformShowToastEvent';
import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getMyBookings
    from '@salesforce/apex/BookingHistoryService.getMyBookings';
import { publish, subscribe, MessageContext }
    from 'lightning/messageService';
import CANCELLATION_EVENT
    from '@salesforce/messageChannel/CancellationEvent__c';
import BOOKING_UPDATE_EVENT
    from '@salesforce/messageChannel/BookingUpdateEvent__c';

export default class MyBookingsDashboard extends NavigationMixin(LightningElement) {
    columns = [

        {
            label: 'PNR',
            fieldName: 'Name'
        },

        {
            label: 'Flight',
            fieldName: 'flightName'
        },

        {
            label: 'Departure Date',
            fieldName: 'departureDate',
            type: 'date'
        },
        {
            label: 'Status',
            fieldName: 'Booking_Status__c',
            type: 'statusBadge',
            typeAttributes: {
                value: {
                    fieldName: 'Booking_Status__c'
                }
            }
        },

        {
            label: 'Seat Class',
            fieldName: 'Seat_Class__c'
        },

        {
            label: 'Total Amount',
            fieldName: 'Total_Amount__c',
            type: 'currency',
            typeAttributes: {
                currencyCode: 'USD'
            }
        },
        {
            type: 'action',
            typeAttributes: {
                rowActions: [
                    {
                        label: 'View Details',
                        name: 'view'
                    },
                    {
                        label: 'Cancel Booking',
                        name: 'cancel'
                    },
                    {
                        label: 'Download Itinerary',
                        name: 'download'
                    }
                ]
            }
        }

    ];




    @track bookings = [];
    allBookings = [];
    showCancelModal = false;
    showBookingDetails = false;
    showItinerary = false;

    selectedItineraryBookingId;

    selectedRecordId;

    selectedBookingId;
    selectedBooking;
    cancelReason = '';

    wiredResult;
    @wire(MessageContext)
    messageContext;

    subscription = null;

    connectedCallback() {

        if (this.subscription) {
            return;
        }

        this.subscription = subscribe(
            this.messageContext,
            BOOKING_UPDATE_EVENT,
            () => {
                refreshApex(this.wiredResult);
            }
        );

    }

    @wire(getMyBookings)
    wiredBookings(result) {

        this.wiredResult = result;

        const { error, data } = result;

        if (data) {
            console.log('Bookings:', data);

            this.allBookings = data.map(row => {

                return {

                    ...row,

                    flightName: row.Flight__r
                        ? row.Flight__r.Name
                        : '',

                    departureDate: row.Flight__r
                        ? row.Flight__r.Departure_DateTime__c
                        : ''

                };

            });
            this.bookings = [...this.allBookings];

        }

        else if (error) {

            console.error(error);

        }

    }
    handleRowAction(event) {

        const action = event.detail.action.name;

        const row = event.detail.row;

        console.log('Action =', action);
        console.log('Record Id =', row.Id);

        if (action === 'view') {
            this.selectedRecordId = row.Id;
            this.showBookingDetails = true;

        }



        else if (action === 'cancel') {

            this.selectedBookingId = row.Id;
            this.selectedBooking = row;

            this.showCancelModal = true;

        }

        else if (action === 'download') {

            this.selectedItineraryBookingId = row.Id;

            this.showItinerary = true;

        }

    }
    showAll() {

        this.bookings = [...this.allBookings];

    }

    showUpcoming() {

        const today = new Date();

        this.bookings = this.allBookings.filter(

            booking => new Date(booking.departureDate) >= today

        );

    }

    showPast() {

        const today = new Date();

        this.bookings = this.allBookings.filter(

            booking => new Date(booking.departureDate) < today

        );

    }

    showCancelled() {

        this.bookings = this.allBookings.filter(

            booking => booking.Booking_Status__c === 'Cancelled'

        );

    }
    closeModal() {

        this.showCancelModal = false;

    }
    handleReasonChange(event) {

        this.cancelReason = event.target.value;

    }

    async confirmCancel() {

        try {

            await cancelBooking({

                bookingId: this.selectedBookingId,
                reason: this.cancelReason

            });
            publish(
                this.messageContext,
                CANCELLATION_EVENT,
                {
                    bookingId: this.selectedBookingId
                }
            );

            this.dispatchEvent(

                new ShowToastEvent({

                    title: 'Success',

                    message: 'Booking Cancelled Successfully',

                    variant: 'success'

                })

            );

            this.showCancelModal = false;
            this.cancelReason = '';

            await refreshApex(this.wiredResult);

        }

        catch (error) {

            console.error(error);

            this.dispatchEvent(

                new ShowToastEvent({

                    title: 'Error',

                    message: 'Unable to cancel booking.',

                    variant: 'error'

                })

            );

        }

    }
    get disableCancelButton() {

        return !this.cancelReason;

    }
    closeBookingDetails() {

        this.showBookingDetails = false;

    }
    closeItinerary() {

        this.showItinerary = false;

    }

}