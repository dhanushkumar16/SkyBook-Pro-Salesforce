import { LightningElement, api } from 'lwc';

export default class FlightResultsList extends LightningElement {

    @api flightOffers = [];

    get hasFlights() {
        return this.flightOffers &&
               this.flightOffers.length > 0;
    }

    handleOfferSelected(event) {

        console.log('FlightResultsList received event');

        this.dispatchEvent(
            new CustomEvent('offerselected', {
                detail: event.detail,
                bubbles: true,
                composed: true
            })
        );

    }

}