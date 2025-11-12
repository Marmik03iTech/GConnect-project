public class SendDocuSignEnvelope implements Queueable{
    private List<Id> appIds;

    public SendDocuSignEnvelope(List<Id> appIds) {
        this.appIds = appIds;
    }

    public void execute(QueueableContext context) {
        List<String> mainContractorIds = new List<String>();
        List<String> endUserIds = new List<String>();
        List<Account> listAccount = [SELECT Id,Name,Email__c,Main_Contractor__c,End_User__c FROM Account WHERE Id IN :appIds AND SC_Status__c = 'Contracts Pending'];
		
         for(Account acc : listAccount){
            if(acc.Main_Contractor__c != null && acc.End_User__c != null){
                mainContractorIds.add(acc.Main_Contractor__c);
                endUserIds.add(acc.End_User__c);
            }
        }
        Map<String,String> contractorEnduserWiseDocumentLink =  new Map<String,String>();
        for(MainContractorEndUserAssociation__c mainContractorEndUser : [SELECT Id,End_User__c,Main_Contractor__c,Docusign_Template_Id__c FROM MainContractorEndUserAssociation__c 
                                                                         WHERE Main_Contractor__c = :mainContractorIds AND End_User__c = :endUserIds]){
            contractorEnduserWiseDocumentLink.put(mainContractorEndUser.Main_Contractor__c+'_'+mainContractorEndUser.End_User__c,mainContractorEndUser.Docusign_Template_Id__c);
        }
        for(Account acc : listAccount){
            if(contractorEnduserWiseDocumentLink.containsKey(acc.Main_Contractor__c+'_'+acc.End_User__c)){
               // SendEnvelopeFromBatch.sendEnvelope(acc.Id,acc.Name,acc.Email__c,contractorEnduserWiseDocumentLink.get(acc.Main_Contractor__c+'_'+acc.End_User__c));
               // 
               
            
            // Create an empty envelope
            dfsle.Envelope myEnvelope = dfsle.EnvelopeService.getEmptyEnvelope
                (new dfsle.Entity(acc.Id));
            
            // Setup recipient data
            dfsle.Recipient myRecipient = dfsle.Recipient.fromSource
                (acc.Name, acc.Email__c, null, 'Client', new dfsle.Entity(acc.Id));
            
            
            // Add Recipient to the Envelope
            myEnvelope = myEnvelope.withRecipients(new List<dfsle.Recipient> { myRecipient });
            
            // myTemplateId contains the DocuSign Id of the DocuSign Template
            dfsle.UUID myTemplateId = dfsle.UUID.parse(contractorEnduserWiseDocumentLink.get(acc.Main_Contractor__c+'_'+acc.End_User__c));
            
            // Create a new document for the Envelope
            dfsle.Document myDocument = dfsle.Document.fromTemplate(
                myTemplateId, // templateId in dfsle.UUID format
                'myTemplate'); // The name of the template
            
            //myEnvelope = myEnvelope.withEmail('Sign Your Document Here :', 'Test Email Message');
            
            // Add document to the Envelope
            myEnvelope = myEnvelope.withDocuments(new List<dfsle.Document> { myDocument });
            system.debug('@@myEnvelope :: '+myEnvelope);
            // Send the envelope
            myEnvelope = dfsle.EnvelopeService.sendEnvelope(
                myEnvelope, // The envelope to send
                true); // Send now?
                acc.SC_Status__c = 'Contracts Sent';
            }
            
        }
        update listAccount;
       
    }
}