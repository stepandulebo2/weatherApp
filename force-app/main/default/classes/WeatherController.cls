public with sharing class WeatherController {
  

    private static final String WEATHER_ENDPOINT = 'https://api.weather.gov/gridpoints/LWX/97,71/forecast/hourly';

   
    public class TemperatureSummary {
        @AuraEnabled public Integer minTemp;
        @AuraEnabled public Integer maxTemp;
        @AuraEnabled public String unit;
    }

    private class WeatherApiResponse {
        public Properties properties;
    }

    private class Properties {
        public List<Period> periods;
    }

    private class Period {
        public Integer temperature;
        public String temperatureUnit;
    }


@AuraEnabled(cacheable=true)
    public static TemperatureSummary getWeatherSummary() {
    
        HttpRequest req = new HttpRequest();
        req.setEndpoint(WEATHER_ENDPOINT);
        req.setMethod('GET');
        req.setHeader('User-Agent', '(MySalesforceWeatherApp, contact@example.com)');
        req.setHeader('Accept', 'application/geo+json');

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() != 200) {
            throw new AuraHandledException('Ошибка при получении погоды. Код ответа: ' + res.getStatusCode());
        }

        WeatherApiResponse parsedResponse = (WeatherApiResponse) JSON.deserialize(
            res.getBody(), 
            WeatherApiResponse.class
        );

        List<Period> periods = parsedResponse?.properties?.periods;

        if (periods == null || periods.isEmpty()) {
            throw new AuraHandledException('Нет данных о прогнозе погоды для этой точки.');
        }

        Integer minTemp = periods[0].temperature;
        Integer maxTemp = periods[0].temperature;
        String unit = periods[0].temperatureUnit;

        for (Period p : periods) {
            if (p.temperature != null) {
                if (p.temperature < minTemp) {
                    minTemp = p.temperature;
                }
                if (p.temperature > maxTemp) {
                    maxTemp = p.temperature;
                }
            }
        }

        TemperatureSummary result = new TemperatureSummary();
        result.minTemp = minTemp;
        result.maxTemp = maxTemp;
        result.unit = unit;

        return result;

    }

}