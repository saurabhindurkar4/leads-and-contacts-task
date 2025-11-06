public class ErrorLogClass {

	public static void logError(Exception exObj, String severity, String additionalInfo) {
        if (exObj != null) {
            Error_Log__c elObj = new Error_Log__c();
            elObj.Error_Message__c = exObj.getMessage();
            elObj.Stack_Trace__c = exObj.getStackTraceString();
            if (String.isNotBlank(severity)) {
                elObj.Severity__c = severity;
            }
            if (String.isNotBlank(additionalInfo)) {
                elObj.Additional_Info__c = additionalInfo;
            }
            insert elObj;
        }
        
    }


}