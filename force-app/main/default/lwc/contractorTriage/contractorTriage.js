import { LightningElement, api } from "lwc";

export default class ContractorTriage extends LightningElement {
  @api recordId;

  handleApprove() {
    // Logic to update status to Approved
  }

  handleReject() {
    // Logic to update status to Rejected
  }
}
