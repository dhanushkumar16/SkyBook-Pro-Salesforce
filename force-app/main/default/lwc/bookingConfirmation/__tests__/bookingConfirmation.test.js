import { createElement } from '@lwc/engine-dom';
import BookingConfirmation from 'c/bookingConfirmation';

describe('c-booking-confirmation', () => {

    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
    });

    it('renders successfully', () => {

        const element = createElement('c-booking-confirmation', {
            is: BookingConfirmation
        });

        // Mock flight offer
        element.selectedOffer = {
            airlineName: 'Air India',
            flightNumber: 'AI101',
            origin: 'HYD',
            destination: 'DEL',
            seatClass: 'Economy',
            departureTime: '2026-07-12 10:00',
            arrivalTime: '2026-07-12 12:00',
            totalAmount: '5000',
            currencyCode: 'USD'
        };

        // Mock passengers
        element.passengers = [
            {
                id: 1,
                firstName: 'John',
                lastName: 'Doe',
                passengerType: 'Adult',
                passportNumber: 'A1234567',
                mealPreference: 'Veg'
            }
        ];

        document.body.appendChild(element);

        expect(element).not.toBeNull();

    });

});