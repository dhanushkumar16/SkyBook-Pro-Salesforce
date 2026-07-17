import { LightningElement, api } from 'lwc';

export default class FlightResultCard extends LightningElement {

    @api offer;

    handleSelect() {

        console.log('Card Selected');

        this.dispatchEvent(
            new CustomEvent('offerselected', {
                detail: this.offer,
                bubbles: true,
                composed: true
            })
        );

    }

}