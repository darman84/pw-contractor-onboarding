import { LightningElement, api } from "lwc";
import { updateRecord } from "lightning/uiRecordApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import ID_FIELD from "@salesforce/schema/Contractor__c.Id";
import STATUS_FIELD from "@salesforce/schema/Contractor__c.Status__c";

export default class ContractorTriage extends LightningElement {
  @api recordId;

  handleApprove() {
    this.updateContractorStatus("Approved");
  }

  handleReject() {
    this.updateContractorStatus("Rejected");
  }

  updateContractorStatus(newStatus) {
    const fields = {};
    fields[ID_FIELD.fieldApiName] = this.recordId;
    fields[STATUS_FIELD.fieldApiName] = newStatus;

    const recordInput = { fields };

    updateRecord(recordInput)
      .then(() => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Success",
            message: "Status updated to " + newStatus,
            variant: "success"
          })
        );
      })
      .catch((error) => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error updating record",
            message: error.body ? error.body.message : error.message,
            variant: "error"
          })
        );
      });
  }
}
