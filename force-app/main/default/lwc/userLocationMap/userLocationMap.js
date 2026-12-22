import { LightningElement } from 'lwc';

export default class UserLocationMap extends LightningElement {
    mapMarkers = [];
    zoomLevel = 10;
    isLoading = true;
    errorMessage = '';

    connectedCallback() {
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

    get hasMarkers() {
        return this.mapMarkers.length > 0;
    }
}