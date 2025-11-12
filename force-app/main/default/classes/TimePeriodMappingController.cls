public class TimePeriodMappingController {

    public ApexPages.StandardSetController stdCtrl { get; set; }
    public List<GroupWrapper> groupList { get; set; }

    // Flags for messages
    public static Boolean isErrorReturn { get; set; }
    public static String errorMessageReturn { get; set; }

    public static Boolean isSuccessReturn { get; set; }
    public static String successMessageReturn { get; set; }

    // Constructor
    public TimePeriodMappingController(ApexPages.StandardSetController stdSetController) {
        stdCtrl = stdSetController;

        // Reset flags
        isErrorReturn = false;
        errorMessageReturn = null;
        isSuccessReturn = false;
        successMessageReturn = null;

        // Selected Pay Sheet records
        List<Pay_Sheet__c> selectedPaySheets = [
            SELECT Id, From_Date__c, To_Date__c, Time_Period__c 
            FROM Pay_Sheet__c 
            WHERE Id IN :stdSetController.getSelected()
            AND From_Date__c != null AND To_Date__c != null 
            AND Time_Period__c = null
        ];

        // Group by From_Date + To_Date
        Map<String, GroupWrapper> groupedMap = new Map<String, GroupWrapper>();

        for (Pay_Sheet__c ps : selectedPaySheets) {
            String key = ps.From_Date__c.format() + ' - ' + ps.To_Date__c.format();

            if (!groupedMap.containsKey(key)) {
                groupedMap.put(key, new GroupWrapper(ps.From_Date__c, ps.To_Date__c));
            }
            groupedMap.get(key).paySheetIds.add(ps.Id);
        }

        groupList = groupedMap.values();
    }

    // Wrapper for grouped rows
    public class GroupWrapper {
        public Date fromDate { get; set; }
        public Date toDate { get; set; }
        public String selectedWeekDay { get; set; }
        public List<Id> paySheetIds { get; set; }

        public GroupWrapper(Date fromD, Date toD) {
            fromDate = fromD;
            toDate = toD;
            selectedWeekDay = null;
            paySheetIds = new List<Id>();
        }

        public String getFromDateFormatted() {
            return fromDate != null ? DateTime.newInstance(fromDate, Time.newInstance(0,0,0,0)).format('dd/MM/yyyy') : '';
        }

        public String getToDateFormatted() {
            return toDate != null ? DateTime.newInstance(toDate, Time.newInstance(0,0,0,0)).format('dd/MM/yyyy') : '';
        }
    }

    // Single dropdown function for Week Day options
    public List<SelectOption> getWeekDayOptions() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('', '-- Select Week Day --'));
        for (aed0n7__Analysis_2__c weekRec : [
            SELECT Id, Name FROM aed0n7__Analysis_2__c ORDER BY Name
        ]) {
            options.add(new SelectOption(weekRec.Id, weekRec.Name));
        }
        return options;
    }

    // Update all Pay Sheets based on selections
    public String updatePaySheets() {
        try {
            List<Pay_Sheet__c> updates = new List<Pay_Sheet__c>();
            
            Map<Id, String> psToWeekDay = new Map<Id, String>();
            for (GroupWrapper gw : groupList) {
                if (String.isNotBlank(gw.selectedWeekDay)) {
                    for (Id psId : gw.paySheetIds) {
                        psToWeekDay.put(psId, gw.selectedWeekDay);
                    }
                }
            }
            
            for (Id psId : psToWeekDay.keySet()) {
                updates.add(new Pay_Sheet__c(
                    Id = psId,
                    Time_Period__c = psToWeekDay.get(psId)
                ));
            }

            if (!updates.isEmpty()) {
                update updates;
                isSuccessReturn = true;
                successMessageReturn = 'Pay Sheets updated successfully!';
            }

        } catch (Exception e) {
            isErrorReturn = true;
            errorMessageReturn = e.getMessage();
        }
        return null;
    }
}