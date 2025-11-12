@IsTest
private class LedgerReportServiceTest {

    @IsTest
    static void shouldReturnLedgerEntriesByYearMonth() {
        Test.startTest();
        LedgerReportService.getLedgerEntriesByYearMonth();
        Test.stopTest();
    }
}