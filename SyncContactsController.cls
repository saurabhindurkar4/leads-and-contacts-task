/***************************
 * Author - Saurabh
 * Description - This class calls the queueable 
 * Test class  - SyncContactsControllerTest
 * Revision - 
 ***************************/
public with sharing class SyncContactsController {
    @AuraEnabled
    public static boolean syncContactsToOrgB() {
        List<Contact> contactList = new List<Contact>();
        List<Id> contactIds = new List<Id>();
        Boolean isProcessing = false;
        for(Contact con : [Select Id,Is_Synced__c,FirstName, LastName, Email, Phone from Contact where Is_Modified_after_Sync__c = true OR Is_Synced__c = false]){
                con.Is_Synced__c = true;
                contactIds.add(con.Id);
                contactList.add(con);
        }
        System.debug(contactList);
        if(!contactList.isEmpty()){
        isProcessing = true;
        update contactList;
        System.enqueueJob(new SyncContactsQueueable(contactList,contactIds));
        }else {
        isProcessing = false;  
        }
        return isProcessing;
    }
}