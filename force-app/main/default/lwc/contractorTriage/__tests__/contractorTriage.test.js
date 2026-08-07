import { createElement } from "lwc";
import ContractorTriage from "c/contractorTriage";

describe("c-contractor-triage", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
  });

  it("renders approve and reject buttons", () => {
    const element = createElement("c-contractor-triage", {
      is: ContractorTriage
    });
    document.body.appendChild(element);

    const buttons = element.shadowRoot.querySelectorAll("lightning-button");
    expect(buttons.length).toBe(2);
    expect(buttons[0].label).toBe("Approve");
    expect(buttons[1].label).toBe("Reject");
  });
});
