@isTest
private class SyncContactsControllerTest {

    @testSetup
    static void setupData() {
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < 2; i++) {
            contacts.add(new Contact(
                LastName = 'TestContact' + i,
                Email = 'test' + i + '@example.com',
                Phone = '999999999' + i,
                Is_Synced__c = false
            ));
        }
        insert contacts;
    }

    @isTest
    static void testSyncContacts_HasContacts_WithCallout() {
          List<Contact> contacts = [SELECT Id FROM Contact];
        List<Id> contactIds = new List<Id>();
        for (Contact c : contacts) {
            contactIds.add(c.Id);
        }

        // ✅ Register mock with actual Contact Ids
        Test.setMock(HttpCalloutMock.class, new MockOrgBCallout(contactIds));

        Test.startTest();
        Boolean result = SyncContactsController.syncContactsToOrgB();
        Test.stopTest(); // Executes the queueable and uses the mock callout

        System.assertEquals(true, result, 'Sync should be initiated.');

        // Verify contacts updated and synced
        List<Contact> synced = [SELECT Id, Is_Synced__c, Last_Synced_Date__c FROM Contact];
        System.assertEquals(true, synced.size() > 0, 'Contacts should be updated.');
        for (Contact c : synced) {
            System.assertEquals(true, c.Is_Synced__c, 'Contacts should be marked as synced.');
            System.assertNotEquals(null, c.Last_Synced_Date__c, 'Last Synced Date should be set.');
        }
    }

    @isTest
    static void testSyncContacts_NoContacts() {
        // Make all contacts already synced
        List<Id> contactIds = new List<Id>();
        List<Contact> cons = [SELECT Id FROM Contact];
        for (Contact c : cons) {
            c.Is_Synced__c = true;
            c.Last_Synced_Date__c = system.now() +2;
            contactIds.add(c.Id);
        }
        update cons;
       
        Test.setMock(HttpCalloutMock.class, new MockOrgBCallout(contactIds));

        Test.startTest();
        Boolean result = SyncContactsController.syncContactsToOrgB();
        Test.stopTest();

        System.assertEquals(false, result, 'No sync should be initiated when no contacts meet criteria.');
    }
}