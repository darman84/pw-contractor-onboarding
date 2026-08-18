public without sharing class ContractorRegistrationController {
  @AuraEnabled
  public static String createContractor(
    String businessName,
    String contactName,
    String contactEmail,
    String contactPhone,
    String eamVendorId,
    Date insuranceExp,
    Decimal bidAmount
  ) {
    try {
      Contractor__c con = new Contractor__c(
        Business_Name__c = businessName,
        Contact_Name__c = contactName,
        Contact_Email__c = contactEmail,
        Contact_Phone__c = contactPhone,
        EAM_Vendor_ID__c = eamVendorId,
        Insurance_Expiration__c = insuranceExp,
        Status__c = 'Pending Risk'
      );
      insert con;

      if (bidAmount != null) {
        Project_Bid__c bid = new Project_Bid__c(
          Contractor__c = con.Id,
          Amount__c = bidAmount
        );
        insert bid;
      }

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
