public class LedgerReportService {
    
    /**
     * Fetches grouped Ledger Entry data by Calendar Year and Month.
     * @return List of AggregateResult containing CALENDAR_YEAR and CALENDAR_MONTH.
     */
    public static void getLedgerEntriesByYearMonth() {
        Http http = new Http();
        
        HTTPRequest httpReq = new HTTPRequest();
        
        String orgDomain = 'https://generateconnect.my.salesforce.com';
        
        String query = 'SELECT  aed0n7__Layers__c Layer, aed0n7__Nominal_Code_Lookup__c NominalCode ';
        query += ' FROM aed0n7__Ledger_Entry__c ';
        query += ' WHERE  aed0n7__Layers__c = \'Actual\' AND aed0n7__Date__c <= today AND ';
        query += ' aed0n7__Nominal_Code_Lookup__r.aed0n7__Type__c=\'Balance Sheet\' AND ';
        query += ' aed0n7__Nominal_Code_Lookup__r.aed0n7__Nominal_Account_UID__c != \'RE950\' ';
        query += ' AND CALENDAR_YEAR(aed0n7__Date__c) = 2024  ';
        query += ' GROUP BY aed0n7__Layers__c, aed0n7__Nominal_Code_Lookup__c LIMIT 2000';
        
        
        String endpoint = orgDomain + '/services/data/v62.0/query?q=' +  EncodingUtil.urlEncode(query, 'UTF-8');
        
        httpReq.setEndpoint( endpoint );
        
        httpReq.setMethod( 'GET' );
        
        httpReq.setHeader( 'Content-Type', 'application/json; charset=UTF-8' );
        
        httpReq.setHeader( 'Accept', 'application/json' );
        
        String sessionId = 'Bearer 00D3z000002uV3a!AQEAQNpEYq1b6E_dZKy7zugFy0IiE.rYaavlpRcQvuvzXyA0h2f_Dfb2EWmZLzRo4wj4aXeof8_Jh_fiLWsjK__nTXDYWb2H' ;
        
        httpReq.setHeader( 'Authorization', sessionId );
        
        HTTPResponse httpRes = http.send( httpReq );
        
        system.debug('@@'+httpRes.getBody());
    }
        
}