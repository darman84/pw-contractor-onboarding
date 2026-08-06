public without sharing class ContractorRegistrationController {
  @AuraEnabled
  public static String createContractor(String eamVendorId, Date insuranceExp) {
    try {
      Contractor__c con = new Contractor__c(
        EAM_Vendor_ID__c = eamVendorId,
        Insurance_Expiration__c = insuranceExp,
        Status__c = 'Pending Risk'
      );
      insert con;
      return con.Id;
    } catch (Exception e) {
      ErrorLoggingUtility.logError(
        'ContractorRegistrationController',
        'createContractor',
        e
      );
      throw new AuraHandledException(e.getMessage());
    }
  }
}
