# SOP: Password reset

- **Purpose:** Reset a forgotten password safely.
- **Scope:** NorthStar Logistics, domain northstar.lab
- **Owner:** [FILL]  **Last updated:** [FILL]

> This is a DRAFT. Follow it in your lab, fix anything that does not match reality, and add screenshots.

## Prerequisites
- Approved ticket; rights to do the task; [FILL]

## Steps
1. Verify identity with at least two independent facts (employee ID, manager, call-back to number on file). Document how you verified.
2. In ADUC: right-click user > Reset Password; set a temporary password; tick 'User must change password at next logon'. Or `Set-ADAccountPassword -Identity <sam> -Reset` then `Set-ADUser -Identity <sam> -ChangePasswordAtLogon $true`.
3. If the account is locked, unlock it (`Unlock-ADAccount`).
4. Give the temporary password through an approved channel (voice, not email/ticket text).
5. Ask the user to log on and change it; confirm success.
6. Close the ticket with the verification method recorded.

## Verification
[FILL: what you check to prove it worked]

## Rollback
Not applicable. If identity cannot be verified, refuse and escalate.

## Notes / known issues
[FILL]
