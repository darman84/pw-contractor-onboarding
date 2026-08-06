@isTest
private class DocuSignIntegrationServiceTest {
  private class MockHttpResponseGenerator implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setBody('{"envelopeId": "test-env-id"}');
      res.setStatusCode(201);
      return res;
    }
  }

  @isTest
  static void testGenerateAndSendEnvelope() {
    Contractor__c con = ContractorTestDataFactory.createContractor(true);
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
    Test.startTest();
    DocuSignIntegrationService.generateAndSendEnvelope(con.Id);
    Test.stopTest();
    System.assertEquals(
      0,
      [SELECT COUNT() FROM Error_Log__c],
      'No errors should be logged'
    );
  }
}
