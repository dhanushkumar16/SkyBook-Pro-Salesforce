import { LightningElement, api, wire } from 'lwc';

import getRefundStatus
    from '@salesforce/apex/RefundService.getRefundStatus';

export default class RefundStatusTracker extends LightningElement {

    @api bookingId;

    status;

    @wire(getRefundStatus, { bookingId: '$bookingId' })
    wiredStatus({ error, data }) {

        if (data) {
            this.status = data;
        }
        else if (error) {
            console.error(error);
        }

    }

    get initiatedClass() {

        return this.status === 'Initiated'
            ? 'active'
            : 'completed';

    }

    get processingClass() {

        if (this.status === 'Processing') {
            return 'active';
        }

        if (this.status === 'Completed') {
            return 'completed';
        }

        return '';

    }

    get completedClass() {

        return this.status === 'Completed'
            ? 'active'
            : '';

    }

}