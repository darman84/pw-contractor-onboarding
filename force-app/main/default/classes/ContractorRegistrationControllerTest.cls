@isTest
private class ContractorRegistrationControllerTest {
  @isTest
  static void testCreateContractor() {
    Test.startTest();
    String conId = ContractorRegistrationController.createContractor(
      'Test Business',
      'John Doe',
      'john@example.com',
      '555-1234',
      'V-999',
      Date.today().addDays(30),
      50000.00
    );
    Test.stopTest();
    System.assertNotEquals(null, conId);
    Contractor__c inserted = [
      SELECT EAM_Vendor_ID__c, Business_Name__c
      FROM Contractor__c
      WHERE Id = :conId
    ];
    System.assertEquals('V-999', inserted.EAM_Vendor_ID__c);
    System.assertEquals('Test Business', inserted.Business_Name__c);

    List<Project_Bid__c> bids = [
      SELECT Id, Amount__c
      FROM Project_Bid__c
      WHERE Contractor__c = :conId
    ];
    System.assertEquals(1, bids.size());
    System.assertEquals(50000.00, bids[0].Amount__c);
  }
}
