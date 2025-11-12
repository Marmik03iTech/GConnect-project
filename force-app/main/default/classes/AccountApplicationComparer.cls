public class AccountApplicationComparer {

    public static String compareRecordsAndGenerateCSV() {
        Map<String, Schema.SObjectField> fieldsA = Schema.SObjectType.Account.fields.getMap();
        Map<String, Schema.SObjectField> fieldsB = Schema.SObjectType.Application__c.fields.getMap();

        Set<String> commonFields = new Set<String>();
        for (String f : fieldsA.keySet()) {
            if (fieldsB.containsKey(f)) {
                commonFields.add(f);
            }
        }

        commonFields.remove('Id');
        commonFields.remove('Gconnect_Account__c');

        List<String> fieldList = new List<String>(commonFields);
        String fieldStr = fieldList.isEmpty() ? '' : String.join(fieldList, ',');

        String accountSOQL = 'SELECT ' + fieldStr + ' FROM Account WHERE RecordType.Name = \'Client\'';
        String appSOQL = 'SELECT Gconnect_Account__c, ' + fieldStr + ' FROM Application__c WHERE Gconnect_Account__c != null';

        List<Account> accountList = Database.query(accountSOQL);
        List<Application__c> appList = Database.query(appSOQL);

        Map<String, Account> accountMap = new Map<String, Account>();
        for (Account acc : accountList) {
            accountMap.put(acc.Id, acc);
        }

        Map<String, Application__c> appMap = new Map<String, Application__c>();
        for (Application__c app : appList) {
            if (app.Gconnect_Account__c != null) {
                appMap.put(app.Gconnect_Account__c, app);
            }
        }

        List<String> csvLines = new List<String>();
        csvLines.add('Field,Account Value,Application Value,Account Id'); // CSV Header

        for (String accId : accountMap.keySet()) {
            if (appMap.containsKey(accId)) {
                Account acc = accountMap.get(accId);
                Application__c app = appMap.get(accId);

                for (String fieldName : fieldList) {
                    Object valA = acc.get(fieldName);
                    Object valB = app.get(fieldName);

                    String strA = valA == null ? '' : String.valueOf(valA).replace(',', ' ');
                    String strB = valB == null ? '' : String.valueOf(valB).replace(',', ' ');

                    if (strA != strB) {
                        csvLines.add(fieldName + ',' + strA + ',' + strB + ',' + accId);
                    }
                }
            }
        }

        return String.join(csvLines, '\n');
    }
}