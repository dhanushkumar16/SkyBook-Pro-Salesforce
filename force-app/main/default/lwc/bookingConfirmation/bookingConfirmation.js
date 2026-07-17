import { LightningElement, api, track, wire } from 'lwc';

import createBooking
    from '@salesforce/apex/BookingService.createBooking';

import { ShowToastEvent }
    from 'lightning/platformShowToastEvent';

import { publish, MessageContext }
    from 'lightning/messageService';

import BOOKING_UPDATE_EVENT
    from '@salesforce/messageChannel/BookingUpdateEvent__c';

export default class BookingConfirmation extends LightningElement {

    @wire(MessageContext)
    messageContext;

    // Flight selected from parent
    @api selectedOffer;

    // Return flight selected from parent (round-trip only)
    @api selectedReturnOffer;

    get hasReturnOffer() {
        return !!(this.selectedReturnOffer && this.selectedReturnOffer.offerId);
    }

    get combinedFare() {

        const outbound = parseFloat(this.selectedOffer && this.selectedOffer.totalAmount) || 0;

        if (!this.hasReturnOffer) {
            return outbound.toFixed(2);
        }

        const ret = parseFloat(this.selectedReturnOffer.totalAmount) || 0;

        return (outbound + ret).toFixed(2);

    }

    // Passenger Details
    @api passengers = [];

    // Salesforce Contact Id
    @api contactId;

    // Salesforce Flight Id
    @api flightId;

    @track loading = false;

    acceptedTerms = false;

    get disableButton() {

        return !this.acceptedTerms || this.loading;

    }

    handleTerms(event) {

        this.acceptedTerms = event.target.checked;

    }

    async handleBooking() {

        // -----------------------------
        // DEBUG
        // -----------------------------

        console.log('========== BOOKING DEBUG ==========');

        console.log('Contact Id:', this.contactId);
        console.log('Flight Id:', this.flightId);

        console.log('Selected Offer Object');
        console.log(this.selectedOffer);

        console.log('Selected Offer JSON');
        console.log(JSON.stringify(this.selectedOffer, null, 2));

        if (this.selectedOffer) {

            console.log('Offer Id:', this.selectedOffer.offerId);
            console.log('Origin:', this.selectedOffer.origin);
            console.log('Destination:', this.selectedOffer.destination);
            console.log('Carrier Code:', this.selectedOffer.carrierCode);
            console.log('Flight Number:', this.selectedOffer.flightNumber);
            console.log('Departure:', this.selectedOffer.departureTime);
            console.log('Arrival:', this.selectedOffer.arrivalTime);
            console.log('Seat Class:', this.selectedOffer.seatClass);
            console.log('Segments:', this.selectedOffer.segments);

            if (this.selectedOffer.segments &&
                this.selectedOffer.segments.length > 0) {

                console.log('First Segment');
                console.log(JSON.stringify(this.selectedOffer.segments[0], null, 2));
            }
            else {

                console.error('Segments list is EMPTY');

            }

        }
        else {

            console.error('Selected Offer is NULL');

        }

        console.log('Passengers');
        console.log(JSON.stringify(this.passengers, null, 2));

        console.log('===================================');
        // -----------------------------

        if (!this.acceptedTerms) {

            this.dispatchEvent(
                new ShowToastEvent({

                    title: 'Terms Required',

                    message: 'Please accept Terms & Conditions.',

                    variant: 'warning'

                })
            );

            return;

        }

        this.loading = true;

        try {

            const passenger = this.passengers[0];
            console.log('Contact Id = ', this.contactId);
            console.log('First Name = ', passenger.firstName);
            console.log('Last Name = ', passenger.lastName);


            const result = await createBooking({

                contactId: this.contactId,

                flightId: this.flightId,

                firstName: passenger.firstName,

                lastName: passenger.lastName,
                email: passenger.email,

                origin: this.selectedOffer.origin,

                destination: this.selectedOffer.destination,

                carrierCode: this.selectedOffer.carrierCode,

                flightNumber: this.selectedOffer.flightNumber,

                departureTime: this.selectedOffer.departureTime,

                arrivalTime: this.selectedOffer.arrivalTime,

                airlineName: this.selectedOffer.airlineName,

                totalAmount: this.selectedOffer.totalAmount,

                currencyCode: this.selectedOffer.currencyCode,

                seats: this.passengers.length,

                seatClass: this.selectedOffer.seatClass,

                dateOfBirth: passenger.dateOfBirth,

                passengerType: passenger.passengerType,

                passportNumber: passenger.passportNumber,

                mealPreference:
                    passenger.mealPreference
                        ? passenger.mealPreference.join(';')
                        : '',

                returnOrigin:
                    this.hasReturnOffer ? this.selectedReturnOffer.origin : null,

                returnDestination:
                    this.hasReturnOffer ? this.selectedReturnOffer.destination : null,

                returnCarrierCode:
                    this.hasReturnOffer ? this.selectedReturnOffer.carrierCode : null,

                returnFlightNumber:
                    this.hasReturnOffer ? this.selectedReturnOffer.flightNumber : null,

                returnDepartureTime:
                    this.hasReturnOffer ? this.selectedReturnOffer.departureTime : null,

                returnArrivalTime:
                    this.hasReturnOffer ? this.selectedReturnOffer.arrivalTime : null,

                returnAirlineName:
                    this.hasReturnOffer ? this.selectedReturnOffer.airlineName : null,

                returnTotalAmount:
                    this.hasReturnOffer ? this.selectedReturnOffer.totalAmount : null

            });
            this.dispatchEvent(

                new ShowToastEvent({

                    title: 'Success',

                    message: 'Booking Created Successfully',

                    variant: 'success'

                })

            );

            publish(
                this.messageContext,
                BOOKING_UPDATE_EVENT,
                {
                    bookingId: result.bookingId
                }
            );

            this.dispatchEvent(

                new CustomEvent(

                    'bookingcreated',

                    {
                        detail: {

                            bookingId: result.bookingId,

                            bookingName: result.bookingName,

                            selectedOffer: this.selectedOffer,

                            selectedReturnOffer: this.selectedReturnOffer,

                            passengers: this.passengers

                        }

                    }

                )

            );

        }
        catch (error) {

            console.error('Booking Error');

            console.error(error);

            this.dispatchEvent(

                new ShowToastEvent({

                    title: 'Booking Failed',

                    message:
                        error.body
                            ? error.body.message
                            : error.message,

                    variant: 'error'

                })

            );

        }
        finally {

            this.loading = false;

        }

    }

}