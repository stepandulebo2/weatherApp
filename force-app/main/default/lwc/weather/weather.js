import { LightningElement, wire } from 'lwc';
import getLocationsWeather from '@salesforce/apex/WeatherController.getLocationsWeather';

export default class Weather extends LightningElement {
    locationsData;
    hasError = false;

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

    get isLoading() {
        return !this.locationsData && !this.hasError;
    }
}