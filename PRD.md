# Product Requirements Document

## Executive Summary

This project replaces the slow, paper-based contractor onboarding process with a fast, digital portal. It ensures the municipality only works with verified, insured contractors and automatically syncs their data to our internal asset systems, saving hours of manual data entry and improving visibility for Public Works and Risk Management.

## Goal

- **What:** An end-to-end Salesforce application to automate the vetting, approval, and contract signing process for external infrastructure contractors.
- **Why:** Replaces manual paperwork and fragmented approvals for multi-asset initiatives like the PW - 5 Year Water Sewer and Pavement Plan, ensuring vendors are compliant and securely synced to OpenGov EAM.

## Requirements

### Must Have

- **Experience Cloud Portal:** A self-service portal for external contractors to submit intake forms, upload insurance documentation, and view onboarding status.
- **Service Cloud Console:** Optimized Lightning Record Pages and queues for internal teams to review contractor applications efficiently.
- **Salesforce Flows & Salesforce Orchestrator:** Declarative automation utilizing Record-Triggered Flows to replace legacy Process Builders/Workflows, and Salesforce Orchestrator for complex, multi-user approvals across different departments.
- **Proactive System Error Handling & Logging:** A proactive error-logging framework that captures backend integration failures, allowing the IT/Development team to triage and resolve technical support cases before users report them.
- **DocuSign API Integration:** Automated generation and dispatch of standard service agreements upon technical approval.
- **MuleSoft API Integration:** Apex callouts routed through a MuleSoft Anypoint Platform proxy to securely sync approved contractor profiles into the OpenGov EAM environment.
- **Comprehensive Testing Strategy:** A formalized Quality Assurance strategy encompassing unit, integration, and User Acceptance Testing (UAT), utilizing automated test data to ensure deployment reliability.

### Nice to Have

- **CRM Analytics Dashboards:** High-level visualizations for city leadership to track contractor bottleneck times in the approval pipeline.

## User Flow

1. **Intake:** Contractor submits their business and insurance details via an Experience Cloud LWC form.
2. **Review:** Salesforce Flows and Salesforce Orchestrator route the record to Risk Management for insurance verification, then to Public Works for technical approval via the Service Cloud console.
3. **Contract:** DocuSign API automatically sends a contract upon Orchestrator step completion. Staff can generate a customized Visualforce PDF summary of the agreement.
4. **Integration:** Upon signature receipt, a Queueable Apex Trigger fires, calling a MuleSoft endpoint to create/update the vendor profile in OpenGov EAM.
5. **UAT & Validation:** The entire flow is validated by business stakeholders in a UAT sandbox utilizing formal test plans and data migrated via the Data Loader.
