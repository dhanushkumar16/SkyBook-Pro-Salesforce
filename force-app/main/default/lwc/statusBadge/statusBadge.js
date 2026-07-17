import { LightningElement, api } from 'lwc';

export default class StatusBadge extends LightningElement {

    @api value;

    get badgeClass() {

        if (this.value === 'Confirmed') {
            return 'slds-theme_success';
        }

        if (this.value === 'Cancelled') {
            return 'slds-theme_error';
        }

        return 'slds-theme_warning';

    }

}