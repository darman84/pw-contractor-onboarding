# pw-contractor-onboarding

The `pw-contractor-onboarding` application is an end-to-end Salesforce platform solution designed to automate the vetting, approval, and contract signing process for external infrastructure contractors.

Built to replace manual paperwork for multi-asset initiatives (like the PW - 5 Year Water Sewer and Pavement Plan), this solution leverages **Experience Cloud** for contractor intake and **Service Cloud** for internal triage. As a modernization effort, it replaces legacy process builders and workflows with best-practice **Record-Triggered Flows** and **Salesforce Orchestrator** for complex approval routing. It integrates with the **DocuSign REST API** for automated agreements and synchronizes approved vendors to the OpenGov Enterprise Asset Management (EAM) system via **MuleSoft**.

**Modernization Strategy:** This project utilizes Lightning Web Components (LWC) for interactive UI, replacing legacy Process Builders/Workflows with Record-Triggered Flows and Salesforce Orchestrator. Visualforce (`renderAs="pdf"`) is deployed strictly for rendering downloadable contract summaries.

**Live Demo / UAT Sandbox:** `https://pw-onboarding-uat.my.site.com/contractors`

## Documentation

For project scope, requirements, and architecture details, please refer to the internal documentation:

- [Product Requirements Document (PRD)](PRD.md)
- [Technical Design Document (TDD)](TDD.md)

## DevOps & Release Management

This project takes ownership of the release cycle utilizing **Copado** as the primary continuous integration and release vehicle for UAT and Production environments.

- It strictly adheres to a Copado CI/CD branching strategy, where feature branches and commits are tied directly to Copado User Stories.
- Apex test classes and LWC Jest tests are automatically executed during Copado validation deployments to ensure code coverage and quality.
- Custom objects, Apex classes, Visualforce pages, LWC bundles, and flows are packaged and deployed seamlessly across environments.

_For local scratch org development and peer review:_

```bash
git clone https://github.com/darman84/pw-contractor-onboarding.git
cd pw-contractor-onboarding
sf org login web --set-default
sf project deploy start
```

## Manual Configuration (Post-Deployment)

1. **DocuSign Integration:** Navigate to the DocuSign Configuration Custom Metadata Type, open the `My_Config` record, and populate it with your Integration Key, User ID, Account ID, and the raw PKCS8 Private Key text.
2. **MuleSoft/OpenGov EAM Setup:** Update the `MuleSoft_EAM_Endpoint` Custom Metadata Type with your environment-specific MuleSoft proxy URL and ensure the MuleSoft client certificates are active.
3. **Legacy Data Migration:** Use **Salesforce Apex Data Loader** to upsert legacy vendors from the legacy PW database into the `Contractor__c` object. A sample mapping file (`/data/contractor_mapping.sdl`) is provided in this repository.
4. **Experience Cloud Setup:** Activate the "Contractor Portal" Experience Cloud site and ensure the Site Guest User profile has the correct field-level security for intake LWC components.

## Usage & Workflow

1. **Intake (Experience Cloud):** Contractors submit business, bid, and insurance details via a mobile-responsive Lightning Web Component form on the public Experience site.
2. **Triage (Service Cloud):** Internal Risk Management and Public Works Supervisors manage application queues using customized Service Console Lightning Record Pages.
3. **Approval (Flows & Salesforce Orchestrator):** Multi-user workflows route the record through technical and insurance verification.
4. **Contracting (DocuSign API & Visualforce):** Upon final approval, an Apex integration triggers DocuSign to generate a standard service agreement. Internal users can download a generated summary via a custom Visualforce page.
5. **Synchronization (MuleSoft):** Once signed, a Queueable Apex job fires to sync the finalized contractor profile to OpenGov EAM via a MuleSoft Anypoint endpoint.

## Contributing

Pull requests are welcome. For major changes, please open an issue first to discuss what you would like to change. Please ensure all Apex code is bulkified, optimized for SOQL limits, and backed by robust test classes generated via our `ContractorTestDataFactory`.

## License

[MIT](https://choosealicense.com/licenses/mit/)
