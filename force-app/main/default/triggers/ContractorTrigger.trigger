trigger ContractorTrigger on Contractor__c(
  before insert,
  before update,
  before delete,
  after insert,
  after update,
  after delete,
  after undelete
) {
  new ContractorTriggerHandler().run();
}
