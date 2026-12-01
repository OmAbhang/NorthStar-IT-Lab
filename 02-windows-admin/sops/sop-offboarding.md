# SOP: Employee offboarding

- **Purpose:** Safely disable access when someone leaves.
- **Scope:** NorthStar Logistics, domain northstar.lab
- **Owner:** [FILL]  **Last updated:** [FILL]

> This is a DRAFT. Follow it in your lab, fix anything that does not match reality, and add screenshots.

## Prerequisites
- Approved ticket; rights to do the task; [FILL]

## Steps
1. Receive an approved offboarding ticket with the last working day.
2. Run `scripts/Disable-OffboardUser.ps1 -Identity <sam> -Reason '<ticket id>' -WhatIf` and read the output.
3. Run it for real. Confirm: account disabled, groups removed, moved to Disabled Users, description stamped.
4. Check the log file (it records previous groups and OU for rollback).
5. Collect devices and update the GLPI asset records.
6. Decide with the manager what happens to files and mailbox; document it.
7. After the retention period defined by policy, delete the account (separate approved ticket).

## Verification
[FILL: what you check to prove it worked]

## Rollback
Re-enable the account, move it back to its OU and re-add groups listed in the log.

## Notes / known issues
[FILL]
