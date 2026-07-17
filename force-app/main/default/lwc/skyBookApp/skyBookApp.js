import { LightningElement, track } from 'lwc';

import searchFlights
    from '@salesforce/apex/DuffelFlightSearchService.searchFlights';

export default class SkyBookApp extends LightningElement {

    // ------------------------------------
    // Top Nav Tab: booking | mybookings | agent
    // ------------------------------------
    activeTab = 'booking';

    // ------------------------------------
    // Wizard Step:
    //   search | results | returnResults | passengers | confirm | success
    // ------------------------------------
    currentStep = 'search';

    // Trip Type & Return Date (from search form)
    tripType = 'OneWay';
    returnDate = null;

    // Outbound Flight Search Results
    @track flightOffers = [];

    // Return Flight Search Results (round-trip only)
    @track returnFlightOffers = [];

    loading = false;
    noResultsFound = false;

    // Selected Flights
    selectedOffer = null;
    selectedReturnOffer = null;

    // Passenger Count
    selectedPassengers = 1;

    // International Route
    isInternational = false;

    // Passenger Details
    @track passengers = [];

    bookingId;
    bookingName;

    // These will be set later
    contactId = null;
    flightId = null;

    // ------------------------------------
    // Search Flights
    // ------------------------------------

    async handleFlightSearch(event) {

        this.loading = true;
        this.noResultsFound = false;

        this.flightOffers = [];
        this.returnFlightOffers = [];
        this.selectedOffer = null;
        this.selectedReturnOffer = null;
        this.passengers = [];

        this.selectedPassengers = event.detail.adults;
        this.tripType = event.detail.tripType;
        this.returnDate = event.detail.returnDate;

        try {

            const outboundResult = await searchFlights({

                origin: event.detail.origin,
                destination: event.detail.destination,
                departureDate: event.detail.departureDate,
                adults: event.detail.adults,
                cabinClass: event.detail.cabinClass

            });

            this.flightOffers = outboundResult;

            // Round-Trip: also search the reverse leg on the return date.
            // The search Apex method is generic for a single leg, so we
            // just call it again with origin/destination swapped.
            if (this.tripType === 'RoundTrip' && this.returnDate) {

                const returnResult = await searchFlights({

                    origin: event.detail.destination,
                    destination: event.detail.origin,
                    departureDate: this.returnDate,
                    adults: event.detail.adults,
                    cabinClass: event.detail.cabinClass

                });

                this.returnFlightOffers = returnResult;

            }

            if (this.flightOffers && this.flightOffers.length > 0) {
                this.currentStep = 'results';
            } else {
                this.noResultsFound = true;
            }

        }
        catch (error) {

            console.error(error);

            alert(
                error.body ?
                    error.body.message :
                    error.message
            );

        }
        finally {

            this.loading = false;

        }

    }

    // ------------------------------------
    // Outbound Flight Selected
    // ------------------------------------

    handleOfferSelected(event) {

        this.selectedOffer = event.detail;

        // Temporary
        this.isInternational = true;

        // Round-Trip: go pick the return flight next.
        // One-Way: straight to passenger details.
        if (this.isRoundTrip && this.hasReturnResults) {
            this.currentStep = 'returnResults';
        } else {
            this.currentStep = 'passengers';
        }

    }

    // ------------------------------------
    // Return Flight Selected
    // ------------------------------------

    handleReturnOfferSelected(event) {

        this.selectedReturnOffer = event.detail;

        this.currentStep = 'passengers';

    }

    // ------------------------------------
    // Passenger Validation Completed
    // ------------------------------------

    handlePassengersValidated(event) {

        this.passengers = event.detail.passengers;

        this.currentStep = 'confirm';

    }

    // ------------------------------------
    // Booking Created
    // ------------------------------------

    handleBookingCreated(event) {

        this.bookingId = event.detail.bookingId;
        this.bookingName = event.detail.bookingName;
        this.selectedOffer = event.detail.selectedOffer;
        this.selectedReturnOffer = event.detail.selectedReturnOffer;
        this.passengers = event.detail.passengers;

        this.currentStep = 'success';

    }

    // ------------------------------------
    // Back / Reset Navigation
    // ------------------------------------

    handleBackToSearch() {

        this.currentStep = 'search';
        this.flightOffers = [];
        this.returnFlightOffers = [];
        this.selectedOffer = null;
        this.selectedReturnOffer = null;
        this.noResultsFound = false;

    }

    handleBackToResults() {

        this.currentStep = 'results';
        this.selectedOffer = null;

    }

    handleBackToReturnResults() {

        this.currentStep = 'returnResults';
        this.selectedReturnOffer = null;

    }

    // Passenger step's Back button: return leg picker for round-trip,
    // outbound results for one-way.
    handleBackToPassengersPrevious() {

        if (this.isRoundTrip) {
            this.handleBackToReturnResults();
        } else {
            this.handleBackToResults();
        }

    }

    handleBackToPassengers() {

        this.currentStep = 'passengers';

    }

    handleNewSearch() {

        this.currentStep = 'search';
        this.flightOffers = [];
        this.returnFlightOffers = [];
        this.selectedOffer = null;
        this.selectedReturnOffer = null;
        this.passengers = [];
        this.bookingId = null;
        this.bookingName = null;
        this.noResultsFound = false;
        this.tripType = 'OneWay';
        this.returnDate = null;

    }

    // ------------------------------------
    // Top Nav Handlers
    // ------------------------------------

    handleTabClick(event) {
        this.activeTab = event.currentTarget.dataset.tab;
    }

    // Fired by c-agent-dashboard's "Search New Flight" button —
    // routes into the same booking wizard, reset to the search step.
    handleAgentSearchFlight() {
        this.activeTab = 'booking';
        this.currentStep = 'search';
    }

    get isBookingTab() {
        return this.activeTab === 'booking';
    }

    get isMyBookingsTab() {
        return this.activeTab === 'mybookings';
    }

    get isAgentTab() {
        return this.activeTab === 'agent';
    }

    get bookingTabClass() {
        return this.isBookingTab ? 'sb-navtab sb-navtab_active' : 'sb-navtab';
    }

    get myBookingsTabClass() {
        return this.isMyBookingsTab ? 'sb-navtab sb-navtab_active' : 'sb-navtab';
    }

    get agentTabClass() {
        return this.isAgentTab ? 'sb-navtab sb-navtab_active' : 'sb-navtab';
    }

    // ------------------------------------
    // Step Getters
    // ------------------------------------

    get isRoundTrip() {
        return this.tripType === 'RoundTrip';
    }

    get isSearchStep() {
        return this.currentStep === 'search';
    }

    get isResultsStep() {
        return this.currentStep === 'results';
    }

    get isReturnResultsStep() {
        return this.currentStep === 'returnResults';
    }

    get isPassengersStep() {
        return this.currentStep === 'passengers';
    }

    get isConfirmStep() {
        return this.currentStep === 'confirm';
    }

    get isSuccessStep() {
        return this.currentStep === 'success';
    }

    get hasResults() {
        return this.flightOffers && this.flightOffers.length > 0;
    }

    get hasReturnResults() {
        return this.returnFlightOffers && this.returnFlightOffers.length > 0;
    }

    // Maps the wizard's fine-grained step to the 4 progress-indicator steps
    get progressStep() {
        if (this.currentStep === 'results' || this.currentStep === 'returnResults') {
            return 'search';
        }
        return this.currentStep;
    }

    // Only show the progress bar while inside the booking flow
    get showProgress() {
        return this.currentStep !== 'search' || this.hasResults || this.noResultsFound;
    }

}
