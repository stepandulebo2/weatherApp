import { LightningElement, wire } from 'lwc';
import { publish, MessageContext } from 'lightning/messageService';
import LOCATION_CHANNEL from '@salesforce/messageChannel/LocationSelected__c';
import getLocationsWeather from '@salesforce/apex/WeatherController.getLocationsWeather';

const COLUMNS = [
    {
        type: 'button-icon',
        fixedWidth: 50,
        typeAttributes: {
            iconName: 'utility:checkin',
            name: 'show_on_map',
            title: 'Show on map',
            alternativeText: 'Show on map',
            variant: 'border-filled'
        }
    },
    { label: 'LOCATION', fieldName: 'location', type: 'text' },
    { label: 'TEMPERATURE', fieldName: 'temperatureDisplay', type: 'text' },
    { label: 'PRECIPITATION', fieldName: 'precipitationDisplay', type: 'text' }
];

export default class Weather extends LightningElement {
    columns = COLUMNS;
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

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'show_on_map') {
            const payload = {
                latitude: parseFloat(row.latitude),
                longitude: parseFloat(row.longitude),
                title: row.location
            };

            publish(this.messageContext, LOCATION_CHANNEL, payload);
        }
    }

    get isLoading() {
        return !this.locationsData && !this.hasError;
    }
}