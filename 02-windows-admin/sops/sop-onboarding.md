# SOP: New employee onboarding

- **Purpose:** Create a standard account and workstation access for a new hire.
- **Scope:** NorthStar Logistics, domain northstar.lab
- **Owner:** [FILL]  **Last updated:** [FILL]

> This is a DRAFT. Follow it in your lab, fix anything that does not match reality, and add screenshots.

## Prerequisites
- Approved ticket; rights to do the task; [FILL]

## Steps
1. Receive an approved request (ticket) from HR with name, department, title, start date, manager.
2. Open ADUC or run `scripts/New-BulkUsers.ps1` with a one-row CSV (use -WhatIf first).
3. Confirm the user is in the correct OU and GG-<Department> group.
4. Add to extra groups only if the manager approved in the ticket.
5. Deliver the initial password through an approved secure channel (never in the ticket text); user must change it at first logon.
6. Prepare the workstation and join it to the domain (see sop-join-pc-to-domain.md).
7. Log on as the new user on the workstation to verify drive maps and policies.
8. Record asset assignment in GLPI, close the ticket after the user confirms.

## Verification
[FILL: what you check to prove it worked]

## Rollback
Run `Disable-OffboardUser.ps1` if created in error; delete only after approval.

## Notes / known issues
[FILL]
