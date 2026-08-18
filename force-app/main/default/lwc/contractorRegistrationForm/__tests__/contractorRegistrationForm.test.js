import { createElement } from "lwc";
import ContractorRegistrationForm from "c/contractorRegistrationForm";
import createContractor from "@salesforce/apex/ContractorRegistrationController.createContractor";

jest.mock(
  "@salesforce/apex/ContractorRegistrationController.createContractor",
  () => {
    return {
      default: jest.fn()
    };
  },
  { virtual: true }
);

describe("c-contractor-registration-form", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
    jest.clearAllMocks();
  });

  it("renders and calls apex on submit", async () => {
    const element = createElement("c-contractor-registration-form", {
      is: ContractorRegistrationForm
    });
    document.body.appendChild(element);

    createContractor.mockResolvedValue("001xxx");

    const inputs = element.shadowRoot.querySelectorAll("lightning-input");

    // Business Name
    inputs[0].value = "Test Business";
    inputs[0].dispatchEvent(new CustomEvent("change"));

    // Contact Name
    inputs[1].value = "John Doe";
    inputs[1].dispatchEvent(new CustomEvent("change"));

    // Contact Email
    inputs[2].value = "john@example.com";
    inputs[2].dispatchEvent(new CustomEvent("change"));

    // Contact Phone
    inputs[3].value = "555-1234";
    inputs[3].dispatchEvent(new CustomEvent("change"));

    // Vendor ID
    inputs[4].value = "V-123";
    inputs[4].dispatchEvent(new CustomEvent("change"));

    // Insurance
    inputs[5].value = "2027-01-01";
    inputs[5].dispatchEvent(new CustomEvent("change"));

    // Bid Amount
    inputs[6].value = 50000;
    inputs[6].dispatchEvent(new CustomEvent("change"));

    const button = element.shadowRoot.querySelector("lightning-button");
    button.click();

    await Promise.resolve();

    expect(createContractor).toHaveBeenCalledWith({
      businessName: "Test Business",
      contactName: "John Doe",
      contactEmail: "john@example.com",
      contactPhone: "555-1234",
      eamVendorId: "V-123",
      insuranceExp: "2027-01-01",
      bidAmount: 50000
    });
  });
});
