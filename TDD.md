# Technical Design Document

## Architecture Overview

- **Frontend (External):** Lightning Web Components (LWC) leveraging the Salesforce Lightning Design System (SLDS) hosted on **Experience Cloud**.
- **Frontend (Internal):** **Service Cloud** Console featuring custom LWC for high-efficiency triage, and a **Visualforce** page dedicated to rendering customized, downloadable PDF summaries of the signed contractor agreements.
- **Backend:** Apex (utilizing a **Trigger Handler Framework**, Queueable interfaces, Callouts), **Record-Triggered Flows**, **Salesforce Orchestrator**.
- **Integration Layer:** **MuleSoft Anypoint Platform** (acting as a secure proxy between Salesforce and OpenGov EAM), DocuSign REST API.
- **DevOps:** **Copado CI/CD** for release cycle management and version control.

## Security Model

- **Organization-Wide Defaults (OWD):** `Contractor__c` set to Private to restrict visibility across different city departments.
- **Profiles & Permission Sets:** Employs a Principle of Least Privilege (PoLP). Base object access granted via Profiles, with specialized permissions (e.g., Risk Management Approval, DocuSign API Access) granted via Permission Sets.
- **Guest User Security:** Employs specific Guest User Sharing Rules and utilizes `without sharing` carefully in specific Apex controllers to allow public contractors to securely create `Contractor__c` records without exposing internal data.
- **Integration Security:** Utilizes Salesforce Named Credentials to securely store MuleSoft authentication tokens. For DocuSign JWT authentication, utilizes Salesforce Certificate and Key Management combined with Custom Metadata (`DocuSign_Configuration__mdt`) to securely generate tokens, ensuring zero hardcoded credentials or private keys in Apex.

## Data Model

- **Object:** `Contractor__c`
  - `Status__c` - `Picklist` - Tracks onboarding phase (e.g., Pending Risk, Approved).
  - `Insurance_Expiration__c` - `Date` - Flags non-compliant vendors.
  - `EAM_Vendor_ID__c` - `Text` - Stores the external OpenGov EAM ID for synchronization.
- **Object:** `Project_Bid__c`
  - `Plan_Association__c` - `Lookup` - Links bids to master projects like the 5 Year Water Sewer and Pavement Plan.
  - `Amount__c` - `Currency` - Proposed bid cost.
- **Object:** `Error_Log__c`
  - `Class_Name__c`, `Method_Name__c`, `Exception_Message__c`, `Stack_Trace__c` - Used by the global error logging utility for independent developer troubleshooting.

_(Note: Data architecture is optimized for bulk operations to ensure SOQL query limits are respected during large Data Loader imports)._

## Components & Logic

- **`ContractorRegistrationForm` (LWC):**
  - Public-facing Experience Cloud component capturing vendor data.
  - Built adhering to SLDS best practices and `@salesforce/eslint-config-lwc`.

- **`DocuSignIntegrationService` (Apex):**
  - Handles REST callouts to DocuSign to generate and send envelopes based on the `Contractor__c` record.
  - Utilizes Apex JSON deserialization to parse DocuSign REST API responses.
  - _Note: A custom REST integration was chosen over the eSignature managed package to reduce managed package overhead and allow for highly customized payload structures._

- **`EAMVendorSync` (Queueable Apex):**
  - Asynchronously pushes newly approved `Contractor__c` records to OpenGov EAM via MuleSoft Anypoint to avoid blocking the main transaction.
  - Enforces PMD rulesets. Uses highly optimized SOQL queries to handle high data volumes.

- **Apex Trigger Handler Framework:**
  - Triggers (e.g., `ContractorTrigger`) are logic-less. They delegate operations to `ContractorTriggerHandler` to maintain Salesforce best practices regarding order of execution and code reusability.

## Error Handling & Logging

To streamline Tier 2 and Tier 3 support and empower developers to investigate issues independently, this project includes a centralized `ErrorLoggingUtility` Apex class.

- All API Callouts (MuleSoft/DocuSign) and DML operations are wrapped in `try/catch` blocks.
- Exceptions are serialized and inserted into the `Error_Log__c` custom object.
- This allows the development team to understand system-level failures, triage solutions, and solve problems proactively.

## Testing Strategy

The project rigorously adheres to a structured testing protocol to maintain code integrity:

- **Unit Testing:** Comprehensive Apex test classes utilizing `ContractorTestDataFactory` to generate robust mock data. Callouts utilize `HttpCalloutMock` (e.g., `DocuSignIntegrationServiceTest`) to achieve 90%+ code coverage. LWCs are tested locally using Jest.
- **Integration Testing:** Verification of endpoint connectivity, payload structures, and response handling between Salesforce, the MuleSoft Anypoint proxy, and DocuSign.
- **User Acceptance Testing (UAT):** Formal execution of UAT test plans with City stakeholders. Documented use cases include "Contractor uploads expired insurance," "Supervisor rejects technical review," and "Successful EAM synchronization." Test data for UAT is seeded using the Salesforce Data Loader.

## Deployment & Data Management

- Manage release cycles and deploy metadata to staging/production environments utilizing **Copado**.
- Utilize **Salesforce Data Loader** for the initial bulk ingestion and migration of legacy contractors.
