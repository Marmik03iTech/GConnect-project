public without sharing class AccountDuplicateChecker {
    
    public class ExistingAccountWrapper {
        @AuraEnabled public String accountId;
        @AuraEnabled public String accountName;
        @AuraEnabled public Map<String, String> fieldValues; // Holds matched field values dynamically
        @AuraEnabled public List<String> MatchedField;
    }
    
    public class ResponseWrapper {
        @AuraEnabled public Map<Id, ExistingAccountWrapper> matchedAccounts;
        @AuraEnabled public String matchAccountId;
        @AuraEnabled public Boolean duplicateFound;
    }

    @AuraEnabled
    public static ResponseWrapper searchExistingAccounts(String requestData, Id appId) {
        return searchExistingAccountDetails(requestData, appId, 'false');
    }
    public static ResponseWrapper searchExistingAccountDetails(String requestData, Id appId, String isSearchOnly) {
        
        Map<String, Object> requestMap = (Map<String, Object>) JSON.deserializeUntyped(requestData);
        
        Map<String, String> requestDataMap = new Map<String, String>();
        for (String key : requestMap.keySet()) {
            if (requestMap.get(key) instanceof String) {
                requestDataMap.put(key, (String) requestMap.get(key));
            }
        }
        
        List<Duplication_Field_Checker__mdt> activeFields = [
            SELECT MasterLabel, Is_Active__c FROM Duplication_Field_Checker__mdt WHERE Is_Active__c = true
        ];
        
        Set<String> fieldSet = new Set<String>();
        for (Duplication_Field_Checker__mdt field : activeFields) {
            fieldSet.add(field.MasterLabel);
        }
        
        List<String> filters = new List<String>();
        for (String field : fieldSet) {
            String val = requestDataMap.get(field);
            if (String.isNotBlank(val)) {
                filters.add(field + ' = \'' + String.escapeSingleQuotes(val) + '\'');
            }
        }
        
        if (filters.isEmpty()) {
            throw new AuraHandledException('No valid fields provided in request.');
        }
        
        String soql = 'SELECT Id,Name, ' + String.join(new List<String>(fieldSet), ', ') +
            ' FROM Account WHERE ' + String.join(filters, ' OR ');
        
        System.debug('SOQL --> ' + soql);
        
        List<Account> listAcc = Database.query(soql);
        
        // Step 6: Process matched records
        Map<Id, ExistingAccountWrapper> listAccWrapper = new Map<Id, ExistingAccountWrapper>();
        List<String> bestMatchAccounts = new List<String>();
        Boolean duplicateFound = false;
        Id bestMatchAccId = null;
        Integer maxMatchCount = 0;
        
        Map<String, String> fieldLabelMap = new Map<String, String>{
            'Email__c' => 'Email',
                'Driving_Licence_Number__c' => 'DL Number',
                'National_Insurance_Number__c' => 'NI Number'
                };
        
        for (Account acc : listAcc) {
            ExistingAccountWrapper EAW = new ExistingAccountWrapper();
            EAW.accountId = acc.Id;
            EAW.accountName = acc.Name;
            EAW.fieldValues = new Map<String, String>();
            EAW.MatchedField = new List<String>();
            
            Integer matchCount = 0;
            
            for (String field : fieldSet) {
                String accVal = (String) acc.get(field);
                String reqVal = requestDataMap.get(field);
                
                EAW.fieldValues.put(field, accVal);
                
                if (accVal != null && accVal == reqVal) {
                    matchCount++;
                    if (fieldLabelMap.containsKey(field)) {
                        EAW.MatchedField.add(fieldLabelMap.get(field));
                    } else {
                        EAW.MatchedField.add(field);
                    }
                }
            }
            
            if (matchCount > 0) {
                duplicateFound = true;
                listAccWrapper.put(acc.Id, EAW);
            }
            
            if (matchCount == fieldSet.size()) {
                bestMatchAccounts.add(acc.Id);
            }
            
        }
        
        if(isSearchOnly == null || isSearchOnly != 'True') {
            Application__c appUpdate = new Application__c(Id = appId);
            appUpdate.Duplicate_Found__c = false;
            if (!bestMatchAccounts.isEmpty()) {
                appUpdate.Match_Account__c = bestMatchAccounts[0];
            } else {
                appUpdate.Match_Account__c = null;
            }
            if (duplicateFound && bestMatchAccounts.isEmpty()) {
                appUpdate.Duplicate_Found__c = true;
            }
            
            if (!bestMatchAccounts.isEmpty() || duplicateFound) {
                update appUpdate;
            }
        }
        // Step 8: Prepare and return response
        ResponseWrapper response = new ResponseWrapper();
        response.matchedAccounts = listAccWrapper.isEmpty() ? null : listAccWrapper;
        response.matchAccountId = !bestMatchAccounts.isEmpty() ? bestMatchAccounts[0] : null;
        response.duplicateFound = duplicateFound;
        
        return response;
    }
    
    @AuraEnabled
    public static AccountDuplicateChecker.ResponseWrapper getApplicationDetails(Id appID) {
        
        List<Duplication_Field_Checker__mdt> activeFields = [
            SELECT MasterLabel, Is_Active__c FROM Duplication_Field_Checker__mdt WHERE Is_Active__c = true
        ];
        
        Set<String> fieldSet = new Set<String>();
        for (Duplication_Field_Checker__mdt field : activeFields) {
            fieldSet.add(field.MasterLabel);
        }
        
        String soql = 'SELECT  ' + String.join(new List<String>(fieldSet), ', ') +
            ' FROM Application__c WHERE Id = :appID LIMIT 1 ';        
        
        Application__c app = Database.query(soql);
        
        Map<String, Object> requestMap = app.getPopulatedFieldsAsMap();
        
        String requestData = JSON.serialize(requestMap);
        
        AccountDuplicateChecker.ResponseWrapper result = AccountDuplicateChecker.searchExistingAccountDetails(requestData, app.Id, 'True');
        
        return result;
    }
}