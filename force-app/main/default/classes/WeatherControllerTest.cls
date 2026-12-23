@IsTest
private class WeatherControllerTest {

    private class MockSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody(
                '{"geometry":{"coordinates":[[[-80.87,39.78],[-80.86,39.76]]]},' +
                '"properties":{"periods":[' +
                    '{"temperature":65,"temperatureUnit":"F","probabilityOfPrecipitation":{"value":10}},' +
                    '{"temperature":72,"temperatureUnit":"F","probabilityOfPrecipitation":{"value":40}},' +
                    '{"temperature":58,"temperatureUnit":"F","probabilityOfPrecipitation":{"value":20}}' +
                ']}}'
            );
            return res;
        }
    }

    private class MockError implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Service Unavailable');
            return res;
        }
    }

    private class MockEmptyPeriods implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"properties":{"periods":[]}}');
            return res;
        }
    }

    @IsTest
    static void testGetLocationsWeatherSuccess() {
        Test.setMock(HttpCalloutMock.class, new MockSuccess());

        Test.startTest();
        List<WeatherController.LocationWeather> results = WeatherController.getLocationsWeather();
        Test.stopTest();

        System.assert(!results.isEmpty(), 'Список результатов не должен быть пустым');

        WeatherController.LocationWeather first = results[0];
        System.assertEquals('72/58 °F', first.temperatureDisplay);
        System.assertEquals('40%', first.precipitationDisplay);
        System.assertEquals(-80.87, first.longitude);
        System.assertEquals(39.78, first.latitude);
    }

    @IsTest
    static void testGetLocationsWeatherApiError() {
        Test.setMock(HttpCalloutMock.class, new MockError());

        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            WeatherController.getLocationsWeather();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Должно быть выброшено AuraHandledException, если все API вернули ошибку');
    }

    @IsTest
    static void testGetLocationsWeatherEmptyPeriods() {
        Test.setMock(HttpCalloutMock.class, new MockEmptyPeriods());

        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            WeatherController.getLocationsWeather();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Должно быть выброшено AuraHandledException, если periods пустой');
    }
}