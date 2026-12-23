@IsTest
private class OpenMeteoServiceTest {

    private class MockSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"timezone":"Europe/Berlin","daily":{"temperature_2m_mean":[12.5],"weather_code":[61]}}');
            return res;
        }
    }

    private class MockHttpError implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Internal Server Error');
            return res;
        }
    }

   
    private class MockEmptyData implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"timezone":"Europe/Berlin","daily":{"temperature_2m_mean":[],"weather_code":[]}}');
            return res;
        }
    }

    @IsTest
    static void testGetDailyWeatherSuccess() {
        Test.setMock(HttpCalloutMock.class, new MockSuccess());

        Test.startTest();
        OpenMeteoService.WeatherResult result = OpenMeteoService.getDailyWeather(52.52, 13.405);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Результат не должен быть null');
        System.assertEquals(12.5, result.temperatureCelsius);
        System.assertEquals(61, result.weatherCode);
        System.assertEquals('Slight rain', result.weatherDescription);
        System.assertEquals('Europe/Berlin', result.timezone);
        System.assert(result.toString().contains('12.5'), 'toString() должен содержать температуру');
    }

    @IsTest
    static void testGetDailyWeatherNullParams() {
        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            OpenMeteoService.getDailyWeather(null, 13.405);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Должно быть выброшено AuraHandledException при null координатах');
    }

    @IsTest
    static void testGetDailyWeatherHttpError() {
        Test.setMock(HttpCalloutMock.class, new MockHttpError());

        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            OpenMeteoService.getDailyWeather(52.52, 13.405);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Должно быть выброшено AuraHandledException при HTTP 500');
    }

    @IsTest
    static void testGetDailyWeatherEmptyData() {
        Test.setMock(HttpCalloutMock.class, new MockEmptyData());

        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            OpenMeteoService.getDailyWeather(52.52, 13.405);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Должно быть выброшено AuraHandledException при пустом прогнозе');
    }

    @IsTest
    static void testGetWeatherDescription() {
        System.assertEquals('Clear sky', OpenMeteoService.getWeatherDescription(0));
        System.assertEquals('Unknown', OpenMeteoService.getWeatherDescription(999));
        System.assertEquals('Unknown', OpenMeteoService.getWeatherDescription(null));
    }
}