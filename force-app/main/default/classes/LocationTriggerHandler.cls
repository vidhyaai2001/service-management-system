public class LocationTriggerHandler {
    
    @future(callout=true)
    public static void verifyAddress(String recordId)
    {
        Location__c loc = [Select Id,Name,Verified__c,Street__c,City__c,Postal_Code__c,State__c
                           From Location__c Where Id =: recordId];
        //curl -v "https://us-street.api.smarty.com/street-address?key=21102174564513388&street=16701%20SW%2072nd%20Ave&street2=&city=Palmetto%20Bay&state=FL&zipcode=33157&candidates=10&match=enhanced&license=us-rooftop-geocoding-cloud"
        //https://us-street.api.smarty.com/street-address?auth-id=YOUR_AUTH_ID&auth-token=YOUR_AUTH_TOKEN&street=1600+amphitheatre+pkwy&city=mountain+view&state=CA
        
        String baseURL = 'https://international-street.api.smarty.com/verify?auth-id=0f773122-cc55-bafc-cb64-4c0cc9d217c2&auth-token=bLb90Z7Tzm6Jkg8TFeh9';	
       	//baseURL += '&street='+loc.Street__c+'&city='+loc.City__c+'&state='+loc.State__c+'&zipcod='+loc.Postal_Code__c+'&match=invalid';
        
        
        baseURL += '&address1=' + EncodingUtil.urlEncode(loc.Street__c, 'UTF-8')
                + '&locality=' + EncodingUtil.urlEncode(loc.City__c, 'UTF-8')
                + '&administrative_area=' + EncodingUtil.urlEncode(loc.State__c, 'UTF-8')
                + '&postal_code=' + EncodingUtil.urlEncode(loc.Postal_Code__c, 'UTF-8')
                + '&country=India';
        
               /* baseURL+= '&street='+EncodingUtil.urlEncode(loc.Street__c,'UTF-8')
            		+'&city='+EncodingUtil.urlEncode(loc.City__c,'UTF-8')
            		+'&state='+EncodingUtil.urlEncode(loc.State__c,'UTF-8')
            		+'&zipcode='+EncodingUtil.urlEncode(loc.Postal_Code__c,'UTF-8')
            		+ '&candidates=10'
        			+ '&match=enhanced';*/
            		//+'&candidates=10&match=enhanced&license=us-rooftop-geocoding-cloud';
        
        System.debug('baseURL '+baseURL);
        HttpRequest httpReq = new HttpRequest();
        httpReq.setMethod('GET');
        httpReq.setEndPoint(baseURL);
        //httpReq.setHeader('Content-Type','application/json');
        
        Http http = new Http();
        
        HttpResponse httpRes =new  HttpResponse();
        
        try{
            httpRes = http.send(httpReq);
            System.debug('ResponseBody '+httpRes.getBody());
            if(httpRes.getStatusCode() == 200 && httpRes.getStatus() == 'OK')
            {
                String responseBody  = httpRes.getBody();
                if(!String.isBlank(responseBody) && responseBody.length() > 2 )
                { 
                    loc.Verified__c = true;
                }else
                    {
                        loc.Verified__c = false;
}	
                update loc;
            }else
                {
                    TrasactionLoghandler.doHandleExceptionWithError(httpRes.getBody(),'LocationTriggerHandler');
                }
            
            }catch(System.CalloutException ex){
                System.debug('Exception Executed  '+ex.getStackTraceString());
                TrasactionLoghandler.doHandleException(ex,'LocationTriggerHandler');
                }
        
        
     }

}