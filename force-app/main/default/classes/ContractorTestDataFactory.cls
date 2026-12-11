@isTest
public class ContractorTestDataFactory {
  public static Contractor__c createContractor(Boolean doInsert) {
    Contractor__c con = new Contractor__c(
      Business_Name__c = 'Test Contractor Inc.',
      Contact_Name__c = 'Jane Doe',
      Contact_Email__c = 'jane.doe@example.com',
      Contact_Phone__c = '555-0100',
      Status__c = 'Draft',
      EAM_Vendor_ID__c = 'V-12345'
    );
    if (doInsert)
      insert con;
    return con;
  }
}
