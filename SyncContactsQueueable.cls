/***************************
 * Author - Saurabh
 * Description - This queueable class makes a callout to Org B 
 * Test class  - SyncContactsQueueableTest
 * Revision - 
 ***************************/
public class SyncContactsQueueable implements Queueable, Database.AllowsCallouts {
private List<Contact> contactsToSend;
public List<Id> allConIds;

    public SyncContactsQueueable(List<Contact> conList, List<Id> allContactIds){
        this.contactsToSend = conList;
        this.allConIds = allContactIds;
    }
    public void execute(QueueableContext context) {
        
        if (contactsToSend.isEmpty()) {
            System.debug('No contacts to sync.');
            return;
        }
        // Convert to JSON
        String payload = JSON.serialize(contactsToSend);

        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:targetsforg/services/apexrest/syncContacts/'); // <-- Your Named Credential
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(payload);

            Http http = new Http();
            HTTPResponse res = http.send(req);
            System.debug('Response ' + res.getStatusCode());
            System.debug('Response ' + res.getBody());
            if (res.getStatusCode() == 200) {
                Set<Id> successResponseIds = new Set<Id>();
                Map<String, Object> resMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                List<Object> listOfSuccessSyncContacts = (List<Object>) resMap.get('updatedContactIds');
                for(Object obj : listOfSuccessSyncContacts){
                    successResponseIds.add((Id) String.valueOf(obj));
                }
                if(!successResponseIds.isEmpty()){
                updateProcessedContacts(successResponseIds, allConIds);
                }
            } else {
                //create Error log object entry 
                System.debug('Sync failed. Status: ' + res.getStatusCode() + ', Body: ' + res.getBody());
            }
        } catch (Exception e) {
            //create Error log object entry 
            System.debug('Error during sync: ' + e.getMessage());
        }
    }

    public static void updateProcessedContacts(Set<Id> listOfSuccessSyncIds, List<Id> allConIds){
        List<Contact> allContacts = new List<Contact>();    
            for(Id conId : allConIds){
              //  if(!listOfSuccessSyncIds.contains(conId)){
                    Contact con = new Contact();
                    con.Id = conId;
                    con.Is_Synced__c = listOfSuccessSyncIds.contains(conId) ? true : false;
                    con.Last_Synced_Date__c = system.now();
                    allContacts.add(con);
              //  }
            }

            if(!allContacts.isEmpty()){
                update allContacts;
            }
        }
}