public with sharing class EAMVendorSync implements Queueable, Database.AllowsCallouts {
  private List<Id> contractorIds;

  public EAMVendorSync(List<Id> recordIds) {
    this.contractorIds = recordIds;
  }

  public void execute(QueueableContext context) {
    try {
      List<Contractor__c> contractors = [
        SELECT Id, EAM_Vendor_ID__c
        FROM Contractor__c
        WHERE Id IN :contractorIds
      ];

      HttpRequest req = new HttpRequest();
      req.setEndpoint('callout:MuleSoft_EAM/api/vendors');
      req.setMethod('POST');
      req.setHeader('Content-Type', 'application/json');
      req.setBody(JSON.serialize(contractors));

      Http http = new Http();
      HttpResponse res = http.send(req);

      if (res.getStatusCode() != 200 && res.getStatusCode() != 201) {
        throw new CalloutException('MuleSoft EAM API Error: ' + res.getBody());
      }
    } catch (Exception e) {
      ErrorLoggingUtility.logError('EAMVendorSync', 'execute', e);
    }
  }
}
