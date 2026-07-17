import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getBookingSegments
    from '@salesforce/apex/BookingHistoryService.getBookingSegments';

const FIELDS = ['Booking__c.Booking_Status__c', 'Booking__c.Name'];

export default class BookingDetails extends LightningElement {

    @api recordId;

    bookingStatus;
    pnr;

    segments = [];

    @wire(getRecord, {
        recordId: '$recordId',
        fields: FIELDS
    })
    wiredBooking({ data, error }) {
        if (data) {
            this.bookingStatus = data.fields.Booking_Status__c.value;
            this.pnr = data.fields.Name.value;
        } else if (error) {
            console.error(error);
        }
    }

    @wire(getBookingSegments, { bookingId: '$recordId' })
    wiredSegments({ data, error }) {
        if (data) {
            this.segments = data.map(seg => {
                return {
                    ...seg,
                    legLabel: seg.Segment_Order__c === 1 ? 'Departing Flight' : 'Return Flight'
                };
            });
        } else if (error) {
            console.error(error);
        }
    }

    get isRoundTrip() {
        return this.segments && this.segments.length > 1;
    }

    get showRefundTracker() {
        return this.bookingStatus === 'Cancelled';
    }

}