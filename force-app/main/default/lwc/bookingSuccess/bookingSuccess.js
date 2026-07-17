import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class BookingSuccess extends NavigationMixin(LightningElement) {

    @api bookingId;
    @api bookingName;
    @api selectedOffer;
    @api selectedReturnOffer;
    @api passengers;

    get hasReturnOffer() {
        return !!(this.selectedReturnOffer && this.selectedReturnOffer.offerId);
    }

    get passengerCount() {
        return this.passengers ? this.passengers.length : 0;
    }

    viewBooking() {

        this[NavigationMixin.Navigate]({

            type: 'standard__recordPage',

            attributes: {

                recordId: this.bookingId,
                objectApiName: 'Booking__c',
                actionName: 'view'

            }

        });

    }

    searchAgain() {

        window.location.reload();

    }

    goDashboard() {

        // For now simply reload the app.
        // Later you can navigate to a custom Dashboard page.
        window.location.reload();

    }

}