@isTest
private class DocuSignIntegrationServiceTest {
  private class MockHttpResponseGenerator implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');

      if (req.getEndpoint().contains('/oauth/token')) {
        res.setBody(
          '{"access_token": "mock_token_12345", "token_type": "Bearer", "expires_in": 3600}'
        );
        res.setStatusCode(200);
      } else if (req.getEndpoint().contains('/envelopes')) {
        res.setBody('{"envelopeId": "test-env-id", "status": "sent"}');
        res.setStatusCode(201);
      } else {
        res.setStatusCode(404);
      }

      return res;
    }
  }

  private class ErrorMockHttpResponseGenerator implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setBody('{"error": "invalid_request"}');
      res.setStatusCode(400);
      return res;
    }
  }

  @testSetup
  static void setupMetadata() {
    // Custom Metadata records cannot be created via DML in Apex easily without advanced Metadata API tools.
    // However, we can mock the return or ensure our code relies on the org data.
    // For this test, if 'My_Config' doesn't exist, we will mock it in the class or assume it's deployed.
    // Since we just deployed the metadata record to the org, it is visible in tests by default (SeeAllData=false still allows metadata).
  }

  @isTest
  static void testGenerateAndSendEnvelopeSuccess() {
    Contractor__c con = ContractorTestDataFactory.createContractor(true);
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

    Test.startTest();
    DocuSignIntegrationService.sendEnvelopeFromFlow(new List<Id>{ con.Id });
    Test.stopTest();

    System.assertEquals(
      0,
      [SELECT COUNT() FROM Error_Log__c],
      'No errors should be logged on success'
    );
  }

  @isTest
  static void testGenerateAndSendEnvelopeAuthError() {
    Contractor__c con = ContractorTestDataFactory.createContractor(true);
    Test.setMock(HttpCalloutMock.class, new ErrorMockHttpResponseGenerator());

    Test.startTest();
    DocuSignIntegrationService.sendEnvelopeFromFlow(new List<Id>{ con.Id });
    Test.stopTest();

    System.assertEquals(
      1,
      [SELECT COUNT() FROM Error_Log__c],
      'One error log should be created for auth failure'
    );
  }
}
