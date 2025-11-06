@RestResource(urlMapping='/syncContacts/*')
global with sharing class TargetOrgContactSync {

    @HttpPost
    global static void  receiveContacts() {
        try{
        RestRequest req = RestContext.request;
        String requestBody = req.requestBody.toString();

        List<Contact> incomingContacts = (List<Contact>) JSON.deserialize(requestBody, List<Contact>.class);
        List<Contact> contactsToUpsert = new List<Contact>();

        for (Contact c : incomingContacts) {
            Contact newC = new Contact(
                SourceContact_External_Id__c = c.Id,
                FirstName = c.FirstName,
                LastName = c.LastName,
                Email = c.Email,
                Phone = c.Phone
            );
            contactsToUpsert.add(newC);
        }

          Database.UpsertResult[] results = Database.upsert(contactsToUpsert, Contact.SourceContact_External_Id__c, false);

        List<String> updatedIds = new List<String>();
             List<String> setOfSuccessfullIdsToReturn = new List<String>();
        for (Database.UpsertResult ur : results) {
            if (ur.isSuccess()) {
                updatedIds.add((String) ur.getId());
            }
        }
		
        for(Contact con : [Select Id,SourceContact_External_Id__c from Contact where Id IN : updatedIds]){
				setOfSuccessfullIdsToReturn.add(con.SourceContact_External_Id__c);
		}

        // Build response
        Map<String, Object> response = new Map<String, Object>{
            'updatedContactIds' => setOfSuccessfullIdsToReturn
        };

        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        res.responseBody = Blob.valueOf(JSON.serialize(response));
    }catch(exception e){
        ErrorLogClass.logError(e, 'High', 'The contact sync could not happen.');      
    }
    }
}