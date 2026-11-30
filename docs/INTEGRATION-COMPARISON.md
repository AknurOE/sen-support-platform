# Repository comparison and transfer

**30 November 2026.** Team baseline [AknurOE/sen-support-platform at e8770c0](https://github.com/AknurOE/sen-support-platform/tree/e8770c0). Implementation source [Luun0/demo-v1 at 529cdb6](https://github.com/Luun0/demo-v1/tree/529cdb6).

| Area | Team baseline | Implementation selected for the local integration |
|---|---|---|
| Scope and evidence | Proposal, SRS, allocation, research evidence, architecture, access matrix and verification plan | Keep the team's documents. Add implementation ADRs and the runnable demonstration instructions. |
| API and persistence | Go module and domain draft, initial OpenAPI, Compose skeleton | Go 1.26 HTTP handlers, application use cases, PostgreSQL adapters and four migrations. Add the implemented OpenAPI operations and regenerate the client types. |
| Frontend | Prototype with app-wide local state | Use the React 19 client connected to the actual API. Keep the role views, accessible dialogs, schedule, diary, audit events, localization, and public landing page. |
| Access rules | Parent and Specialist require a relationship. Admin views child metadata only. | Keep relationship checks and primary Parent or Admin assignment management. Restrict Admin child profile responses to ID and record timestamps and display a child ID in the dashboard. |
| Audit and checks | Design and planned verification | Use executable checks against PostgreSQL and a browser. Audit retention runs with the operator database role. The application role can read and append audit events. |
| Deployment | Team Compose skeleton | Use local Compose configuration and a separate database for verification. Public deployment configuration, hosted database settings and old verification evidence stay out of the transfer. |

## Review decisions

- Treat ID and timestamps as the initial Admin profile metadata allowlist. Aknur should confirm that interpretation and review which names are exposed by the separate team directory endpoint.
- Review the demo's additional operations against the SRS. Examples include password recovery, the specialist directory, and diary entry deletion. The public feature scope remains subject to team review.
- Review the documented request requirement for Admin export and deletion. The API denies Admin content export and supports privileged child deletion. A documented Admin request workflow still needs a decision.
- Password reset token flow exists. Delivery by email, field encryption, performance reproduction, user testing and the legal/hosting review are open.
- Confirm the source reuse approval before onward publication. Preserve the copyright notice and credit the demo snapshot. The notice contains no general redistribution grant.
