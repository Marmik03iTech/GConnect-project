public class CSVDownloadController {
    public String getCsvData() {
        return AccountApplicationComparer.compareRecordsAndGenerateCSV();
    }
}