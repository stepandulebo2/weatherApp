import { LightningElement, wire } from 'lwc';

import getDailyWeather from '@salesforce/apex/OpenMeteoService.getDailyWeather';

export default class WeatherViewer extends LightningElement {
    latitude = 52.52;
    longitude = 13.405;

    weather;
    errorMessage;
    isLoading = true;

    @wire(getDailyWeather, { latitude: '$latitude', longitude: '$longitude' })
    wiredWeather({ error, data }) {
        this.isLoading = false;
        if (data) {
            this.weather = data;
            this.errorMessage = undefined;
        } else if (error) {
            this.errorMessage = error.body ? error.body.message : error.message;
            this.weather = undefined;
        }
    }
}