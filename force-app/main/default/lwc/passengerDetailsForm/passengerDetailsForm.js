import { LightningElement, api, track } from 'lwc';

export default class PassengerDetailsForm extends LightningElement {

    @api passengerCount = 1;

    @api internationalRoute = false;

    @track passengers = [];

    connectedCallback() {

        this.initializePassengers();

    }

    initializePassengers() {

        this.passengers = [];

        for (let i = 0; i < this.passengerCount; i++) {

            this.passengers.push({

                id: i + 1,

                firstName: '',

                lastName: '',
                email: '',

                dateOfBirth: '',

                passengerType: 'Adult',

                passportNumber: '',

                mealPreference: [],

                hasError: false,

                cssClass: 'slds-box slds-m-bottom_medium'

            });

        }

    }

    get passengerTypeOptions() {

        return [

            { label: 'Adult', value: 'Adult' },

            { label: 'Child', value: 'Child' },

            { label: 'Infant', value: 'Infant' }

        ];

    }

    get mealOptions() {

        return [

            { label: 'Vegetarian', value: 'Vegetarian' },

            { label: 'Non-Veg', value: 'Non-Veg' },

            { label: 'Vegan', value: 'Vegan' },

            { label: 'Jain', value: 'Jain' }

        ];

    }

    handleChange(event) {

        const id = Number(event.target.dataset.id);

        const field = event.target.dataset.field;

        const value = event.detail.value;

        this.passengers = this.passengers.map(passenger => {

            if (passenger.id === id) {

                return {

                    ...passenger,

                    [field]: value

                };

            }

            return passenger;

        });

    }

    @api
    validateAllPassengers() {

        let valid = true;

        this.passengers = this.passengers.map(passenger => {

            let hasError = false;

            if (!passenger.firstName) {

                hasError = true;

            }

            if (!passenger.lastName) {

                hasError = true;

            }
            if (!passenger.email ||
                !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(passenger.email)) {

                hasError = true;

            }

            if (!passenger.dateOfBirth) {

                hasError = true;

            }

            if (this.internationalRoute &&
                !passenger.passportNumber) {

                hasError = true;

            }

            if (hasError) {

                valid = false;

            }

            return {

                ...passenger,

                hasError: hasError,

                cssClass: hasError
                    ? 'slds-box slds-theme_error slds-m-bottom_medium'
                    : 'slds-box slds-m-bottom_medium'

            };

        });

        return valid;

    }

    @api
    getPassengerDetails() {

        return this.passengers;

    }

    handleValidate() {

        if (this.validateAllPassengers()) {

            this.dispatchEvent(
                new CustomEvent('passengersvalidated', {

                    detail: {

                        passengers: this.passengers

                    },

                    bubbles: true,

                    composed: true

                })
            );

        }
        else {

            alert('Please Fill All Required Passenger Details');

        }

    }

}