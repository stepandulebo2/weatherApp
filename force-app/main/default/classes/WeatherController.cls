public with sharing class WeatherController {

    private static final String BASE_URL = 'https://api.weather.gov/gridpoints/';

    public class LocationWeather {
        @AuraEnabled public String id;
        @AuraEnabled public String location;
        @AuraEnabled public String temperatureDisplay;
        @AuraEnabled public String precipitationDisplay;
        @AuraEnabled public Decimal latitude;
        @AuraEnabled public Decimal longitude;
    }

    private class WeatherApiResponse {
        public Geometry geometry;
        public Properties properties;
    }
    
    private class Geometry {
        public List<List<List<Decimal>>> coordinates;
    }

    private class Properties {
        public List<Period> periods;
    }

    private class Period {
        public Integer temperature;
        public String temperatureUnit;
        public ProbabilityOfPrecipitation probabilityOfPrecipitation;
    }

    private class ProbabilityOfPrecipitation {
        public Integer value;
    }

    @AuraEnabled(cacheable=true)
    public static List<LocationWeather> getLocationsWeather() {
        List<LocationWeather> results = new List<LocationWeather>();

        List<IPWS_Weather_Location__mdt> locations = [
            SELECT Id, Label, NWS_Office__c, NWS_Coordinates__c
            FROM IPWS_Weather_Location__mdt
            ORDER BY Label ASC
        ];

        if (locations.isEmpty()) {
            throw new AuraHandledException('No weather locations configured.');
        }

        Http http = new Http();

        for (IPWS_Weather_Location__mdt loc : locations) {
            try {
                
                if (String.isBlank(loc.NWS_Office__c) || String.isBlank(loc.NWS_Coordinates__c)) {
                    System.debug('Skipping ' + loc.Label + ': missing NWS office or coordinates.');
                    continue;
                }

                String endpoint = BASE_URL + loc.NWS_Office__c + '/' + loc.NWS_Coordinates__c + '/forecast/hourly';

                HttpRequest req = new HttpRequest();
                req.setEndpoint(endpoint);
                req.setMethod('GET');
                req.setHeader('User-Agent', '(MySalesforceWeatherApp, contact@example.com)');
                req.setHeader('Accept', 'application/geo+json');

                HttpResponse res = http.send(req);

                if (res.getStatusCode() != 200) {
                    System.debug('Skipping ' + loc.Label + ': API returned HTTP ' + res.getStatusCode());
                    continue;
                }

                WeatherApiResponse parsed = (WeatherApiResponse) JSON.deserialize(
                    res.getBody(),
                    WeatherApiResponse.class
                );

                List<Period> periods = parsed?.properties?.periods;
                if (periods == null || periods.isEmpty()) {
                    System.debug('Skipping ' + loc.Label + ': empty forecast periods.');
                    continue;
                }

                Integer minTemp = periods[0].temperature;
                Integer maxTemp = periods[0].temperature;
                String unit = periods[0].temperatureUnit;
                Integer maxPrecip = 0;

                for (Period p : periods) {
                    if (p.temperature != null) {
                        if (p.temperature < minTemp) minTemp = p.temperature;
                        if (p.temperature > maxTemp) maxTemp = p.temperature;
                    }
                    if (p.probabilityOfPrecipitation != null && p.probabilityOfPrecipitation.value != null) {
                        if (p.probabilityOfPrecipitation.value > maxPrecip) {
                            maxPrecip = p.probabilityOfPrecipitation.value;
                        }
                    }
                }

                LocationWeather row = new LocationWeather();
                row.id = loc.Id;
                row.location = loc.Label;
                row.temperatureDisplay = maxTemp + '/' + minTemp + ' °' + unit;
                row.precipitationDisplay = maxPrecip + '%';

                if (parsed.geometry != null
                    && parsed.geometry.coordinates != null
                    && !parsed.geometry.coordinates.isEmpty()
                    && !parsed.geometry.coordinates[0].isEmpty()) {

                    List<Decimal> firstPoint = parsed.geometry.coordinates[0][0];
                    if (firstPoint.size() >= 2) {
                        row.longitude = firstPoint[0];
                        row.latitude = firstPoint[1];
                    }
                }

                results.add(row);

            } catch (Exception e) {
                System.debug('Error processing location ' + loc.Label + ': ' + e.getMessage());
            }
        }

        if (results.isEmpty()) {
            throw new AuraHandledException('Service currently unavailable.');
        }

        return results;
    }
}