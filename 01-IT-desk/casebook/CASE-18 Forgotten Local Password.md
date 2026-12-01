- **Date:** 2026-11-10
    
- **GLPI ticket number:** Not yet assigned
    
- **Environment:** CL01
    
- **Snapshot:** `S1-8-CASE-18-before-local-password`
    
- **Result:** PASS
    

## How to create the problem

Created a local standard user named `labuser` on CL01 and simulated a forgotten-password scenario.

The recovery was performed from an elevated administrator session using Windows' built-in `net user` command.

No offline password cracking or credential-extraction tools were used.

## Symptom (user's words)

> “I forgot my local Windows password and can't sign in.”

## Impact / urgency / priority

- **Impact:** Low
    
- **Urgency:** Medium
    
- **Priority:** P3
    

## Tools to use

```
net user labuser "<temporary-password>"
net user labuser /logonpasswordchg:yes
```

The password reset and forced password-change workflow were performed from an elevated administrator session.

## Diagnosis steps

|Step|Command or action|What it told me|
|---|---|---|
|1|Created local account `labuser` with `net user labuser "TempPassw0rd!" /add`|Confirmed a local standard user could be created for the controlled exercise.|
|2|Ran `net user labuser`|Confirmed `labuser` was active, required a password, and belonged to the local `Users` group.|
|3|Reset the password with `net user labuser "NewTempPassw0rd!"`|Confirmed an administrator can reset the local user's password without knowing the previous password.|
|4|Ran `net user labuser /logonpasswordchg:yes`|Configured the account so the user must change the temporary password at the next logon.|
|5|Attempted to sign in as `.\labuser` using the temporary password|Windows displayed: **“The user's password must be changed before signing in.”**|
|6|Changed the temporary password during the Windows sign-in workflow|Confirmed the password-change requirement was enforced successfully.|
|7|Signed out and restored `S1-8-CASE-18-before-local-password`|Removed the test account and returned CL01 to its pre-exercise state.|

## Root cause

The user could not authenticate because the local account password was considered unknown/lost.

In the controlled lab exercise, the administrator recovered access by resetting the local account password and requiring a password change at the next logon.

## Fix

From an elevated administrator session:

1. Reset the local user's password using `net user`.
    
2. Configure the account to require a password change at the next logon.
    
3. Have the user authenticate with the temporary password.
    
4. Allow Windows to force the user to choose a new password.
    

## Verification

Verification was successful.

Windows explicitly displayed:

> **“The user's password must be changed before signing in.”**

The temporary password was accepted and Windows then allowed `labuser` to set a new password successfully.

The exercise was subsequently cleaned up by restoring:

`S1-8-CASE-18-before-local-password`

Therefore, the test account and password changes were removed from the working CL01 state.

## KB article to link

**KB-ACCOUNT-001 — Windows Local Account Password Reset and Recovery**

Recommended coverage:

- Local vs domain account identification
    
- Safe password-reset procedure
    
- `net user` usage
    
- Temporary passwords
    
- Forced password change at next logon
    
- Verification
    
- Security considerations and escalation boundaries
    

## Time taken / what I learned

**Time taken:** Approximately 10–15 minutes.

**What I learned:**

- A local Windows account can be recovered by an authorized administrator without knowing the previous password.
    
- `net user` can be used for controlled local account administration.
    
- A temporary password can be combined with a forced password change at next logon.
    
- The Windows sign-in screen provides direct evidence when a password change is required.
    
- Password recovery should use authorized administrative procedures rather than offline password-cracking techniques.
    
- The recovery procedure should always be verified from the user's actual sign-in path and the lab should be restored afterward.