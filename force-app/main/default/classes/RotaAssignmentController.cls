public without sharing class RotaAssignmentController {

    @AuraEnabled
    public static Map<String,String> getMainContractorId(String userId){
        User userRec = [Select Id, ContactId, Contact.AccountId, Contact.Account.Name from User WHERE Id =: userId LIMIT 1];
        if(userRec.ContactId == null){
            throw new AuraHandledException('No Contact linked to User.');
        }
        Map<String,String> returnMap = new Map<String,String>();
        if (userRec.Contact != null && userRec.Contact.AccountId != null) {
            returnMap.put('MCAccountName', userRec.Contact.Account.Name);
            returnMap.put('MCAccountId', userRec.Contact.AccountId);
        } else {
            throw new AuraHandledException('No Account linked to this Contact.');
        }
        return returnMap;
    }


    @AuraEnabled
    public static Map<String, List<Map<String, String>>> getROTAFilterOptions(String mainContractorId, List<String> scStatusList) {
        
        Map<String, List<Map<String, String>>> filterOptions = new Map<String, List<Map<String, String>>>();
        filterOptions.put('endUsers', new List<Map<String, String>>());
        filterOptions.put('depots', new List<Map<String, String>>());
        filterOptions.put('vehicleOprions', new List<Map<String, String>>());
        filterOptions.put('routeOprions', new List<Map<String, String>>());


        List<Map<String, String>> vehicleOptions = new List<Map<String, String>>();
        List<Vehicle__c> vehicleList = [SELECT Id, VIN__c, Name, Fleet_Status__c, Status__c FROM Vehicle__c WHERE Fleet_Status__c = 'Available' ORDER BY Name];
        for(Vehicle__c vehRec : vehicleList){
            vehicleOptions.add(new Map<String, String>{
                'label' => vehRec.Name,
                'value' => vehRec.Id
            });

        }

        List<Map<String, String>> productOptions = new List<Map<String, String>>();
        List<Product2> productList = [SELECT Id, Name FROM Product2 WHERE Family = 'ROTA' ORDER BY Name];
        for(Product2 proRec : productList){
            productOptions.add(new Map<String, String>{
                'label' => proRec.Name,
                'value' => proRec.Id
            });
        }

        filterOptions.put('vehicleOprions', vehicleOptions);
        filterOptions.put('routeOprions', productOptions);

        if (String.isBlank(mainContractorId)) {
            return filterOptions;
        }
        // List<Application__c> applicationList = (scStatusList == null || scStatusList.isEmpty())
        //     ? [SELECT Id FROM Application__c WHERE Main_Contractor__c = :mainContractorId]
        //     : [SELECT Id FROM Application__c WHERE Main_Contractor__c = :mainContractorId AND SC_Status__c IN :scStatusList];

        // if (applicationList.isEmpty()) {
        //     return filterOptions;
        // }

        // Map<Id, String> uniqueEndUsers = new Map<Id, String>();
        // Map<Id, String> uniqueDepots   = new Map<Id, String>();

        // for (Associate__c associateRecord : [
        //     SELECT End_User__r.Id, End_User__r.Name, Depot__r.Id, Depot__r.Name
        //     FROM Associate__c
        //     WHERE Application__c IN :applicationList
        // ]) {
        //     if (associateRecord.End_User__r != null) {
        //         uniqueEndUsers.put(associateRecord.End_User__r.Id, associateRecord.End_User__r.Name);
        //     }
        //     if (associateRecord.Depot__r != null) {
        //         uniqueDepots.put(associateRecord.Depot__r.Id, associateRecord.Depot__r.Name);
        //     }
        // }

        List<aed0n7__Analysis_1__c> depotList = [SELECT Id, Name, Main_Contractor__c 
                                                    FROM aed0n7__Analysis_1__c 
                                                    WHERE Main_Contractor__c =:mainContractorId
                                                    ORDER BY Name];

        List<Map<String, String>> endUserOptions = new List<Map<String, String>>();
        List<Map<String, String>> depotOptions = new List<Map<String, String>>();
        if(!depotList.isEmpty()){
            for (aed0n7__Analysis_1__c depot : depotList) {
                depotOptions.add(new Map<String, String>{
                    'label' => depot.Name,
                    'value' => (String)depot.Id
                });
            }
        }
        
        for (AggregateResult ar : [SELECT End_User__c, End_User__r.Name FROM Associate__c 
                                    WHERE Account__r.Main_Contractor__c =:mainContractorId 
                                    AND End_User__c != null
                                    GROUP BY End_User__c, End_User__r.Name
                                    ORDER BY End_User__r.Name]) {

            Id endUserId = (Id) ar.get('End_User__c');
            String endUserName = (String) ar.get('Name');                                        

            endUserOptions.add(new Map<String, String>{
                'label' => endUserName,
                'value' => (String)endUserId
            });
        }

        filterOptions.put('endUsers', endUserOptions);
        filterOptions.put('depots', depotOptions);

        return filterOptions;
    }

    public class PagedResp {
        @AuraEnabled public List<Map<String, Object>> records;
        @AuraEnabled public Integer nextOffset; // pass back to LWC
        @AuraEnabled public Boolean hasMore;
        public PagedResp(List<Map<String, Object>> recs, Integer nextOff, Boolean more) {
            records = recs; nextOffset = nextOff; hasMore = more;
        }
    }
    
    @AuraEnabled
    public static PagedResp getMCandSCDetailsPage(
        String mainContractorId,
        List<String> scStatusList,
        Integer pageSize,
        Integer offsetSize,
        String endUserFilter,  
        String depotFilter,
        String driverFilter      
    ){

        Map<Id, Set<String>> app2Depot = new Map<Id, Set<String>>();
        Map<Id, Set<String>> app2EndUser = new Map<Id, Set<String>>();
        Map<Id, Map<String, String>> app2AccInfo = new Map<Id, Map<String, String>>();
        List<Map<String, Object>> resultListMap = new List<Map<String, Object>>();

        if (String.isBlank(mainContractorId) || String.isBlank(endUserFilter) || String.isBlank(depotFilter)) 
            return new PagedResp(new List<Map<String,Object>>(), 0, false);        
        // Base WHERE
        List<String> wheres = new List<String>{'Main_Contractor__c = :mainContractorId'};
        if (scStatusList != null && !scStatusList.isEmpty()) {
            wheres.add('SC_Status__c IN :scStatusList');
        }
        if (String.isNotBlank(endUserFilter)  && String.isNotBlank(depotFilter) ) {
            
            wheres.add(
                'Id IN (SELECT Application__c FROM Associate__c ' +
                'WHERE End_User__c = :endUserFilter AND Depot__c = :depotFilter)'
            );
        } 
        // if (String.isNotBlank(driverFilter)) {
        //     wheres.add(
        //         ' Client_Name__c LIKE \'%' + String.escapeSingleQuotes(driverFilter.trim()) + '%\''
        //     );
        // }
        if (String.isNotBlank(driverFilter)) {
            wheres.add(
                '(Client_Name__c LIKE \'%' + String.escapeSingleQuotes(driverFilter.trim()) + '%\' ' +
                ' OR First_Name__c LIKE \'%' + String.escapeSingleQuotes(driverFilter.trim()) + '%\' ' +
                ' OR Last_Name__c LIKE \'%' + String.escapeSingleQuotes(driverFilter.trim()) + '%\')'
            );
        }

        
        String soql =
            'SELECT Id, Client_Name__c, First_Name__c, Last_Name__c, Main_Contractor__c,' +
            '       SC_Status__c, Role__c, Phone__c, CreatedDate,' +
            '       Engage_Status__c, Main_Contractor_ID__c,' +
            '       Gconnect_Account__r.Generate_ID__c, Gconnect_Account__r.Name,Gconnect_Account__r.Email__c,' +
            '       Gconnect_Account__c,Gconnect_Account__r.Phone ' +
            'FROM Application__c WHERE ' + String.join(wheres, ' AND ') + ' ' +
            'ORDER BY Client_Name__c ASC, CreatedDate DESC, Id DESC ' +
            'LIMIT :pageSize OFFSET :offsetSize';
        List<Application__c> pageApps = Database.query(soql);
        
        List<Associate__c> assocPage = [
            SELECT Application__c,
                   Depot__r.Name,
                   End_User__r.Name,
                   Application__r.Phone__c,
                   Application__r.Gconnect_Account__r.Generate_ID__c,
                   Application__r.Gconnect_Account__r.Name,
                   Application__r.Gconnect_Account__r.Email__c,
                   Application__r.Gconnect_Account__r.Phone
            FROM Associate__c
            WHERE Application__c IN :pageApps
        ];
        
        for (Associate__c ascRec : assocPage) {
            // Depots
            if (ascRec.Depot__r != null) {
                Set<String> depsList = app2Depot.get(ascRec.Application__c);
                if (depsList == null) {
                    depsList = new Set<String>();
                    app2Depot.put(ascRec.Application__c, depsList);
                }
                depsList.add(ascRec.Depot__r.Name);
            }
        
            // End Users
            if (ascRec.End_User__r != null) {
                Set<String> eusList = app2EndUser.get(ascRec.Application__c);
                if (eusList == null) {
                    eusList = new Set<String>();
                    app2EndUser.put(ascRec.Application__c, eusList);
                }
                eusList.add(ascRec.End_User__r.Name);
            }
        
            // Account info
            if (ascRec.Application__r.Gconnect_Account__c != null) {
                Map<String, String> info = app2AccInfo.get(ascRec.Application__c);
                if (info == null) {
                    info = new Map<String, String>();
                    app2AccInfo.put(ascRec.Application__c, info);
                }
                info.put('AccountName',     ascRec.Application__r.Gconnect_Account__r.Name);
                info.put('AccountEmail',    ascRec.Application__r.Gconnect_Account__r.Email__c);
                info.put('AccountPhone',    ascRec.Application__r.Gconnect_Account__r.Phone);
                info.put('Generate_ID__c',  ascRec.Application__r.Gconnect_Account__r.Generate_ID__c);
                info.put('AccountID',       String.valueOf(ascRec.Application__r.Gconnect_Account__c));
            }
        }

        for (Application__c appRec : pageApps) {
            Map<String, Object> row = convertApplicationToMap(
                appRec,  app2Depot, app2EndUser, app2AccInfo
            );
            resultListMap.add(row);
        }
        
        // Simple hasMore heuristic (good enough with OFFSET)
        Boolean hasMore = (pageApps.size() == pageSize);
        Integer nextOff = (offsetSize == null ? 0 : offsetSize) + pageApps.size();
        
        return new PagedResp(resultListMap, nextOff, hasMore);
    }

    private static Map<String, Object> convertApplicationToMap(Application__c acc, Map<Id, Set<String>> appIdToDepotNamesMap, Map<Id, Set<String>> appIdToEndUserNamesMap, Map<Id, Map<String, String>> appIdToAccountInfoMap ) {
        Map<String, Object> accMap = new Map<String, Object>();
        Map<String, Object> recordMap = acc.getPopulatedFieldsAsMap();
        accMap.putAll(recordMap);
        accMap.put('App_SC_Status__c', acc.SC_Status__c);
        if (appIdToDepotNamesMap != null && appIdToDepotNamesMap.containsKey(acc.Id)) {
            Set<String> depotNames = appIdToDepotNamesMap.get(acc.Id);
            accMap.put('Depot_Name__c', String.join(new List<String>(depotNames), ', '));
        }
        
        if (appIdToEndUserNamesMap != null && appIdToEndUserNamesMap.containsKey(acc.Id)) {
            accMap.put('End_User_Name__c', String.join(new List<String>(appIdToEndUserNamesMap.get(acc.Id)), ', '));
        }
        
        if (appIdToAccountInfoMap != null && appIdToAccountInfoMap.containsKey(acc.Id)) {
            Map<String, String> accInfo = appIdToAccountInfoMap.get(acc.Id);
            accMap.put('Driver_Name__c', accInfo.get('AccountName'));
            accMap.put('Email__c', accInfo.get('AccountEmail'));
            accMap.put('Phone', accInfo.get('AccountPhone'));
            accMap.put('Generate_ID__c', accInfo.get('Generate_ID__c'));
            accMap.put('Account_ID__c', accInfo.get('AccountID'));
            
        }else {
            accMap.put('Driver_Name__c', acc.Client_Name__c);
        }
        
        return accMap;
    }

    @AuraEnabled
    public static List<Vehicle__c> searchVehiclesByVin(String vehicleSearchName, Integer limitSize) {
        User userRec = [Select Id, ContactId, Contact.AccountId, Contact.Account.Name from User WHERE Id =: UserInfo.GetUserId() LIMIT 1];
        if(userRec.ContactId == null){
            throw new AuraHandledException('No Contact linked to User.');
        }
        
        Integer sizeLimit = (limitSize == null || limitSize <= 0) ? 10 : limitSize;
        List<Vehicle__c> vehicleList = new List<Vehicle__c>();
        if (!String.isBlank(vehicleSearchName)) {
            String searchPattern =  String.escapeSingleQuotes(vehicleSearchName.trim()) + '%';
            vehicleList = [
                SELECT Id, Name, VIN__c, Status__c, Depot_Location__r.Name, Fleet_Status__c
                FROM Vehicle__c
                WHERE VIN__c LIKE :searchPattern 
                    AND Fleet_Status__c = 'Available' 
                AND Allocated_To__c = :userRec.Contact.AccountId
                ORDER BY VIN__c
                LIMIT :sizeLimit
            ];
        }else{
            vehicleList = [
                SELECT Id, Name, VIN__c, Status__c, Depot_Location__r.Name, Fleet_Status__c
                FROM Vehicle__c
                WHERE Fleet_Status__c = 'Available' 
                AND Allocated_To__c = :userRec.Contact.AccountId
                ORDER BY VIN__c
                LIMIT :sizeLimit
            ];
        }
        
        return vehicleList;
    }

    @AuraEnabled
    public static List<Product2> searchRoutes(String searchKey, Integer limitSize, String mainContractorId) {
        Integer sizeLimit = (limitSize == null || limitSize <= 0) ? 10 : limitSize;
        List<Product2> routeList = new List<Product2>();
        Set<Id> prodIdSet = new Set<Id>();
        if (!String.isBlank(mainContractorId)) {
            for (Rota_Product_Config__c rpcRec : [SELECT Product__c FROM Rota_Product_Config__c 
                                                    WHERE Main_Contractor__c = :mainContractorId 
                                                    AND Product__c != null
                                                    AND Additional_Deduction__c = false
                                                    AND Additional_Payment__c = false    
                                                ]
            ) {
                prodIdSet.add(rpcRec.Product__c);
            }
        }
        if (prodIdSet.isEmpty()) {
            return routeList;
        }
        if (!String.isBlank(searchKey)) {
            routeList = [
                SELECT Id, Name FROM Product2 WHERE Id IN : prodIdSet
                AND Name LIKE :'%' + String.escapeSingleQuotes((searchKey == null ? '' : searchKey).trim()) + '%'
                ORDER BY Name LIMIT :sizeLimit
            ];
        }else{
            routeList = [
                SELECT Id, Name FROM Product2 WHERE Id IN : prodIdSet
                ORDER BY Name LIMIT :sizeLimit
            ];
        }

        return routeList;
    }
    
    @AuraEnabled
    public static List<Map<String, object>> getWeeklyAssignments(String mainContractorId, String endUserId, String depotId, List<Id> driverIds,
                                                                   String weekStartDate, String weekEndDate,Integer pageSize, Integer offsetSize
    ){
        List<Map<String, object>> resultList = new List<Map<String, object>>();
        Map<Id, List<Driver_Availability__c>> driverAvailabilityMap = new Map<Id, List<Driver_Availability__c>>();

        if (String.isBlank(weekStartDate) || String.isBlank(weekEndDate)) {
            resultList.add(new Map<String, Object>{ 'error' => 'Week start and end dates are required.' });
            return resultList;
        }
        if (driverIds == null || driverIds.isEmpty()) {
            resultList.add(new Map<String, Object>{ 'error' => 'driverIds are required.' });
            return resultList;
        }                                                            

        Date startDate = Date.valueOf(weekStartDate);
        Date endDate = Date.valueOf(weekEndDate);   

        // --- Driver Availability Map ---
        List<Driver_Availability__c> drvAvailList = DriverAvailabilityController.getDriverAvailabilityROTA(startDate, endDate); 
        for (Driver_Availability__c daRec : drvAvailList) {
            if (!driverAvailabilityMap.containsKey(daRec.Driver_Name__c)) {
                driverAvailabilityMap.put(daRec.Driver_Name__c, new List<Driver_Availability__c>());
            }
            driverAvailabilityMap.get(daRec.Driver_Name__c).add(daRec);
        }

        // --- Where Clause ---
        List<String> whereCriteria = new List<String>();
        if (!String.isBlank(mainContractorId)) {
            whereCriteria.add('DSP__c = \'' + String.escapeSingleQuotes(mainContractorId) + '\'');
        }
        if (!String.isBlank(endUserId)) {
            whereCriteria.add('End_User__c = \'' + String.escapeSingleQuotes(endUserId) + '\'');
        }
        if (!String.isBlank(depotId)) {
            whereCriteria.add('Depot__c = \'' + String.escapeSingleQuotes(depotId) + '\'');
        }
        if (startDate != null) {
            whereCriteria.add('Week_Start_Date__c >= ' + String.valueOf(startDate) );
        }
        if (endDate != null) {
            whereCriteria.add('Week_End_Date__c <= ' + String.valueOf(endDate)  );
        }
        if (driverIds != null && !driverIds.isEmpty()) {
            List<String> escapedIds = new List<String>();
            for(String d : driverIds) {
                escapedIds.add('\'' + String.escapeSingleQuotes(d) + '\'');
            }
            whereCriteria.add('Application__c IN (' + String.join(escapedIds, ',') + ')');
        }

        String objQuery =  'SELECT Id, Name, CreatedDate, DSP__c, Driver__c, End_User__c, Depot__c, Vehicle__c, Stand_By__c, Application__c, ' +
                                'DSP__r.Name, Driver__r.Name, End_User__r.Name, Depot__r.Name, Vehicle__r.Name, Vehicle__r.VIN__c, Vehicle__r.Fleet_Status__c, ' +
                                'Status__c, FuelCardGiven__c, FuelCardLast4__c, DriverRole__c, Notified_Date__c, Paid__c, RouteHour__r.Name, ' +
                                'Week_Start_Date__c, Week_End_Date__c, Paysheet_Created__c, Date__c, Start_TIme__c, ' +
                                'End_Time__c, RouteHour__c, Is_Device_Allocated__c, Device_Number__c ' +
                        'FROM Rota_Assignment__c WHERE ' + String.join(whereCriteria, ' AND ');
                        //+ ' LIMIT '+ pageSize +' OFFSET '+ offsetSize;    

        List<Rota_Assignment__c> assignments = Database.query(objQuery);

        // --- Conflict Detection Maps ---
        // Key = DriverId|Date|DSP, Value = List<Rota_Assignment__c>
        Map<String, List<Rota_Assignment__c>> conflictDepotMap = new Map<String, List<Rota_Assignment__c>>();
        // Key = DriverId|Date, Value = Set<DSP>
        Map<String, Set<Id>> driverDateDSPMap = new Map<String, Set<Id>>();

        List<Rota_Assignment__c> allRotaAssignmentList = [
            SELECT Id, Name, CreatedDate, DSP__c, Driver__c, End_User__c, Depot__c, Date__c, Application__c, 
                DSP__r.Name, Depot__r.Name
            FROM Rota_Assignment__c
        ];

        if(!allRotaAssignmentList.isEmpty()){
            for (Rota_Assignment__c assignment : allRotaAssignmentList) {
                if (assignment.Application__c == null || assignment.Date__c == null || assignment.DSP__c == null) continue;

                // For Single DSP / Depot validation
                String keyDSP = assignment.Application__c + '|' + String.valueOf(assignment.Date__c) + '|' + assignment.DSP__c;
                if (!conflictDepotMap.containsKey(keyDSP)) {
                    conflictDepotMap.put(keyDSP, new List<Rota_Assignment__c>());
                }
                conflictDepotMap.get(keyDSP).add(assignment);

                // For Multiple DSP validation
                String keyDate = assignment.Application__c + '|' + String.valueOf(assignment.Date__c);
                if (!driverDateDSPMap.containsKey(keyDate)) {
                    driverDateDSPMap.put(keyDate, new Set<Id>());
                }
                driverDateDSPMap.get(keyDate).add(assignment.DSP__c);
            }
        }

        // --- Build Final Result ---
        for (Rota_Assignment__c assignment : assignments) {
            Map<String, Object> recordMap = new Map<String, Object>();
            Map<String, Object> assignMap = assignment.getPopulatedFieldsAsMap();
            recordMap.putAll(assignMap);

            // --- Availability Check ---
            Boolean isAvailable = true;
            String availabilityReason = null;
            List<Driver_Availability__c> availList = driverAvailabilityMap.get(assignment.Application__c);
            if (assignment.Date__c != null && availList != null) {
                for (Driver_Availability__c daRec : availList) {
                    if (assignment.Date__c >= daRec.From_Date__c && assignment.Date__c <= daRec.To_Date__c) {
                        isAvailable = false;          
                        availabilityReason = daRec.Reason__c; 
                        break; 
                    }
                }
            }
            recordMap.put('Available', isAvailable);
            recordMap.put('AvailabilityReason', availabilityReason);

             resultList.add(recordMap);
        }

        return resultList;                                                          
    }

    @AuraEnabled
    public static Map<String, Map<String, Object>> getDriverDateWiseConflicts(String weekStartDate, String weekEndDate, String mainContractorId,
                                                                        List<Id> driverIds, String depotId, String endUserId
    ) {
        Map<String, Map<String, Object>> resultMap = new Map<String, Map<String, Object>>();
         Map<String, Id> driverWiseAccountMap = new Map<String,Id>();

        List<Application__c> applicationRecords = [SELECT Id, Gconnect_Account__c FROM Application__c WHERE Id =:driverIds];
        for(Application__c app : applicationRecords){
            driverWiseAccountMap.put(app.Id, app.Gconnect_Account__c);
        }

        if (driverIds == null || driverIds.isEmpty() || mainContractorId == null) return resultMap;
        Date startDate = Date.valueOf(weekStartDate);
        Date endDate = Date.valueOf(weekEndDate);   
        // Fetch assignments for the week
        List<Rota_Assignment__c> assignments = [
            SELECT Id, Application__c, Date__c, DSP__c, Depot__c, Depot__r.Name,Application__r.Gconnect_Account__c
            FROM Rota_Assignment__c
            WHERE Application__c IN :driverIds
            AND Date__c >= :startDate
            AND Date__c <= :endDate
            AND DSP__c = :mainContractorId
        ];

        // Build conflict maps
        Map<String, List<Rota_Assignment__c>> conflictDepotMap = new Map<String, List<Rota_Assignment__c>>();
        Map<String, Set<Id>> driverDateDSPMap = new Map<String, Set<Id>>();
       
        for (Rota_Assignment__c a : assignments) {
            String keyDepot = a.Application__c + '|' + String.valueOf(a.Date__c) + '|' + a.DSP__c;
            if (!conflictDepotMap.containsKey(keyDepot)) conflictDepotMap.put(keyDepot, new List<Rota_Assignment__c>());
            conflictDepotMap.get(keyDepot).add(a);
        }
        
        List<Rota_Assignment__c> anotherDSPAssignments = [
            SELECT Id, Application__c, Date__c, DSP__c, Depot__c, Depot__r.Name,Application__r.Gconnect_Account__c
            FROM Rota_Assignment__c
            WHERE Application__r.Gconnect_Account__c IN :driverWiseAccountMap.values()
            AND Date__c >= :startDate
            AND Date__c <= :endDate
            AND DSP__c != :mainContractorId
        ];
        
        for (Rota_Assignment__c a : anotherDSPAssignments) {
            
            String keyDSP = a.Application__r.Gconnect_Account__c + '|' + String.valueOf(a.Date__c);
            if (!driverDateDSPMap.containsKey(keyDSP)) driverDateDSPMap.put(keyDSP, new Set<Id>());
            driverDateDSPMap.get(keyDSP).add(a.DSP__c);
        }

        // Loop through drivers & dates
        for (Id driverId : driverIds) {
            for (Integer i = 0; i <= startDate.daysBetween(endDate); i++) {
                Date currentDate = startDate.addDays(i);
                String dateStr = DateTime.newInstance(currentDate, Time.newInstance(0,0,0,0))
                                 .format('yyyy-MM-dd');
                String key = driverId + '-' + dateStr;
                Map<String, Object> recordMap = new Map<String, Object>();

                // Depot conflict
                Boolean hasDepotConflict = false;
                String depotConflictReason;
                String keyDepot = driverId + '|' + String.valueOf(currentDate) + '|' + mainContractorId;

                List<Rota_Assignment__c> sameDayAssignments = conflictDepotMap.get(keyDepot);
                if (sameDayAssignments != null) {
                    Set<Id> depotSet = new Set<Id>();
                    for (Rota_Assignment__c a : sameDayAssignments) {
                        if (a.Depot__c != depotId){
                            hasDepotConflict = true;
                            depotConflictReason = 'Driver already working under another Depot '+  a.Depot__r.Name;
                        }
                    }
                }

                // DSP conflict
                Boolean multiDSPConflict = false;
                String multiDSPReason;
                String keyDSP = driverWiseAccountMap.get(driverId) + '|' + String.valueOf(currentDate);
                Set<Id> dspSet = driverDateDSPMap.get(keyDSP);
                if (dspSet != null && dspSet.size()>0 ) {
                    multiDSPConflict = true;
                    multiDSPReason = 'Unavaliable';
                }

                // Add to map
                recordMap.put('hasDepotConflict', hasDepotConflict);
                recordMap.put('depotConflictReason', depotConflictReason);
                recordMap.put('multiDSPConflict', multiDSPConflict);
                recordMap.put('multiDSPConflictReason', multiDSPReason);

                resultMap.put(key, recordMap);
            }
        }

        return resultMap;
    }



    @AuraEnabled
    public static Map<String, Object> saveOrUpdateRotaAssignment(String rotaInputForm) {
        Map<String, Object> result = new Map<String, Object>();

        try {
            System.debug('rotaInputForm: ' + JSON.serialize(rotaInputForm));
            if (String.isBlank(rotaInputForm)) {
                result.put('error', 'Missing rota input payload.');
                return result;
            }

            Map<String, Object> data = (Map<String, Object>) JSON.deserializeUntyped(rotaInputForm);
            System.debug('data: ' + JSON.serialize(data));
            if (data == null || data.isEmpty()) {
                result.put('error', 'Invalid rota input JSON.');
                return result;
            }

            String recId = data.containsKey('assignmentId') ? (String) data.get('assignmentId') : null;

            Date rotaDate;
            if (data.containsKey('rotaDate') && data.get('rotaDate') != null) {
                rotaDate = Date.valueOf((String) data.get('rotaDate'));
            }

            // Check for validation: Vehicle is already allocated or not 
            //if(data.containsKey('vehicleRegId') && data.get('vehicleRegId') != null){
            //    String vehicleId = (String) data.get('vehicleRegId');
            //    System.debug('vehicleId: ' + JSON.serialize(vehicleId));
            //    List<Rota_Assignment__c> vehicleAllocatedList;
            //        if (String.isBlank(recId)) {
            //           // Insert: no record id yet
            //            vehicleAllocatedList = [
            //                SELECT Id, Date__c, Vehicle__c 
            //                FROM Rota_Assignment__c 
            //                WHERE Date__c = :rotaDate
            //                AND Vehicle__c = :vehicleId
            //            ];
            //        } else {
            //            // Update: exclude current record
            //            vehicleAllocatedList = [
            //                SELECT Id, Date__c, Vehicle__c 
            //                FROM Rota_Assignment__c 
            //                WHERE Date__c = :rotaDate
            //                AND Vehicle__c = :vehicleId
            //                AND Id != :recId
            //            ];
            //        }
            //    if(!vehicleAllocatedList.isEmpty()){
            //        for(Rota_Assignment__c rotaRec: vehicleAllocatedList){
            //            if(vehicleId == rotaRec.Vehicle__c){
            //                result.put('validError', 'The vehicle has already been allocated on this date.');
            //                return result;
            //            }
            //        }
            //    }
                
            //}
			//else{
            //    result.put('error', 'Vehicle is required.');
            //    return result;
            //}
            
            

            //  Fetch existing record if update, else create new
            Rota_Assignment__c rota;
            System.debug('recId: ' + JSON.serialize(recId));
            if (!String.isBlank(recId)) {
                rota = [
                    SELECT Id, Vehicle__c, RouteHour__c, Depot__c, End_User__c, Driver__c,
                        DSP__c, Is_Device_Allocated__c, Device_Number__c, FuelCardGiven__c,
                        FuelCardLast4__c, Status__c, Start_TIme__c, End_Time__c,
                        Date__c, Week_Start_Date__c, Week_End_Date__c, Application__c
                    FROM Rota_Assignment__c
                    WHERE Id = :recId
                    LIMIT 1
                ];
            } else {
                rota = new Rota_Assignment__c();
            }
            System.debug('rota: ' + JSON.serialize(rota));
            Map<String, String> appAccountMap =  new Map<String, String>();
            if(data.containsKey('driverId')&& data.get('driverId')!= null){
                Id drvrId = (Id) data.get('driverId');
                List<Id> driverIds = new List<Id>{ drvrId };
                if (driverIds != null && !driverIds.isEmpty()) {
                    appAccountMap = getAccountIdFromAppId(driverIds);
                }
            }
            if (data.containsKey('vehicleRegId')) rota.Vehicle__c = (String) data.get('vehicleRegId');
            if (data.containsKey('routeCodeId')) rota.RouteHour__c = (String) data.get('routeCodeId');
            if (data.containsKey('depot')) rota.Depot__c = (String) data.get('depot');
            if (data.containsKey('endUser')) rota.End_User__c = (String) data.get('endUser');
            if (data.containsKey('driverId')) {
                rota.Driver__c = data.get('driverId') != null
                                ? appAccountMap.get((String) data.get('driverId'))
                                : null;
                rota.Application__c = (String) data.get('driverId');                                 
            }
            if (data.containsKey('mainContractorId')) rota.DSP__c = (String) data.get('mainContractorId');
            if (data.containsKey('deviceAllocated')) rota.Is_Device_Allocated__c = (Boolean) data.get('deviceAllocated');
            if (data.containsKey('deviceNumber')) rota.Device_Number__c = (Boolean) data.get('deviceAllocated') ? (String) data.get('deviceNumber'): null;
            if (data.containsKey('fuelCard')) rota.FuelCardGiven__c = (Boolean) data.get('fuelCard');
            if (data.containsKey('fuelLast4')) rota.FuelCardLast4__c = (Boolean) data.get('fuelCard') ? (String) data.get('fuelLast4'): null;
            rota.Status__c = 'Planned';

            if (data.containsKey('startTime') && data.get('startTime') != null) {
                Time t = parseTime((String) data.get('startTime'));
                if (t != null) rota.Start_Time__c = t;
            }
            if (data.containsKey('endTime') && data.get('endTime') != null) {
                Time t = parseTime((String) data.get('endTime'));
                if (t != null) rota.End_Time__c = t;
            }

            // Date fields
            if (data.containsKey('rotaDate')) rota.Date__c = data.get('rotaDate') != null ? Date.valueOf((String) data.get('rotaDate')) : null;
            if (data.containsKey('weekStartDate') && data.containsKey('weekEndDate')) {
                rota.Week_Start_Date__c = data.get('weekStartDate') != null ? convertToDate((String)data.get('weekStartDate')) : null;
                rota.Week_End_Date__c   = data.get('weekEndDate') != null ? convertToDate((String)data.get('weekEndDate')) : null;
            } 
            upsert rota;

            // Fetch back inserted/updated record
            Rota_Assignment__c savedRota = [
                SELECT  Id, Vehicle__c, RouteHour__c, Depot__c, End_User__c, Driver__c,Name, 
                        DSP__c, Is_Device_Allocated__c, Device_Number__c, FuelCardGiven__c,
                        FuelCardLast4__c, Status__c, Start_TIme__c, End_Time__c,
                        Vehicle__r.VIN__c, Vehicle__r.Name, Vehicle__r.Fleet_Status__c,Vehicle__r.Status__c,
                        RouteHour__r.Name,Stand_By__c, Paid__c, Paysheet_Created__c,
                        Date__c, Week_Start_Date__c, Week_End_Date__c
                FROM Rota_Assignment__c 
                WHERE Id = :rota.Id 
                LIMIT 1
            ];
            System.debug('Saved Rota Assignment: ' + JSON.serialize(savedRota));
            result.put('rotaId', savedRota.Id);
            result.put('rotaName', savedRota.Name);
            result.put('status', savedRota.Status__c);
            result.put('recordData', savedRota);
            return result;
        }
        catch (Exception e) {
            String errorMessage = 'Error while saving rota assignment: ' + e.getMessage();
            errorMessage += ' | Stack Trace: ' + e.getStackTraceString();
            result.put('error', errorMessage);
            return result;
        }
    }

    @AuraEnabled
    public static List<Rota_Assignment__c> getWeeklyStandByDrivers(String mainContractorId, String endUserId, String depotId,
                                                                List<Id> driverIds, String weekStartDate, String weekEndDate,
                                                                Integer pageSize, Integer offsetSize){
    	
		List<Rota_Assignment__c> resultList = new List<Rota_Assignment__c>();
		
                                                                    
		if (String.isBlank(weekStartDate) || String.isBlank(weekEndDate)) {
            return resultList;
        }
        if (driverIds == null || driverIds.isEmpty()) {
            return resultList;
        }                                                            
		Date startDate = Date.valueOf(weekStartDate);
		Date endDate = Date.valueOf(weekEndDate);   
                                                                    
        List<String> whereCriteria = new List<String>();
		if (!String.isBlank(mainContractorId)) {
            whereCriteria.add('DSP__c = \'' + String.escapeSingleQuotes(mainContractorId) + '\'');
        }
        if (!String.isBlank(endUserId)) {
            whereCriteria.add('End_User__c = \'' + String.escapeSingleQuotes(endUserId) + '\'');
        }
        if (!String.isBlank(depotId)) {
            whereCriteria.add('Depot__c = \'' + String.escapeSingleQuotes(depotId) + '\'');
        }
        if (startDate != null) {
            whereCriteria.add('Week_Start_Date__c >= ' + String.valueOf(startDate) );
        }
        if (endDate != null) {
            whereCriteria.add('Week_End_Date__c <= ' + String.valueOf(endDate)  );
        }
        if (driverIds != null && !driverIds.isEmpty()) {
            List<String> escapedIds = new List<String>();
            for(String d : driverIds) {
                escapedIds.add('\'' + String.escapeSingleQuotes(d) + '\'');
            }
            whereCriteria.add('Application__c IN (' + String.join(escapedIds, ',') + ')');
        }
                                                                    
        String objQuery =  'SELECT Id, Name, CreatedDate, DSP__c, Driver__c, End_User__c, Depot__c, Vehicle__c, Stand_By__c, Date__c, Application__c ' +
                           'FROM Rota_Assignment__c WHERE ' + String.join(whereCriteria, ' AND ') +
                           ' AND Stand_By__c = true ';//' LIMIT '+ pageSize +' OFFSET '+ offsetSize;                                                             
        resultList = Database.query(objQuery);

        return resultList;
		
                                                                                   
    }

    @AuraEnabled
    public static Map<String, Object> saveDriverStandBy(String rotaInputForm) {
        Map<String, Object> result = new Map<String, Object>();

        try {
            if (String.isBlank(rotaInputForm)) {
                result.put('error', 'Missing rota input payload.');
                return result;
            }

            Map<String, Object> data = (Map<String, Object>) JSON.deserializeUntyped(rotaInputForm);
            if (data == null || data.isEmpty()) {
                result.put('error', 'Invalid rota input JSON.');
                return result;
            }
            Rota_Assignment__c rota = new Rota_Assignment__c();

            Map<String, String> appAccountMap =  new Map<String, String>();
            if(data.containsKey('driverId')&& data.get('driverId')!= null){
                Id drvrId = (Id) data.get('driverId');
                List<Id> driverIds = new List<Id>{ drvrId };
                if (driverIds != null && !driverIds.isEmpty()) {
                    appAccountMap = getAccountIdFromAppId(driverIds);
                }
            }
            
            
            rota.Depot__c = data.containsKey('depot') && data.get('depot')!= null ? (String) data.get('depot') : null;
            rota.End_User__c = data.containsKey('endUser') && data.get('endUser') != null ? (String) data.get('endUser') : null;
            rota.Driver__c = data.containsKey('driverId') && data.get('driverId') != null
                                                ? appAccountMap.get((String) data.get('driverId'))
                                                : null;
            rota.Application__c = data.containsKey('driverId') && data.get('driverId') != null ? (String) data.get('driverId') : null;                                                
            rota.DSP__c   = data.containsKey('mainContractorId')&& data.get('mainContractorId')!= null ? (String) data.get('mainContractorId'): null;
            rota.Stand_By__c = data.containsKey('standby') && data.get('standby') != null ? (Boolean) data.get('standby') : false;
            rota.Status__c = 'Draft';
            if (data.containsKey('rotaDate') && data.get('rotaDate') != null) {
                rota.Date__c = Date.valueOf((String) data.get('rotaDate'));
            }
            if (data.containsKey('weekStartDate') && data.containsKey('weekEndDate') &&
                data.get('weekStartDate') != null && data.get('weekEndDate') != null) {
                
                rota.Week_Start_Date__c = convertToDate((String) data.get('weekStartDate'));
                rota.Week_End_Date__c   = convertToDate((String) data.get('weekEndDate'));
            } 
            insert rota;

            // Fetch back inserted/updated record
            Rota_Assignment__c savedRota = [
                SELECT Id, Name, Status__c 
                FROM Rota_Assignment__c 
                WHERE Id = :rota.Id 
                LIMIT 1
            ];

            result.put('rotaId', savedRota.Id);
            result.put('rotaName', savedRota.Name);
            result.put('status', savedRota.Status__c);
            return result;
        }
        catch (Exception e) {
            String errorMessage = 'Error while saving rota assignment: ' + e.getMessage();
            errorMessage += ' | Stack Trace: ' + e.getStackTraceString();
            result.put('error', errorMessage);
            return result;
        }
    }


    // Helper: convert dd/MM/yyyy → Date
    private static Date convertToDate(String input) {
        if (String.isBlank(input)) return null;
        List<String> parts = input.split('/');
        if (parts.size() == 3) {
            return Date.newInstance(
                Integer.valueOf(parts[2]), // yyyy
                Integer.valueOf(parts[1]), // MM
                Integer.valueOf(parts[0])  // dd
            );
        }
        return Date.valueOf(input); // fallback (yyyy-MM-dd)
    }

    private static Map<String, String> getAccountIdFromAppId(List<Id> applicationIdList){
        Map<String, String> resultMap = new Map<String, String>();
        if(!applicationIdList.isEmpty()){
            Set<Id> appIdSet = new Set<Id>(applicationIdList);
            for (Id appId : appIdSet) {
                List<Application__c> appList = [SELECT Id, Gconnect_Account__c FROM Application__c WHERE Id = :appId LIMIT 1];
                if(!appList.isEmpty()){
                    for (Application__c app : appList) {
                        resultMap.put(app.Id, app.Gconnect_Account__c);
                    }
                }
            }
        }
        return resultMap;
    }
 

     public static Time parseTime(String input) {
        if (String.isBlank(input)) {
            return null;
        }
        
        try {
            List<String> timeParts = input.split(':'); // ['22','45','00.000']
            
            Integer hour   = Integer.valueOf(timeParts[0]);
            Integer minute = Integer.valueOf(timeParts[1]);
            
            // Handle seconds + milliseconds
            List<String> secParts = timeParts[2].split('\\.');
            Integer second = Integer.valueOf(secParts[0]);
            Integer milli  = (secParts.size() > 1) ? Integer.valueOf(secParts[1]) : 0;
            
            return Time.newInstance(hour, minute, second, milli);
        } catch (Exception e) {
            return null;
        }
    }

    @AuraEnabled
    public static void deleteRotaAssignment(Id assignmentId) {
        if (assignmentId == null) return;
        delete new Rota_Assignment__c(Id = assignmentId);
    }

    @AuraEnabled
    public static Map<String, Object> confirmRotaAssignment(Id assignmentId) {

        Map<String, Object> result = new Map<String, Object>();

        result.put('error', false);
        result.put('message', 'SUCCESS');
        if (assignmentId == null) {
            result.put('error', true);
            result.put('message', 'Missing required parameter.');
            return result;
        }
        Rota_Assignment__c rotaRecord= [SELECT Id, Vehicle__c , Vehicle__r.Fleet_Status__c, End_Time__c from Rota_Assignment__c WHERE Id = :assignmentId LIMIT 1];
        if(rotaRecord != null){
            if(rotaRecord.Vehicle__c != null && rotaRecord.Vehicle__r.Fleet_Status__c != 'Available'){
                result.put('error', true);
                result.put('message', 'The vehicle assigned to this assignment is not available. \n Please check vehicle status before confirming.');
                return result;
            }
            // if(rotaRecord.End_Time__c == null){
            //     result.put('warning', true);
            //     result.put('message', 'The End Time for this assignment is not set. Please check and update it before confirming.');
            //     return result;
            // }
        }
        update new Rota_Assignment__c(Id = assignmentId, Status__c = 'Confirmed');
        result.put('message', 'Rota Assignment confirmed successfully.');
        return result;
    }

    @AuraEnabled
    public static Map<String, Object> confirmAssignmentsForDay(List<Id> driverApplicationIds, Date dateConfirm, String mainContractorId, String depotId) {
        Map<String, Object> result = new Map<String, Object>();
        try {

            if (dateConfirm == null || driverApplicationIds == null || driverApplicationIds.isEmpty()) {
                result.put('error', false);
                result.put('message', 'Missing required parameters.');
                return result;
            }

            List<Rota_Assignment__c> rotaAssignmentList = [
                SELECT Id, Status__c, Vehicle__c, End_Time__c, Application__c
                FROM Rota_Assignment__c
                WHERE Application__c IN :driverApplicationIds
                AND Date__c = :dateConfirm
                AND Status__c  = 'Planned'
                //AND Start_TIme__c != null
                //AND End_Time__c != null
            ];

           Map<Id, String> vehicleFleetMap = VehicleManageController.getVehicleFleetStatus(mainContractorId, depotId);

            if (rotaAssignmentList.isEmpty()) {
                result.put('warning', true);
                result.put('message', 'No assignments found to confirm.');
                
                return result;
            }

            for (Rota_Assignment__c raRec : rotaAssignmentList) {
                // if (raRec.End_Time__c == null) {
                //     result.put('warning', true);
                //     result.put('message', 'Some assignments are missing End Time. Please update them before confirming.');
                    
                //     return result;
                // }
                if (raRec.Vehicle__c != null && vehicleFleetMap.containsKey(raRec.Vehicle__c) && vehicleFleetMap.get(raRec.Vehicle__c) != 'Available') {
                    result.put('error', true);
                    result.put('message', 'The vehicle assigned to some assignments is not available. Please check vehicle status before confirming.');
                    
                    return result;
                }
                raRec.Status__c = 'Confirmed';
            }

            if (!rotaAssignmentList.isEmpty()) {
                update rotaAssignmentList;
            }

            // Build return structure with Id, Status, and Date
            List<Map<String, Object>> updatedRecords = new List<Map<String, Object>>();
            for (Rota_Assignment__c raRec : [SELECT Id, Status__c, Vehicle__c, End_Time__c, Application__c, Vehicle__r.Fleet_Status__c FROM Rota_Assignment__c
                                                WHERE Application__c IN :driverApplicationIds AND Date__c = :dateConfirm])
            {
                updatedRecords.add(new Map<String, Object>{
                    'Id' => raRec.Id,
                    'Status' => raRec.Status__c, 
                    'driverId' => raRec.Application__c,
                    'VehicleFleetStatus' => raRec.Vehicle__r != null ? raRec.Vehicle__r.Fleet_Status__c : 'Available'
                });
            }
            
            result.put('success', true);
            result.put('message', 'Assignments confirmed successfully.');
            result.put('updatedRecords', updatedRecords);

        } catch (Exception ex) {
            result.put('error', false);
            result.put('message', 'An unexpected error occurred: ' + ex.getMessage());
            
        }

        return result;
    }

    @AuraEnabled
    public static Map<String, Object> confirmWeekForDriver(Id driverApplicationId, Date startDate, Date endDate, String mainContractorId, String depotId) {

        Map<String, Object> result = new Map<String, Object>();
        try {
            if (driverApplicationId == null) {
                result.put('error', false);
                result.put('message', 'Missing required parameters.');
                return result;
            }

            List<Rota_Assignment__c> assignments = [
                SELECT Id, Status__c, Vehicle__c, End_Time__c, Application__c, Date__C
                FROM Rota_Assignment__c
                WHERE Application__c = :driverApplicationId
                AND Date__c   >= :startDate
                AND Date__c   <= :endDate
                AND Status__c = 'Planned'
            ];

            Map<Id, String> vehicleFleetMap = VehicleManageController.getVehicleFleetStatus(mainContractorId, depotId);

            if (assignments.isEmpty()) {
                result.put('warning', true);
                result.put('message', 'No assignments found to confirm.');
                return result;
            }

            for (Rota_Assignment__c raRec : assignments) {

                // if (raRec.End_Time__c == null) {
                //     result.put('warning', true);
                //     result.put('message', 'Some assignments are missing End Time. \n Please update them before confirming.');
                //     result.put('ids', new List<Id>());
                //     return result;
                // }
                if (raRec.Vehicle__c != null && vehicleFleetMap.containsKey(raRec.Vehicle__c) && vehicleFleetMap.get(raRec.Vehicle__c) != 'Available') {
                    result.put('error', true);
                    result.put('message', 'The vehicle assigned to some assignments is not available. \n Please check vehicle status before confirming.');
                    result.put('ids', new List<Id>());
                    return result;
                }

                raRec.Status__c = 'Confirmed';
            }
            update assignments;


            // Build list of Id and Status pairs
            List<Map<String, String>> updatedRecords = new List<Map<String, String>>();
            for (Rota_Assignment__c raRec : [SELECT Id, Status__c, Vehicle__c, End_Time__c, Application__c, Date__C, Vehicle__r.Fleet_Status__c 
                                                FROM Rota_Assignment__c 
                                            WHERE Application__c = :driverApplicationId 
                                            AND Date__c   >= :startDate AND Date__c   <= :endDate]) {
                updatedRecords.add(new Map<String, String>{
                    'Id' => raRec.Id,
                    'Status' => raRec.Status__c, 
                    'Date' => String.valueOf(raRec.Date__c),
                    'VehicleFleetStatus' => raRec.Vehicle__r != null ? raRec.Vehicle__r.Fleet_Status__c : 'Available'
                });
            }

            result.put('success', true);
            result.put('message', 'Assignments confirmed successfully.');
            result.put('updatedRecords', updatedRecords);

        } catch (Exception error) {
            result.put('success', false);
            result.put('message', 'Error confirming assignments: ' + error.getMessage());
        }
        return result;
    }

    
    @AuraEnabled
    public static Map<String, Object> savePaymentAdjustment(String adjustmentJson) {
        Map<String, Object> result = new Map<String, Object>();
        try {
            if (String.isBlank(adjustmentJson)) {
                result.put('error', 'Adjustment data is mandatory.');
                return result;
            }

            Map<String, Object> adjDetails = (Map<String, Object>) JSON.deserializeUntyped(adjustmentJson);

            Id recordId = (Id) adjDetails.get('recordId'); 
            Id applicationId = (Id) adjDetails.get('driverId'); 
            Id mainContractorId = (Id) adjDetails.get('contractorId');
            Id endUserId = (Id) adjDetails.get('endUserId');
            Id depotId = (Id) adjDetails.get('depotId');

            Date startDate = adjDetails.containsKey('weekStart') && adjDetails.get('weekStart') != null 
                ? Date.valueOf((String) adjDetails.get('weekStart')) 
                : null;
            Date endDate = adjDetails.containsKey('weekEnd') && adjDetails.get('weekEnd') != null 
                ? Date.valueOf((String) adjDetails.get('weekEnd')) 
                : null;

            String typeValue = (String) adjDetails.get('typeValue');
            String productValue = (Id) adjDetails.get('productValue');
            Decimal amount = adjDetails.containsKey('amount') && adjDetails.get('amount') != null
                ? Decimal.valueOf(String.valueOf(adjDetails.get('amount')))
                : null;
            String notes = (String) adjDetails.get('notes');

            // Validation
            if (applicationId == null || mainContractorId == null || endUserId == null || depotId == null
                || startDate == null || endDate == null || String.isBlank(typeValue)
                || String.isBlank(productValue) || amount == null || amount < 0) {
                result.put('error', 'Required fields are missing or invalid.');
                return result;
            }

            // Get driver account
            Application__c app = [SELECT Id, Gconnect_Account__c FROM Application__c WHERE Id = :applicationId LIMIT 1];
            if (app.Gconnect_Account__c == null) {
                result.put('error', 'Selected Application has no related Gconnect Account.');
                return result;
            }

            ROTA_Payment_Adjustment__c adj;
            if (recordId != null) {
                //  Edit mode
                adj = [SELECT Id,Name,Driver__c, Main_Contractor__c, Start_Date__c, End_Date__c,
                            Amount__c, Notes__c, Depot__c, End_User__c, Product__c, Type__c, Product__r.Name
                    FROM ROTA_Payment_Adjustment__c
                    WHERE Id = :recordId
                    LIMIT 1];

                adj.Product__c = productValue;
                adj.Amount__c = amount;
                adj.Notes__c = notes;
                adj.Start_Date__c = startDate;
                adj.End_Date__c = endDate;
                adj.Depot__c = depotId;
                adj.End_User__c = endUserId;
            } else {
                //  New insert
                adj = new ROTA_Payment_Adjustment__c(
                    Driver__c = app.Gconnect_Account__c,
                    Main_Contractor__c = mainContractorId,
                    Start_Date__c = startDate,
                    End_Date__c = endDate,
                    Product__c = productValue,
                    Amount__c = amount,
                    Notes__c = notes,
                    Depot__c = depotId,
                    End_User__c = endUserId,
                    Application__c = applicationId,
                    Type__c = typeValue
                );
            }

            upsert adj; // insert or update automatically based on Id

            result.put('recordId', adj.Id);
            result.put('recordName', adj.Name);
            result.put('message', 'Adjustment saved successfully.');
            return result;

        } catch (Exception e) {
            result.put('error', 'Error while saving Adjustment: ' + e.getMessage());
            return result;
        }
    }

    @AuraEnabled
    public static Map<String, Object> deletePaymentAdjustment(Id recordId) {
        Map<String, Object> result = new Map<String, Object>();
        try {
            if (recordId == null) {
                result.put('error', 'Record Id is required for deletion.');
                return result;
            }
            delete [SELECT Id FROM ROTA_Payment_Adjustment__c WHERE Id = :recordId LIMIT 1];
            result.put('message', 'Record deleted successfully.');
            return result;
        } catch (Exception e) {
            result.put('error', 'Error while deleting record: ' + e.getMessage());
            return result;
        }
    }



    @AuraEnabled(cacheable=true)
    public static Map<String, List<String>> getDependentPicklistValues(
        String sObjectName,
        String controllingField,
        String dependentField
    ) {
        Map<String, List<String>> result = new Map<String, List<String>>();

        // Get describe info
        Schema.SObjectType objType = Schema.getGlobalDescribe().get(sObjectName);
        Map<String, Schema.SObjectField> fieldsMap = objType.getDescribe().fields.getMap();

        Schema.DescribeFieldResult ctrlDescribe = fieldsMap.get(controllingField).getDescribe();
        Schema.DescribeFieldResult depDescribe  = fieldsMap.get(dependentField).getDescribe();

        List<Schema.PicklistEntry> ctrlEntries = ctrlDescribe.getPicklistValues();
        List<Schema.PicklistEntry> depEntries  = depDescribe.getPicklistValues();

        // Base64 characters used by Salesforce
        String base64map = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

        // Loop through dependent picklist values
        for (Schema.PicklistEntry depEntry : depEntries) {
            if (!depEntry.isActive()) continue;

            // Extract "validFor" bitset from entry JSON
            Map<String, Object> depEntryMap =
                (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(depEntry));
            String validForStr = String.valueOf(depEntryMap.get('validFor'));
            List<String> base64chars = validForStr.split('');

            // Now check each controlling value
            for (Integer index = 0; index < ctrlEntries.size(); index++) {
                Schema.PicklistEntry ctrlEntry = ctrlEntries[index];
                if (!ctrlEntry.isActive()) continue;

                String ctrlValue = ctrlEntry.getLabel();
                Integer bitIndex = index / 6;
                Integer bitShift = 5 - Math.mod(index, 6);

                if ((base64map.indexOf(base64chars[bitIndex]) & (1 << bitShift)) != 0) {
                    if (!result.containsKey(ctrlValue)) {
                        result.put(ctrlValue, new List<String>());
                    }
                    result.get(ctrlValue).add(depEntry.getLabel());
                }
            }
        }

        return result;
    }

    @AuraEnabled
    public static Map<Id, String> getProductList(String paymentType, String mainContractorId) {
        Map<Id, String> result = new Map<Id, String>();
        if (String.isBlank(paymentType)) return result;
        List<Rota_Product_Config__c> prodList = new List<Rota_Product_Config__c>();
        if(paymentType.trim() == 'Additional Payment'){
            prodList = [SELECT Product__c, Product__r.Name FROM Rota_Product_Config__c
                           WHERE Additional_Payment__c =  true 
                           AND Main_Contractor__c = :mainContractorId
                           ORDER BY Product__r.Name];
        }else{
            prodList = [SELECT Product__c, Product__r.Name FROM Rota_Product_Config__c
                           WHERE Additional_Deduction__c =  true 
                           AND Main_Contractor__c = :mainContractorId
                           ORDER BY Product__r.Name];
        }
        if(!prodList.isEmpty()){
            for(Rota_Product_Config__c prod : prodList){
                result.put(prod.Product__c, prod.Product__r.Name);
            }
        }
        return result;
    }

    @AuraEnabled
    public static Map<String, Object> sendWeeklyRotaReportCsv(
        Id mainContractorId,
        String weekStartIso,
        String weekEndIso,
        String csv,
        String fileName
    ) {
        Map<String, Object> result = new Map<String, Object>{
            'contacts' => 0,
            'messagesSent' => 0,
            'recipients' => new List<String>(),
            'usedOrgWideEmail' => false
        };

        if (mainContractorId == null) {
            throw new AuraHandledException('Main Contractor Id is required.');
        }
        if (String.isBlank(csv)) {
            throw new AuraHandledException('CSV content is empty.');
        }
        if (String.isBlank(fileName)) {
            fileName = 'Weekly_ROTA.csv';
        }

        // Collect recipients (skip blanks; you can add HasOptedOutOfEmail=false if desired)
        List<Contact> cons = [
            SELECT Email
            FROM Contact
            WHERE AccountId = :mainContractorId
            AND Email != null
        ];
        Set<String> emails = new Set<String>();
        for (Contact c : cons) {
            emails.add(c.Email.trim().toLowerCase());
        }
        if (emails.isEmpty()) {
            throw new AuraHandledException('No contacts with emailable addresses found for this Account.');
        }
        result.put('contacts', cons.size());
        result.put('recipients', new List<String>(emails));

        // Subject/Body + attachment
        String subject = 'Weekly ROTA report from ' + weekStartIso + ' to ' + weekEndIso;
        String body = 'Please find attached the Weekly ROTA (' + weekStartIso + ' - ' + weekEndIso + ').';
        Blob csvBlob = Blob.valueOf(csv);

        Messaging.EmailFileAttachment att = new Messaging.EmailFileAttachment();
        att.setFileName(fileName);
        att.setBody(csvBlob);
        att.setContentType('text/csv');

        // Try to use an Org-Wide Email Address if one exists (recommended for Communities)
        Id oweaId;
        List<OrgWideEmailAddress> owes = [
            SELECT Id
            FROM OrgWideEmailAddress
            WHERE Address != null
            LIMIT 1
        ];
        if (!owes.isEmpty()) {
            oweaId = owes[0].Id;
            result.put('usedOrgWideEmail', true);
        }

        // Chunk recipients to stay clear of per-message caps
        final Integer BATCH = 90;
        List<String> buffer = new List<String>();
        Integer messages = 0;

        for (String addr : emails) {
            buffer.add(addr);
            if (buffer.size() == BATCH) {
                sendOne(subject, body, att, oweaId, buffer);
                messages++;
                buffer.clear();
            }
        }
        if (!buffer.isEmpty()) {
            sendOne(subject, body, att, oweaId, buffer);
            messages++;
        }
        result.put('messagesSent', messages);
        return result;
    }

    private static void sendOne(String subject, String body,
                                Messaging.EmailFileAttachment att,
                                Id oweaId,
                                List<String> toAddrs) {

        Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
        msg.setToAddresses(toAddrs);
        msg.setSubject(subject);
        msg.setPlainTextBody(body);
        msg.setFileAttachments(new Messaging.EmailFileAttachment[] { att });
        msg.setSaveAsActivity(false);
        if (oweaId != null) {
            msg.setOrgWideEmailAddressId(oweaId);
        }
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { msg }, false);
    }

    @AuraEnabled(cacheable=false)
    public static List<ROTA_Payment_Adjustment__c> getPaymentsForDrivers(
        Id mainContractorId,
        Id depotId,
        Id endUserId,
        Date startDate,
        Date endDate,
        List<Id> driverIds
    ) {
        if (driverIds == null || driverIds.isEmpty()) return new List<ROTA_Payment_Adjustment__c>();

        return [
            SELECT Id, Name, End_User__c, Depot__c, Main_Contractor__c, Driver__c, Start_Date__c, Notes__c,
                    End_Date__c, Amount__c, Paid__c, Application__c, Product__c, Type__c, Product__r.Name
            FROM ROTA_Payment_Adjustment__c
            WHERE Main_Contractor__c = :mainContractorId
              AND Depot__c = :depotId
              AND End_User__c = :endUserId
              AND Start_Date__c = :startDate
              AND End_Date__c = :endDate
              AND Application__c IN :driverIds
        ];
    }

    // @AuraEnabled
    // public static Map<String, Object> validateAdjustment(
    //     Decimal amount,
    //     String typeValue,
    //     Id driverId,
    //     Date weekStart,
    //     Date weekEnd,
    //     Id endUserId,
    //     Id depotId,
    //     Id contractorId
    // ) {
    //     Map<String, Object> response = new Map<String, Object>();
    //     response.put('isValid', true);
    //     response.put('message', '');

    //     try {
    //         //  Step 1: Query Application__c to get Gconnect Account ID
    //         Application__c appRecord = [
    //             SELECT Id, Gconnect_Account__c
    //             FROM Application__c
    //             WHERE Id = :driverId
    //             LIMIT 1
    //         ];

    //         Id gconnectAccountId = appRecord.Gconnect_Account__c;
    //         System.debug(' Gconnect Account Id: ' + gconnectAccountId);

    //         //  Step 2: Get rota calculation JSON
    //         String rotaJson = RotaPaySheetController.getRotaAssignments(weekStart, weekEnd, endUserId, depotId, contractorId);
    //         List<Object> rotaList = (List<Object>) JSON.deserializeUntyped(rotaJson);

    //         Decimal rotaGross = 0;
    //         Decimal additionalPayment = 0;
    //         Decimal additionalDeduction = 0;
    //         Decimal vanRate = 0;

    //         //  Step 3: Find matching driver in rota list by comparing Gconnect_Account__c
    //         for (Object obj : rotaList) {
    //             Map<String, Object> record = (Map<String, Object>) obj;

    //             String rotaDriverId = String.valueOf(record.get('driverId')).trim();
    //             String gconnectIdStr = String.valueOf(gconnectAccountId).trim();

    //             System.debug(' Comparing rotaDriverId: ' + rotaDriverId + ' WITH Gconnect_Account__c: ' + gconnectIdStr);

    //             if (rotaDriverId.equals(gconnectIdStr)) {
    //                 System.debug(' Match found! Record: ' + JSON.serialize(record));
    //                 rotaGross = (Decimal)record.get('gross');
    //                 additionalPayment = (Decimal)record.get('additionalPayment');
    //                 additionalDeduction = (Decimal)record.get('additionalDeduction');
    //                 vanRate = (Decimal)record.get('vanRate');
    //                 break;
    //             }
    //         }

    //         //  Step 4: Perform your calculation
    //         Decimal totalBefore = (rotaGross + additionalPayment ) - (additionalDeduction + vanRate);
    //         System.debug(' totalBefore: ' + totalBefore);

    //         // Optional validation logic example
    //         if (amount > totalBefore) {
    //             response.put('isValid', false);
    //             response.put('message', 'Entered amount exceeds the total available deduction balance.');
    //         }

    //     } catch (Exception e) {
    //         response.put('isValid', false);
    //         response.put('message', 'Error during validation: ' + e.getMessage());
    //         System.debug(' Exception in validateAdjustment: ' + e);
    //     }

    //     return response;
    // }

    @AuraEnabled
    public static Map<String, Object> validateAdjustment(
        Decimal amount,
        String typeValue,
        Id driverId,
        Date weekStart,
        Date weekEnd,
        Id endUserId,
        Id depotId,
        Id contractorId,
        Id adjustmentRecordId // pass this when editing an existing adjustment
    ) {
        Map<String, Object> response = new Map<String, Object>();
        response.put('isValid', true);
        response.put('message', '');

        try {
            // Get Gconnect_Account__c (if your driverId is actually an Application Id that stores Gconnect_Account__c)
            Id gconnectAccountId = null;
            try {
                Application__c appRecord = [
                    SELECT Id, Gconnect_Account__c
                    FROM Application__c
                    WHERE Id = :driverId
                    LIMIT 1
                ];
                gconnectAccountId = appRecord.Gconnect_Account__c;
            } catch (Exception ex) {
                // If no application record or query fails, just log and continue — we keep comparing using driverId string.
                System.debug('Could not query Application for driverId: ' + driverId + ' : ' + ex.getMessage());
            }

            // Get rota calculation
            String rotaJson = RotaPaySheetController.getRotaAssignments(weekStart, weekEnd, endUserId, depotId, contractorId);
            List<Object> rotaList = (List<Object>) JSON.deserializeUntyped(rotaJson);

            // Decimal rotaGross = 0;
            // Decimal additionalPayment = 0;
            // Decimal additionalDeduction = 0;
            // Decimal vanRate = 0;

            // // find matching driver row in rotaList
            // for (Object obj : rotaList) {
            //     Map<String, Object> record = (Map<String, Object>) obj;
            //     String rotaDriverId = (String) record.get('driverId');

            //     // compare both possibilities: rotaDriverId vs driverId OR vs gconnectAccountId (if present)
            //     if ( (rotaDriverId != null && String.valueOf(rotaDriverId) == String.valueOf(driverId))
            //         || (gconnectAccountId != null && rotaDriverId != null && String.valueOf(rotaDriverId) == String.valueOf(gconnectAccountId)) ) {

            //         System.debug(' Match found! Record: ' + JSON.serialize(record));
            //         // safe cast: JSON deserialize returns Number for decimals sometimes as Double; convert via Decimal.valueOf(String)
            //         Object grossObj = record.get('gross');
            //         Object addPayObj = record.get('additionalPayment');
            //         Object addDedObj = record.get('additionalDeduction');
            //         Object vanRateObj = record.get('vanRate');

            //         rotaGross = grossObj == null ? 0 : Decimal.valueOf(String.valueOf(grossObj));
            //         additionalPayment = addPayObj == null ? 0 : Decimal.valueOf(String.valueOf(addPayObj));
            //         additionalDeduction = addDedObj == null ? 0 : Decimal.valueOf(String.valueOf(addDedObj));
            //         vanRate = vanRateObj == null ? 0 : Decimal.valueOf(String.valueOf(vanRateObj));
            //         break;
            //     }
            // }
            Decimal rotaGross = 0;
            Decimal additionalPayment = 0;
            Decimal additionalDeduction = 0;
            Decimal vanRate = 0;
            Boolean addPaymentTaken = false;
            Boolean addDeductionTaken = false;
            Boolean vanRateTaken = false;

            for (Object obj : rotaList) {
                Map<String, Object> record = (Map<String, Object>) obj;
                String rotaDriverId = (String) record.get('driverId');

                if ((rotaDriverId != null && String.valueOf(rotaDriverId) == String.valueOf(driverId))
                    || (gconnectAccountId != null && rotaDriverId != null && String.valueOf(rotaDriverId) == String.valueOf(gconnectAccountId))) {

                    // Always add gross
                    rotaGross += Decimal.valueOf(String.valueOf(record.get('gross')));

                    // Take additional payment only once
                    if (!addPaymentTaken && record.get('additionalPayment') != null) {
                        additionalPayment = Decimal.valueOf(String.valueOf(record.get('additionalPayment')));
                        addPaymentTaken = true;
                    }

                    // Take additional deduction only once
                    if (!addDeductionTaken && record.get('additionalDeduction') != null) {
                        additionalDeduction = Decimal.valueOf(String.valueOf(record.get('additionalDeduction')));
                        addDeductionTaken = true;
                    }

                    // Take van rate only once
                    if (!vanRateTaken && record.get('vanRate') != null) {
                        vanRate = Decimal.valueOf(String.valueOf(record.get('vanRate')));
                        vanRateTaken = true;
                    }
                }
            }


            System.debug(' Values from rota: gross=' + rotaGross + ' addPay=' + additionalPayment +
                        ' addDed=' + additionalDeduction + ' vanRate=' + vanRate);

            // If editing an existing adjustment we must exclude its current amount from additionalDeduction
            Decimal oldAdjAmount = 0;
            if (adjustmentRecordId != null) {
                try {
                    // Use your real adjustment object API name here. I used ROTA_Payment_Adjustment__c based on your examples.
                    ROTA_Payment_Adjustment__c oldAdj = [
                        SELECT Id, Amount__c, Type__c
                        FROM ROTA_Payment_Adjustment__c
                        WHERE Id = :adjustmentRecordId
                        LIMIT 1
                    ];
                    if (oldAdj != null && oldAdj.Amount__c != null) {
                        oldAdjAmount = oldAdj.Amount__c;
                        System.debug(' existing adjustment amount (oldAdjAmount) = ' + oldAdjAmount);
                    }
                } catch (Exception ex) {
                    // if can't fetch old record, proceed but log it
                    System.debug(' Could not fetch existing adjustment: ' + ex.getMessage());
                    oldAdjAmount = 0;
                }
            }

            // If we are editing a deduction record, we need to subtract the existing adjustment amount from the
            // additionalDeduction total because that value already exists in DB.
            // adjustedAdditionalDeduction = total additional deductions in DB MINUS the existing adjustment amount (if editing)
            Decimal adjustedAdditionalDeduction = additionalDeduction;
            if (adjustmentRecordId != null && oldAdjAmount != null) {
                adjustedAdditionalDeduction = additionalDeduction - oldAdjAmount;
                if (adjustedAdditionalDeduction < 0) adjustedAdditionalDeduction = 0; // defensive
                System.debug('🔧 adjustedAdditionalDeduction (after removing oldAdjAmount) = ' + adjustedAdditionalDeduction);
            }

            // Compute available balance: (rotaGross + additionalPayment) - (adjustedAdditionalDeduction + vanRate)
            Decimal totalBefore = (rotaGross + additionalPayment) - (adjustedAdditionalDeduction + vanRate);
            // Round or scale to 2 decimals for message clarity
            totalBefore = totalBefore.setScale(2, RoundingMode.HALF_UP);
            System.debug(' totalBefore (available balance) = ' + totalBefore);

            // Validation: only for Additional Deduction type
            if (typeValue == 'Additional Deduction') {
                // if amount > totalBefore => invalid
                if (amount > totalBefore) {
                    response.put('isValid', false);
                    response.put('message', 'Deduction cannot exceed available balance (' + String.valueOf(totalBefore) + ').');
                } else {
                    response.put('isValid', true);
                    response.put('message', '');
                }
            } else {
                // For payments or other types, default allow (adjust as needed)
                response.put('isValid', true);
                response.put('message', '');
            }

        } catch (Exception e) {
            System.debug(' Error in validateAdjustment: ' + e);
            response.put('isValid', false);
            response.put('message', 'Unexpected error: ' + e.getMessage());
        }

        return response;
    }

}