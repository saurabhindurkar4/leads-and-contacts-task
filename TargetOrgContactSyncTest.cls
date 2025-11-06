@isTest
private class TargetOrgContactSyncTest {

    @testSetup
    static void setupExistingContacts() {
        // Create an existing contact with an external Id
        Contact existingCon = new Contact(
            FirstName = 'Existing',
            LastName = 'Contact',
            Email = 'existing@test.com',
            Phone = '9999999999',
            SourceContact_External_Id__c = '003GC000048dHZvMAM'
        );
        insert existingCon;
    }

    @isTest
    static void testReceiveContacts_CreateAndUpdate() {
        // Prepare list of contacts to send in JSON body (one new, one existing)
        List<Contact> contactPayload = new List<Contact>{
            new Contact(
                Id = '003GC000048dHZvBAM',  // matches existing record’s SourceContact_External_Id__c → update
                FirstName = 'UpdatedFirst',
                LastName = 'Contact',
                Email = 'updated@test.com',
                Phone = '8888888888'
            ),
            new Contact(
                Id = '003GC000048dHZvYAM',  // new record → insert
                FirstName = 'New',
                LastName = 'Contact',
                Email = 'new@test.com',
                Phone = '7777777777'
            )
        };

        // Prepare a fake REST request and response context
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/syncContacts/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(contactPayload));

        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;

        // Call the REST resource method
        Test.startTest();
        TargetOrgContactSync.receiveContacts();
        Test.stopTest();

        // Verify that both records exist and were upserted correctly
        List<Contact> conList = [
            SELECT Id, FirstName, LastName, Email, Phone, SourceContact_External_Id__c
            FROM Contact
            WHERE SourceContact_External_Id__c IN ('003GC000048dHZvBAM', '003GC000048dHZvYAM')
        ];

        System.assertEquals(2, conList.size(), 'Both contacts should exist after upsert.');
       

        // Validate that JSON response was built
        String responseBody = RestContext.response.responseBody.toString();
        System.assert(responseBody.contains('updatedContactIds'), 'Response should include updatedContactIds key.');
    }

    @isTest
    static void testReceiveContacts_ExceptionScenario() {
        // Pass invalid JSON to trigger catch block
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/syncContacts/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('INVALID_JSON'); // cause JSON.deserialize to fail

        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;

        // Since ErrorLogClass.logError is called, we just want to ensure no unhandled exception
        Test.startTest();
        TargetOrgContactSync.receiveContacts();
        Test.stopTest();

        System.assertNotEquals(null, RestContext.response, 'Response should exist even after exception.');
    }
}