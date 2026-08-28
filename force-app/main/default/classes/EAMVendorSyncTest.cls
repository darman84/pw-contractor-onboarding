@isTest
private class EAMVendorSyncTest {
  private class MockHttpResponseGenerator implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setBody('{"status": "success"}');
      res.setStatusCode(200);
      return res;
    }
  }

  @isTest
  static void testEAMVendorSync() {
    Contractor__c con = ContractorTestDataFactory.createContractor(true);
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
    Test.startTest();
    System.enqueueJob(new EAMVendorSync(new List<Id>{ con.Id }));
    Test.stopTest();
    System.assertEquals(
      0,
      [SELECT COUNT() FROM Error_Log__c],
      'No errors should be logged'
    );
  }
}
