import { createElement } from '@lwc/engine-dom';
import BookingSuccess from 'c/bookingSuccess';

describe('c-booking-success', () => {

    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
    });

    it('renders successfully', () => {

        const element = createElement('c-booking-success', {
            is: BookingSuccess
        });

        element.selectedOffer = {
            airlineName: 'Air India',
            flightNumber: 'AI101',
            origin: 'HYD',
            destination: 'DEL',
            departureTime: '2026-07-12T10:00:00',
            arrivalTime: '2026-07-12T12:00:00',
            totalAmount: '5500',
            currencyCode: 'USD',
            seatClass: 'Economy'
        };

        element.passengers = [
            {
                id: 1,
                firstName: 'John',
                lastName: 'Doe',
                passengerType: 'Adult'
            }
        ];

        document.body.appendChild(element);

        expect(element).not.toBeNull();

    });

});