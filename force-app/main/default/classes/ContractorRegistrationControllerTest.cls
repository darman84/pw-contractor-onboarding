@isTest
private class ContractorRegistrationControllerTest {
  @isTest
  static void testCreateContractor() {
    Test.startTest();
    String conId = ContractorRegistrationController.createContractor(
      'V-999',
      Date.today().addDays(30)
    );
    Test.stopTest();
    System.assertNotEquals(null, conId);
    Contractor__c inserted = [
      SELECT EAM_Vendor_ID__c
      FROM Contractor__c
      WHERE Id = :conId
    ];
    System.assertEquals('V-999', inserted.EAM_Vendor_ID__c);
  }
}
