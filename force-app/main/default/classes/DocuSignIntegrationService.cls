public with sharing class DocuSignIntegrationService {
  @future(callout=true)
  public static void generateAndSendEnvelope(Id contractorId) {
    try {
      HttpRequest req = new HttpRequest();
      req.setEndpoint('callout:DocuSign_API/v2.1/accounts/me/envelopes');
      req.setMethod('POST');
      req.setHeader('Content-Type', 'application/json');
      req.setBody('{"status":"sent"}'); // Minimal mock payload

      Http http = new Http();
      HttpResponse res = http.send(req);

      if (res.getStatusCode() != 201 && res.getStatusCode() != 200) {
        throw new CalloutException('DocuSign API Error: ' + res.getBody());
      }
    } catch (Exception e) {
      ErrorLoggingUtility.logError(
        'DocuSignIntegrationService',
        'generateAndSendEnvelope',
        e
      );
    }
  }
}
