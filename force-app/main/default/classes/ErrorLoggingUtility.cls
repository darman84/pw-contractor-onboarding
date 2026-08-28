public with sharing class ErrorLoggingUtility {
  public static void logError(
    String className,
    String methodName,
    Exception ex
  ) {
    Error_Log__c log = new Error_Log__c(
      Class_Name__c = className,
      Method_Name__c = methodName,
      Exception_Message__c = ex.getMessage(),
      Stack_Trace__c = ex.getStackTraceString()
    );
    insert log;
  }
}
