public class UserTriggerHandler {
    public static void shareAccountsWithContractor(List<User> userList, Map<Id,User> oldMap){
        Map<Id, List<Id>> mainContractorWiseUsers = new Map<Id, List<Id>>();
        for(User userRec : userList){
            if(userRec.AccountId != null && (oldMap == null || oldMap.get(userRec.Id).AccountId != userRec.AccountId)){
                if(!mainContractorWiseUsers.containsKey(userRec.AccountId)) {
                    mainContractorWiseUsers.put(userRec.AccountId, new List<Id>());
                }
                mainContractorWiseUsers.get(userRec.AccountId).add(userRec.Id);
            }
        }
        if(mainContractorWiseUsers.size() == 0) return;
    }
}