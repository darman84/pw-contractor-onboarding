public with sharing class ContractSummaryController {
  public Contractor__c contractor { get; private set; }

  public ContractSummaryController(ApexPages.StandardController stdController) {
    this.contractor = [
      SELECT Id, Name, Status__c, EAM_Vendor_ID__c, Insurance_Expiration__c
      FROM Contractor__c
      WHERE Id = :stdController.getId()
      LIMIT 1
    ];
  }
}
