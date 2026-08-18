@isTest
public class ContractorTestDataFactory {
  public static Contractor__c createContractor(Boolean doInsert) {
    Contractor__c con = new Contractor__c(
      Business_Name__c = 'Test Contractor Inc.',
      Status__c = 'Draft',
      EAM_Vendor_ID__c = 'V-12345'
    );
    if (doInsert)
      insert con;
    return con;
  }
}
