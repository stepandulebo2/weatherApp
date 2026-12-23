public with sharing class OpenMeteoService {

    private static final String BASE_URL = 'callout:Open_Meteo_API/v1/forecast';

    private static final Map<Integer, String> WEATHER_CODES = new Map<Integer, String>{
        0 => 'Clear sky',
        1 => 'Mainly clear',
        2 => 'Partly cloudy',
        3 => 'Overcast',
        45 => 'Fog',
        48 => 'Depositing rime fog',
        51 => 'Light drizzle',
        53 => 'Moderate drizzle',
        55 => 'Dense drizzle',
        56 => 'Light freezing drizzle',
        57 => 'Dense freezing drizzle',
        61 => 'Slight rain',
        63 => 'Moderate rain',
        65 => 'Heavy rain',
        66 => 'Light freezing rain',
        67 => 'Heavy freezing rain',
        71 => 'Slight snowfall',
        73 => 'Moderate snowfall',
        75 => 'Heavy snowfall',
        77 => 'Snow grains',
        80 => 'Slight rain showers',
        81 => 'Moderate rain showers',
        82 => 'Violent rain showers',
        85 => 'Slight snow showers',
        86 => 'Heavy snow showers',
        95 => 'Thunderstorm',
        96 => 'Thunderstorm with slight hail',
        97 => 'Heavy thunderstorm',
        99 => 'Thunderstorm with heavy hail'
    };

    public class WeatherResult {
        @AuraEnabled public Decimal temperatureCelsius;
        @AuraEnabled public Integer weatherCode;
        @AuraEnabled public String weatherDescription;
        @AuraEnabled public String timezone;

        public override String toString() {
            return 'WeatherResult {' +
                'temp=' + temperatureCelsius + ' °C, ' +
                'code=' + weatherCode + ', ' +
                'description="' + weatherDescription + '", ' +
                'timezone="' + timezone + '"' +
                '}';
        }
    }

    private class OpenMeteoResponse {
        public String timezone;
        public DailyData daily;
    }

    private class DailyData {
        public List<Decimal> temperature_2m_mean;
        public List<Integer> weather_code;
    }

    @AuraEnabled(cacheable=true)
    public static WeatherResult getDailyWeather(Decimal latitude, Decimal longitude) {
        try {
           if (latitude == null || longitude == null) {
           throw new IllegalArgumentException('Latitude and longitude cannot be null.');
        }

        String endpoint = BASE_URL
            + '?latitude=' + String.valueOf(latitude)
            + '&longitude=' + String.valueOf(longitude)
            + '&daily=temperature_2m_mean,weather_code'
            + '&timezone=auto'
            + '&forecast_days=1';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('GET');
        req.setTimeout(10000);

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() != 200) {
            throw new CalloutException('Open-Meteo API error: HTTP ' + res.getStatusCode() + ' - ' + res.getBody());
        }

        OpenMeteoResponse parsed = (OpenMeteoResponse) JSON.deserialize(
            res.getBody(),
            OpenMeteoResponse.class
        );

        if (parsed == null || parsed.daily == null
            || parsed.daily.temperature_2m_mean == null || parsed.daily.temperature_2m_mean.isEmpty()
            || parsed.daily.weather_code == null || parsed.daily.weather_code.isEmpty()) {
            throw new CalloutException('Empty or invalid forecast data received from Open-Meteo.');
        }

        WeatherResult result = new WeatherResult();
        result.temperatureCelsius = parsed.daily.temperature_2m_mean[0];
        result.weatherCode = parsed.daily.weather_code[0];
        result.weatherDescription = getWeatherDescription(result.weatherCode);
        result.timezone = parsed.timezone;

        return result;

            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public static String getWeatherDescription(Integer code) {
        if (code == null || !WEATHER_CODES.containsKey(code)) {
            return 'Unknown';
        }
        return WEATHER_CODES.get(code);
    }
}