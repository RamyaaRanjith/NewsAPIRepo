public with sharing class newsAPIController {
    
    private static final String NAMED_CREDENTIAL = 'callout:NewsAPI';
    
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> retriveNewsByKeyword(String keyword){
        Map<String, Object> newsJsonData = new Map<String, Object>();
        String response = null;
        
        Date today = Date.today();
        Date firstDayOfCurrentMonth = Date.newInstance(today.year(), today.month(), 1);
        Date lastDayPrevMonth = firstDayOfCurrentMonth.addDays(-1);
        Date firstDayPrevMonth = Date.newInstance(lastDayPrevMonth.year(), lastDayPrevMonth.month(), 1);
        
        try{
            if (String.isBlank(keyword)) {
                keyword = 'now';
            }
            String endpoint = NAMED_CREDENTIAL +
                '/v2/everything' +
                '?q=' + EncodingUtil.urlEncode(keyword, 'UTF-8') +
                '&from=' + firstDayPrevMonth +
                '&to=' + lastDayPrevMonth +
                '&sortBy=popularity&language=en';
            
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            req.setTimeout(20000);
            
            Http http = new Http();
            HttpResponse httpResponse = http.send(req);
            if(httpResponse.getStatusCode() == 200){
                response = httpResponse.getBody();
            }else {
                throw new CalloutException(httpResponse.getBody());
            }
            
            if(String.isNotBlank(response)){
                newsJsonData = (Map<String, Object>)JSON.deserializeUntyped(response);
            }
            if(!newsJsonData.isEmpty()){
                return newsJsonData;
            } else {
                return null;
            }
        }catch(Exception ex){
            throw new AuraHandledException(ex.getMessage());
        }       
    }
}
