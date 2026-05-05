@isTest
private class newsAPIControllerTest {

    private class MockHttpSuccess implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"status":"ok","totalResults":1,"articles":[{"source":{"id":null,"name":"Test Source"},"author":"Test Author","title":"Test Title","description":"Test Description","url":"https://test.com","urlToImage":"https://test.com/image.jpg","publishedAt":"2024-01-15T10:00:00Z","content":"Test content"}]}');
            return res;
        }
    }

    private class MockHttpError implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(401);
            res.setBody('{"status":"error","code":"apiKeyInvalid","message":"Your API key is invalid."}');
            return res;
        }
    }

    @isTest
    static void testRetriveNewsSuccess() {
        Test.setMock(HttpCalloutMock.class, new MockHttpSuccess());
        Test.startTest();
        Map<String, Object> result = newsAPIController.retriveNewsByKeyword('technology');
        Test.stopTest();
        System.assertNotEquals(null, result);
        System.assertEquals('ok', (String)result.get('status'));
        List<Object> articles = (List<Object>)result.get('articles');
        System.assertEquals(1, articles.size());
    }

    @isTest
    static void testRetriveNewsBlankKeyword() {
        Test.setMock(HttpCalloutMock.class, new MockHttpSuccess());
        Test.startTest();
        Map<String, Object> result = newsAPIController.retriveNewsByKeyword('');
        Test.stopTest();
        System.assertNotEquals(null, result);
    }

    @isTest
    static void testRetriveNewsError() {
        Test.setMock(HttpCalloutMock.class, new MockHttpError());
        Test.startTest();
        try {
            newsAPIController.retriveNewsByKeyword('technology');
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e.getMessage());
        }
        Test.stopTest();
    }
}
