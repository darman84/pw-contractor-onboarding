import { LightningElement } from "lwc";
import createContractor from "@salesforce/apex/ContractorRegistrationController.createContractor";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class ContractorRegistrationForm extends LightningElement {
  vendorId = "";
  insuranceDate = null;

  handleVendorChange(event) {
    this.vendorId = event.target.value;
  }

  handleDateChange(event) {
    this.insuranceDate = event.target.value;
  }

  handleSubmit() {
    createContractor({
      eamVendorId: this.vendorId,
      insuranceExp: this.insuranceDate
    })
      .then(() => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Success",
            message: "Application Submitted!",
            variant: "success"
          })
        );
        this.vendorId = "";
        this.insuranceDate = null;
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
