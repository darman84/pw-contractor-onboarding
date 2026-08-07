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
    inputs[0].value = "V-123";
    inputs[0].dispatchEvent(new CustomEvent("change"));

    inputs[1].value = "2027-01-01";
    inputs[1].dispatchEvent(new CustomEvent("change"));

    const button = element.shadowRoot.querySelector("lightning-button");
    button.click();

    await Promise.resolve();

    expect(createContractor).toHaveBeenCalledWith({
      eamVendorId: "V-123",
      insuranceExp: "2027-01-01"
    });
  });
});
