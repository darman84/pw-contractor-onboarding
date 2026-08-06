@isTest
private class ContractSummaryControllerTest {
  @isTest
  static void testContractSummary() {
    Contractor__c con = ContractorTestDataFactory.createContractor(true);
    Test.startTest();
    ApexPages.StandardController stdCtrl = new ApexPages.StandardController(
      con
    );
    ContractSummaryController ext = new ContractSummaryController(stdCtrl);
    Test.stopTest();
    System.assertEquals(con.Id, ext.contractor.Id);
  }
}
