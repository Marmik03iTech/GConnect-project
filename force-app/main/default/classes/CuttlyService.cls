public class CuttlyService {
    private static string call(string param)
    {
        CuttlyURLShortnerConfig__mdt objURLShortner = CuttlyURLShortnerConfig__mdt.getInstance('Cuttly');
        string url='callout:CuttlyURLShortner?key='+objURLShortner.Access_Key__c+'&userDomain=1&'+param;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        
        Http http = new Http();
        HTTPResponse res = http.send(req);
        return res.getBody();
    }
    public static string shortUrl(string longUrl)
    {  
        return shortUrl(longUrl,'');
    }
    public static string shortUrl(string longUrl,string customUrl)
    {
       try{
            string url='short='+longUrl+'';
            if(string.isNotBlank(customUrl))
            {
                url=url+'&name='+customUrl+'';
            }
            string responseBody=call(url);
            system.debug('responseBody:'+responseBody);
            if(string.isNotBlank(responseBody))
            {
                //Deserialize string to class
                CuttlyResponseWrapper urlRespnse=CuttlyResponseWrapper.parse(responseBody);
                if(urlRespnse!=null)
                {
                    return urlRespnse.url.shortLink;
                }
            }
        }catch(Exception e){
            System.debug('Cuttly Callout Exception'+e);
        }
        
        return '';
    }
    
    
}