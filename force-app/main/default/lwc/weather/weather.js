import { LightningElement, wire } from 'lwc';
import getWeatherSummary from '@salesforce/apex/WeatherController.getWeatherSummary';

export default class Weather extends LightningElement {
    weatherData;
    errorMessage;

    @wire(getWeatherSummary)
    wiredWeather({ error, data }) {
        if (data) {
            this.weatherData = data;
            this.errorMessage = undefined;
        } else if (error) {
            this.weatherData = undefined;
            this.errorMessage = error.body ? error.body.message : 'Неизвестная ошибка при загрузке погоды';
        }
    }

    get isLoading() {
        return !this.weatherData && !this.errorMessage;
    }
}