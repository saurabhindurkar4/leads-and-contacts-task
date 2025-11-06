/***************************
 * Author - Saurabh
 * Description - This is controller of leadsSeardhAndFilter lwc component
 * Test class  - LeadControllerTest
 * Revision - 
 ***************************/
public with sharing class LeadController {
    
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> fetchLeads(String searchKey, String leadSource, Integer pageSize, Integer pageNumber) {
        Map<String, Object> result = new Map<String, Object>();
        
        String safeSearchKey = String.isNotBlank(searchKey) ? String.escapeSingleQuotes(searchKey.trim()) : '';
        String safeLeadSource = String.isNotBlank(leadSource) ? String.escapeSingleQuotes(leadSource.trim()) : '';

        // Build the base query dynamically
        String baseQuery = 'SELECT Id, Name, Company, LeadSource, Status, Email FROM Lead WHERE Id != null';
        
        if (safeSearchKey != '') {
            baseQuery += ' AND Name LIKE \'%' + safeSearchKey + '%\'';
        }
        if (safeLeadSource != '') {
            baseQuery += ' AND LeadSource = \'' + safeLeadSource + '\'';
        }

        // Pagination
        Integer offsetVal = (pageNumber - 1) * pageSize;
        baseQuery += ' ORDER BY CreatedDate DESC LIMIT ' + pageSize + ' OFFSET ' + offsetVal;

        List<Lead> leads = Database.query(baseQuery);

        // Total count query
        String countQuery = 'SELECT COUNT() FROM Lead WHERE Id != null';
        if (safeSearchKey != '') {
            countQuery += ' AND Name LIKE \'%' + safeSearchKey + '%\'';
        }
        if (safeLeadSource != '') {
            countQuery += ' AND LeadSource = \'' + safeLeadSource + '\'';
        }

        Integer totalRecords = (Integer)Database.countQuery(countQuery);

        result.put('leads', leads);
        result.put('totalRecords', totalRecords);
        return result;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getLeadSources() {
        List<String> sources = new List<String>();
        Schema.DescribeFieldResult fieldResult = Lead.LeadSource.getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            sources.add(entry.getValue());
        }
        return sources;
    }
}
