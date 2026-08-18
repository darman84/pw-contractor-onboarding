import { LightningElement } from "lwc";
import createContractor from "@salesforce/apex/ContractorRegistrationController.createContractor";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class ContractorRegistrationForm extends LightningElement {
  businessName = "";
  contactName = "";
  contactEmail = "";
  contactPhone = "";
  vendorId = "";
  insuranceDate = null;
  bidAmount = null;

  handleChange(event) {
    const field = event.target.dataset.field;
    this[field] = event.target.value;
  }

  handleSubmit() {
    createContractor({
      businessName: this.businessName,
      contactName: this.contactName,
      contactEmail: this.contactEmail,
      contactPhone: this.contactPhone,
      eamVendorId: this.vendorId,
      insuranceExp: this.insuranceDate,
      bidAmount: this.bidAmount
    })
      .then(() => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Success",
            message: "Application Submitted!",
            variant: "success"
          })
        );
        this.businessName = "";
        this.contactName = "";
        this.contactEmail = "";
        this.contactPhone = "";
        this.vendorId = "";
        this.insuranceDate = null;
        this.bidAmount = null;
      })
      .catch((error) => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error submitting application",
            message: error.body ? error.body.message : error.message,
            variant: "error"
          })
        );
      });
  }
}
