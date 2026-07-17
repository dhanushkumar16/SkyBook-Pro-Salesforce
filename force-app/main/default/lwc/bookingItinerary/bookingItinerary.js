import { LightningElement, api, wire } from 'lwc';

import getBooking
    from '@salesforce/apex/BookingItineraryService.getBooking';

import getBookingSegments
    from '@salesforce/apex/BookingHistoryService.getBookingSegments';

export default class BookingItinerary extends LightningElement {

    @api bookingId;

    booking;
    segments = [];

    @wire(getBooking, { bookingId: '$bookingId' })

    wiredBooking({ error, data }) {

        if (data) {

            this.booking = data;

        }

        else if (error) {

            console.error(error);

        }

    }

    @wire(getBookingSegments, { bookingId: '$bookingId' })

    wiredSegments({ error, data }) {

        if (data) {

            this.segments = data;

        }

        else if (error) {

            console.error(error);

        }

    }

    // The return leg is whichever segment isn't the first one.
    get returnSegment() {

        if (!this.segments || this.segments.length < 2) {
            return null;
        }

        return this.segments.find(s => s.Segment_Order__c !== 1);

    }

    get hasReturnLeg() {
        return !!this.returnSegment;
    }

    handlePrint() {

        window.print();

    }

}