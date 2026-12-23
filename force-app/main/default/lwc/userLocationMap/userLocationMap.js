import { LightningElement, wire } from 'lwc';
import { subscribe, unsubscribe, MessageContext } from 'lightning/messageService';
import LOCATION_CHANNEL from '@salesforce/messageChannel/LocationSelected__c';
import getDailyWeather from '@salesforce/apex/OpenMeteoService.getDailyWeather';

export default class UserLocationMap extends LightningElement {
    mapMarkers = [];
    zoomLevel = 10;
    isLoading = false;
    errorMessage = '';
    hasUserResponded = false;

    latitudeTablo;
    longitudeTablo;

    weather;
    errorMessageTablo;
    isLoadingTablo = true;

    subscription = null;

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        this.subscribeToLocationChannel();
    }

    disconnectedCallback() {
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
    }

    subscribeToLocationChannel() {
        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                LOCATION_CHANNEL,
                (message) => this.handleLocationMessage(message)
            );
        }
    }


    handleLocationMessage(message) {
        this.hasUserResponded = true; 
        this.errorMessage = '';

       
        this.latitudeTablo = message.latitude;
        this.longitudeTablo = message.longitude;
        this.isLoadingTablo = true;

      
        this.mapMarkers = [
            {
                location: {
                    Latitude: message.latitude,
                    Longitude: message.longitude
                },
                title: message.title,
                description: `Coordinates: ${message.latitude}, ${message.longitude}`
            }
        ];
    }



    @wire(getDailyWeather, { latitude: '$latitudeTablo', longitude: '$longitudeTablo' })
        wiredWeather({ error, data }) {
            this.isLoadingTablo = false;
            if (data) {
                this.weather = data;
                this.errorMessageTablo = undefined;
            } else if (error) {
                this.errorMessageTablo = error.body ? error.body.message : error.message;
                this.weather = undefined;
            }
        }

    handleAllow() {
        this.hasUserResponded = true;
        this.detectLocation();
    }

    handleDecline() {
        this.hasUserResponded = true;
        this.errorMessage = 'Location access was declined.';
    }

    handleRefreshLocation() {
        this.hasUserResponded = true;
        this.detectLocation();
    }
   

    async detectLocation() {
        this.isLoading = true;
        this.errorMessage = '';

        try {
            const response = await fetch('https://ipwho.is/');
            if (!response.ok) {
                throw new Error(`HTTP error: ${response.status}`);
            }

            const data = await response.json();

            if (!data.success) {
                throw new Error(data.message || 'Could not detect location');
            }

            this.latitudeTablo = data.latitude;
            this.longitudeTablo = data.longitude;
            this.isLoadingTablo = true;

            this.mapMarkers = [
                {
                    location: {
                        Latitude: data.latitude,
                        Longitude: data.longitude
                    },
                    title: `${data.city}, ${data.country}`,
                    description: `IP: ${data.ip}`
                }
            ];
        } catch (error) {
            this.errorMessage = `Location error: ${error.message}`;
        } finally {
            this.isLoading = false;
        }
    }

    get showPermissionPrompt() {
        return !this.hasUserResponded && !this.isLoading;
    }

    get hasMarkers() {
        return this.mapMarkers.length > 0;
    }

     get markerTitle(){
        return this.mapMarkers[0]? this.mapMarkers[0].title : '';
    }

    get markerDescription(){
        return this.mapMarkers[0]? this.mapMarkers[0].description : '';
    }

}
