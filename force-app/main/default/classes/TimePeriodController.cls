public class TimePeriodController {
    public List<String> selectedTimePeriods { get; set; }

    public TimePeriodController() {
        selectedTimePeriods = new List<String>(); // Initialize list
    }

    public List<SelectOption> getTimePeriodOptions() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('Today', 'Today'));
        options.add(new SelectOption('This Week', 'This Week'));
        options.add(new SelectOption('This Month', 'This Month'));
        options.add(new SelectOption('This Year', 'This Year'));
        return options;
    }

    public void processSelectedValues() {
        System.debug('Selected Time Periods: ' + selectedTimePeriods);
    }
}