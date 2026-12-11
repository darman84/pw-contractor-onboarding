@isTest
private class DocuSignIntegrationServiceTest {
  private class MockHttpResponseGenerator implements HttpCalloutMock {
    public String lastEnvelopeBody;

    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');

      if (req.getEndpoint().contains('/oauth/token')) {
        res.setBody(
          '{"access_token": "mock_token_12345", "token_type": "Bearer", "expires_in": 3600}'
        );
        res.setStatusCode(200);
      } else if (req.getEndpoint().contains('/envelopes')) {
        this.lastEnvelopeBody = req.getBody();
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
    MockHttpResponseGenerator mockGen = new MockHttpResponseGenerator();
    Test.setMock(HttpCalloutMock.class, mockGen);

    Test.startTest();
    DocuSignIntegrationService.sendEnvelopeFromFlow(new List<Id>{ con.Id });
    Test.stopTest();

    System.assertEquals(
      0,
      [SELECT COUNT() FROM Error_Log__c],
      'No errors should be logged on success'
    );
    System.assertNotEquals(
      null,
      mockGen.lastEnvelopeBody,
      'Envelope request body should be captured'
    );
    System.assert(
      mockGen.lastEnvelopeBody.contains('"jane.doe@example.com"'),
      'Envelope should target contractor Contact_Email__c'
    );
    System.assert(
      mockGen.lastEnvelopeBody.contains('"Jane Doe"'),
      'Envelope should address contractor Contact_Name__c'
    );
    System.assert(
      mockGen.lastEnvelopeBody.contains('"sign below"'),
      'Envelope should use matching sign below anchor'
    );
  }

  @isTest
  static void testGenerateAndSendEnvelopeFallbackToCreator() {
    Contractor__c con = ContractorTestDataFactory.createContractor(false);
    con.Contact_Email__c = null;
    con.Contact_Name__c = null;
    insert con;

    MockHttpResponseGenerator mockGen = new MockHttpResponseGenerator();
    Test.setMock(HttpCalloutMock.class, mockGen);

    Test.startTest();
    DocuSignIntegrationService.sendEnvelopeFromFlow(new List<Id>{ con.Id });
    Test.stopTest();

    System.assertEquals(
      0,
      [SELECT COUNT() FROM Error_Log__c],
      'Fallback to creator email should succeed without error'
    );
    System.assertNotEquals(
      null,
      mockGen.lastEnvelopeBody,
      'Envelope request body should be captured on fallback'
    );
    System.assert(
      mockGen.lastEnvelopeBody.contains(UserInfo.getUserEmail()),
      'Envelope should fall back to creator email'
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
