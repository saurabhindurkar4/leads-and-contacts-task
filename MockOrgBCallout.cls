@isTest
global class MockOrgBCallout implements HttpCalloutMock {
      private List<Id> contactIds;

    public MockOrgBCallout(List<Id> conIds) {
        this.contactIds = conIds;
    }

    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');

        // Create a proper JSON array using actual Contact IDs
        String jsonBody = JSON.serialize(new Map<String, Object>{
            'updatedContactIds' => contactIds
        });

        res.setBody(jsonBody);
        res.setStatusCode(200);
        return res;
    }
}