import { LightningElement, wire } from 'lwc';
import { publish, MessageContext } from 'lightning/messageService';
import LOCATION_CHANNEL from '@salesforce/messageChannel/LocationSelected__c';
import getLocationsWeather from '@salesforce/apex/WeatherController.getLocationsWeather';

export default class Weather extends LightningElement {
    locationsData;
    hasError = false;

    @wire(MessageContext)
    messageContext;

    @wire(getLocationsWeather)
    wiredWeather({ error, data }) {
        if (data) {
            this.locationsData = data;
            this.hasError = false;
        } else if (error) {
            this.locationsData = undefined;
            this.hasError = true;
            console.error('Weather API error:', error);
        }
    }

    handleSelectLocation(event) {
        const lat = parseFloat(event.currentTarget.dataset.lat);
        const lng = parseFloat(event.currentTarget.dataset.lng);
        const title = event.currentTarget.dataset.title;

        const payload = {
            latitude: lat,
            longitude: lng,
            title: title
        };

        publish(this.messageContext, LOCATION_CHANNEL, payload);
    }

    get isLoading() {
        return !this.locationsData && !this.hasError;
    }
}