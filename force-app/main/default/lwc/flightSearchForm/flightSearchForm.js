import { LightningElement, api } from 'lwc';

export default class FlightSearchForm extends LightningElement {

    // Public Properties
    @api initialOrigin = '';
    @api initialDestination = '';

    // Reactive Variables
    origin = '';
    destination = '';
    departureDate = '';
    returnDate = '';
    tripType = 'OneWay';
    cabinClass = 'Economy';
    adults = 1;
    loading = false;

    connectedCallback() {
        this.origin = this.initialOrigin;
        this.destination = this.initialDestination;
    }

    // Radio Button Options
    tripTypeOptions = [
        { label: 'One-Way', value: 'OneWay' },
        { label: 'Round-Trip', value: 'RoundTrip' }
    ];

    // Cabin Options
    cabinOptions = [
        { label: 'Economy', value: 'Economy' },
        { label: 'Business', value: 'Business' },
        { label: 'First', value: 'First' }
    ];

    // Show Return Date only for Round Trip
    get isRoundTrip() {
        return this.tripType === 'RoundTrip';
    }

    handleOriginChange(event) {
        this.origin = event.target.value.toUpperCase();
    }

    handleDestinationChange(event) {
        this.destination = event.target.value.toUpperCase();
    }

    handleDepartureDateChange(event) {
        this.departureDate = event.target.value;
    }

    handleReturnDateChange(event) {
        this.returnDate = event.target.value;
    }

    handleTripTypeChange(event) {
        this.tripType = event.detail.value;
    }

    handleCabinChange(event) {
        this.cabinClass = event.detail.value;
    }

    handleAdultsChange(event) {
        this.adults = Number(event.target.value);
    }

    handleSearch() {

        // Validation
        if (!this.validateForm()) {
            return;
        }

        this.loading = true;

        // Send data to Parent
        this.dispatchEvent(
            new CustomEvent('flightsearch', {
                detail: {
                    origin: this.origin,
                    destination: this.destination,
                    departureDate: this.departureDate,
                    returnDate: this.returnDate,
                    tripType: this.tripType,
                    cabinClass: this.cabinClass,
                    adults: this.adults
                }
            })
        );

        // Spinner (temporary)
        setTimeout(() => {
            this.loading = false;
        }, 1000);
    }

    validateForm() {

        if (this.origin === this.destination) {
            alert('Origin and Destination cannot be the same.');
            return false;
        }

        const today = new Date().toISOString().split('T')[0];

        if (this.departureDate <= today) {
            alert('Departure Date must be a future date.');
            return false;
        }

        if (this.adults < 1) {
            alert('At least one adult is required.');
            return false;
        }

        if (this.tripType === 'RoundTrip') {

            if (!this.returnDate) {
                alert('Please select a Return Date for a Round-Trip search.');
                return false;
            }

            if (this.returnDate <= this.departureDate) {
                alert('Return Date must be after the Departure Date.');
                return false;
            }

        }

        return true;
    }

}