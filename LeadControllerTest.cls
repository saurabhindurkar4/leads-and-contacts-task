@isTest
private class LeadControllerTest {

    @testSetup
    static void setupData() {
        // Insert sample Leads for testing
        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < 10; i++) {
            leads.add(new Lead(
                LastName = 'TestLead' + i,
                Company = 'TestCompany' + i,
                LeadSource = 'Phone Inquiry',
                Status = 'Open - Not Contacted',
                Email = 'test' + i + '@example.com'
            ));
        }
        insert leads;
    }

    @isTest
    static void testFetchLeads_AllParameters() {
        Test.startTest();
        
        // Case 1: Search by name and LeadSource
        Map<String, Object> result = LeadController.fetchLeads(
            'TestLead1',    // searchKey
            'Phone Inquiry',// leadSource
            5,              // pageSize
            1               // pageNumber
        );
        
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.containsKey('leads'), 'Result should contain leads list');
        System.assert(result.containsKey('totalRecords'), 'Result should contain totalRecords');

        List<Lead> leads = (List<Lead>)result.get('leads');
        Integer totalRecords = (Integer)result.get('totalRecords');

        System.assert(leads.size() > 0, 'Should fetch at least one lead');
        System.assert(totalRecords > 0, 'Total record count should be greater than 0');
    }

    @isTest
    static void testFetchLeads_NoSearchOrFilter() {
        Test.startTest();

        // Case 2: No search key or lead source (should fetch all)
        Map<String, Object> result = LeadController.fetchLeads('', '', 3, 1);

        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        List<Lead> leads = (List<Lead>)result.get('leads');
        System.assertEquals(3, leads.size(), 'Should return limited records as per page size');
    }

    @isTest
    static void testFetchLeads_Pagination() {
        Test.startTest();

        // Case 3: Page 2 (should use OFFSET)
        Map<String, Object> result = LeadController.fetchLeads('', '', 5, 2);

        Test.stopTest();

        List<Lead> leads = (List<Lead>)result.get('leads');
        System.assert(leads.size() > 0, 'Second page should also fetch some records');
    }

    @isTest
    static void testGetLeadSources() {
        Test.startTest();
        List<String> sources = LeadController.getLeadSources();
        Test.stopTest();

        System.assertNotEquals(0, sources.size(), 'Lead sources list should not be empty');
        System.assert(sources.contains('Web') || sources.contains('Phone Inquiry'),
            'Should contain valid LeadSource picklist values');
    }
}
