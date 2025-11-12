public class LedgerReportService {
    
    /**
     * Fetches grouped Ledger Entry data by Calendar Year and Month.
     * @return List of AggregateResult containing CALENDAR_YEAR and CALENDAR_MONTH.
     */
    public static List<AggregateResult> getLedgerEntriesByYearMonth() {
        List<AggregateResult> results = [
            SELECT  aed0n7__Nominal_Code_Lookup__c NominalCode
                                                     FROM aed0n7__Ledger_Entry__c
                                                     WHERE  aed0n7__Layers__c = 'Actual' AND aed0n7__Date__c <= today AND
                                                     aed0n7__Nominal_Code_Lookup__r.aed0n7__Type__c='Balance Sheet' AND
                                                     aed0n7__Nominal_Code_Lookup__r.aed0n7__Nominal_Account_UID__c != 'RE950'
                                                     AND  aed0n7__Nominal_Code_Lookup__c = 'a0sJ50000008P6VIAU'
                                                     GROUP BY aed0n7__Nominal_Code_Lookup__c LIMIT 2000
        ];
        return results;
    }
}