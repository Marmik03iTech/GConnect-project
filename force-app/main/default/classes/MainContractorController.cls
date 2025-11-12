public without sharing class MainContractorController 
{
    @AuraEnabled
    public static String getMCandSCDetails(String contactId)
    {
        if(String.isNotBlank(contactId) && String.isNotEmpty(contactId))
        {    
            List<Contact> contactList = [Select Id,accountId from Contact where Id =: contactId limit 1];
            if(contactList.size() > 0)
            {
                List<Account> scAccountList = [Select Id,name,Main_Contractor__c,Main_Contractor__r.DSP_Logo__c,SC_Status__c from Account where Main_Contractor__c =:contactList[0].accountId];
                if(scAccountList.size() > 0)
                {
                    return JSON.Serialize(scAccountList);
                } 
            }
        }      
        return null;
    }
    
    @AuraEnabled
    public static String getMCLogoDetail(String contactId)
    {
        if(String.isNotBlank(contactId) && String.isNotEmpty(contactId))
        {    
            List<Contact> contactList = [Select Id,accountId from Contact where Id =: contactId limit 1];
            if(contactList.size() > 0)
            {
                List<Company_Information__c> scCompanyInfoList = [Select Id,DSP_Logo__c from Company_Information__c where Main_Contractor__c =:contactList[0].accountId];
                if(scCompanyInfoList.size() > 0)
                {
                    return JSON.Serialize(scCompanyInfoList);
                } 
            }
        }      
        return null;
    }
    
    @AuraEnabled
    public static String getMCDepotDetails(String contactId)
    {
        List<depots> depotsList = new List<depots>();
        if(String.isNotBlank(contactId) && String.isNotEmpty(contactId))
        {    
            List<Contact> contactList = [Select Id,AccountId from Contact where Id =: contactId limit 1];
            if(!contactList.isEmpty()){
                
        	List<aed0n7__Analysis_1__c> depotList= [SELECT Id,Name, aed0n7__Account__c, aed0n7__Company__c, aed0n7__Description__c,aed0n7__Display_Label_UI__c, 
                                                 Main_Contractor__c FROM aed0n7__Analysis_1__c where Main_Contractor__c =:contactList[0].AccountId];
            
            System.debug('depotList________'+depotList);
            
            if(depotList.size() > 0)
            {
                for(aed0n7__Analysis_1__c analysis : depotList){
                    depots newDepot = new depots();
                    newDepot.label = analysis.Name;
                    newDepot.value = analysis.Id;
                    depotsList.add(newDepot);
                }
                  	    
            }
         }
        }
        return JSON.serialize(depotsList);
    }
    
    @AuraEnabled
    public static String getMCDeplortWiseCount(String contactId)
    {
        List<DepotInfoWrapper> listDepotInfo = new List<DepotInfoWrapper>();
        
        if (String.isNotBlank(contactId)) {
            List<Contact> contactList = [SELECT Id, AccountId FROM Contact WHERE Id = :contactId LIMIT 1];
            
            if (!contactList.isEmpty()) {
                String loggedInUserId = contactList[0].AccountId;
                
                // Query to get the counts grouped by depot name
                List<AggregateResult> allAccountsByDepot = [SELECT COUNT(Id), SC_Depot__r.Name DeportName FROM Account WHERE Main_Contractor__c = :loggedInUserId AND RecordType.DeveloperName = 'Client' GROUP BY SC_Depot__r.Name];
                List<AggregateResult> engagedAccountsByDepot = [SELECT COUNT(Id), SC_Depot__r.Name DeportName FROM Account WHERE Main_Contractor__c = :loggedInUserId AND RecordType.DeveloperName = 'Client' AND SC_Status__c = 'Engaged' GROUP BY SC_Depot__r.Name];
                
                Map<String, Integer> allAccountsCountByDepotMap = new Map<String, Integer>();
                Map<String, Integer> engagedAccountsCountByDepotMap = new Map<String, Integer>();
                
                for (AggregateResult result : engagedAccountsByDepot) {
                    engagedAccountsCountByDepotMap.put(String.valueOf(result.get('DeportName')), Integer.valueOf(result.get('expr0')));
                    System.debug('resultSCDEPOENg'+result.get('DeportName'));
                }
                
                for (AggregateResult result : allAccountsByDepot) {
                    allAccountsCountByDepotMap.put(String.valueOf(result.get('DeportName')), Integer.valueOf(result.get('expr0')));
                }
                List<aed0n7__Analysis_1__c> depotRecords = [SELECT Id, Name FROM aed0n7__Analysis_1__c WHERE Main_Contractor__c = :loggedInUserId];
                for (aed0n7__Analysis_1__c analysis : depotRecords) {
                    DepotInfoWrapper depotInfo = new DepotInfoWrapper();
                    depotInfo.Name =analysis.Name;
                    if(allAccountsCountByDepotMap.containsKey(analysis.Name)){
                         depotInfo.totalContractor =allAccountsCountByDepotMap.get(analysis.Name);
                    }
                    if(allAccountsCountByDepotMap.containsKey(analysis.Name)){
                         depotInfo.engagedContractor =engagedAccountsCountByDepotMap.get(analysis.Name);
                    }
                    listDepotInfo.add(depotInfo);
                }
            }
        }
        
        return JSON.serialize(listDepotInfo);
    }
    
    @AuraEnabled
    public static String getEndUserMCDepotDetails(String contactId)
    {
        List<aed0n7__Analysis_1__c> depotList = new List<aed0n7__Analysis_1__c>();
        if(String.isNotBlank(contactId) && String.isNotEmpty(contactId))
        {    
            List<Contact> contactList = [Select Id,AccountId from Contact where Id =: contactId limit 1];
            if(!contactList.isEmpty()){
                
        	 depotList= [SELECT Id,Name, aed0n7__Account__c, aed0n7__Company__c, aed0n7__Description__c,aed0n7__Display_Label_UI__c, 
                                                 Main_Contractor__c,End_User_Account__c,End_User_Account__r.Name FROM aed0n7__Analysis_1__c where Main_Contractor__c =:contactList[0].AccountId];
            
            System.debug('depotList________'+depotList);
            
         }
        }
        return JSON.serialize(depotList);
    }

    
    @AuraEnabled
    public static boolean createSubContractor(String SCDetails)
    {
        boolean result;
        try
        {
            String clinetRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Client').getRecordTypeId();
            Map<String,object> SCDetailsMap = (Map<String,object>) System.JSON.DeserializeUntyped(SCDetails);   
            String MCaccountId = [Select Id,AccountId from contact where Id =: String.Valueof(SCDetailsMap.get('contactId')) limit 1].AccountId;
            
            Account createSC = new Account();
            createSC.RecordTypeId = clinetRecordTypeID;
            createSC.Main_Contractor__c = MCaccountId;
            createSC.First_Name__c = String.Valueof(SCDetailsMap.get('firstName'));
            createSC.Last_Name__c = String.Valueof(SCDetailsMap.get('lastName'));
            createSC.name = String.Valueof(SCDetailsMap.get('firstName')) +' '+ String.Valueof(SCDetailsMap.get('lastName'));
            createSC.Email__c = String.Valueof(SCDetailsMap.get('email'));
            createSC.phone = String.Valueof(SCDetailsMap.get('phone'));
            createSC.SC_depot__c = String.Valueof(SCDetailsMap.get('selectedDepot'));
            createSC.Preffered_Language__c = String.Valueof(SCDetailsMap.get('preferredLanguage'));
            createSC.End_User__c = String.Valueof(SCDetailsMap.get('SelectEndUser'));
            if(SCDetailsMap.containsKey('role')){
                createSC.Role__c = String.valueOf(SCDetailsMap.get('role'));
            }
            
            if (SCDetailsMap.containsKey('existingDriver')) {
                createSC.Is_Existing_Driver__c = Boolean.Valueof(SCDetailsMap.get('existingDriver')); 
            } else {
                createSC.Is_Existing_Driver__c = false;
            }
            
            Insert createSC;
            result = true;
            
        }
        catch(Exception e){
            System.debug('message@'+e.getLineNumber());
            result = false;
        }
        return result;   
    }
    
    public class depots{
        public String label{get; set;}
        public String value{get; set;}   
    }

    
    
    // Wrapper class to hold the depot details and counts
    
    
    public class DepotInfoWrapper {
        @AuraEnabled public String Name { get; set; }
        @AuraEnabled public Integer totalContractor{ get; set; }
        @AuraEnabled public Integer engagedContractor { get; set; }
        
        DepotInfoWrapper(){
            totalContractor=0;
            engagedContractor=0;
        }
    }
   
}