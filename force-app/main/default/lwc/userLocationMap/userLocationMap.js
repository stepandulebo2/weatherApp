
import { LightningElement } from 'lwc';

export default class UserLocationMap extends LightningElement {
    mapMarkers = [];
    zoomLevel = 10;
    isLoading = false;
    errorMessage = '';
    hasUserResponded = false;

    handleAllow() {
        this.hasUserResponded = true;
        this.detectLocation();
    }

    handleDecline() {
        this.hasUserResponded = true;
        this.errorMessage = 'Location access was declined.';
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
