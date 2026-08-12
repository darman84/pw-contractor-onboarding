public with sharing class ContractorTriggerHandler extends TriggerHandler {
  protected override void beforeInsert() {
    // Business logic here
  }
  protected override void beforeUpdate() {
    // Business logic here
  }

  protected override void afterUpdate() {
    List<Id> approvedContractorIds = new List<Id>();

    for (Contractor__c newRecord : (List<Contractor__c>) Trigger.new) {
      Contractor__c oldRecord = (Contractor__c) Trigger.oldMap
        .get(newRecord.Id);

      if (
        newRecord.Status__c == 'Approved' &&
        oldRecord.Status__c != 'Approved'
      ) {
        approvedContractorIds.add(newRecord.Id);
      }
    }

    if (!approvedContractorIds.isEmpty()) {
      DocuSignIntegrationService.generateAndSendEnvelopes(
        approvedContractorIds
      );
      System.enqueueJob(new EAMVendorSync(approvedContractorIds));
    }
  }
}
