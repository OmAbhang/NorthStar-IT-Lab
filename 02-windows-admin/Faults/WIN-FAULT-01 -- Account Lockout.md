- **Date:** 2026-11-26
    
- **GLPI ticket:** N/A — no GLPI ticket was created for this lab exercise
    
- **Environment:** DC01 + CL01 (snapshot both first)
    

## How to create the fault (safe, in your lab)

Logged in as the test user `NORTHSTAR\amehta` on CL01 and entered an incorrect password 5 times, matching the account lockout threshold configured by the W7 GPO.

## Symptom (user's words)

> I entered my password, but Windows says that the account is currently locked out and I cannot log in.

## Impact and priority

**Impact:** One domain user was unable to authenticate to the Windows domain.

**Urgency:** Medium — the affected user could not access the workstation or domain resources.

**Priority:** P2 — user access was unavailable, but the issue affected a single user and there was no evidence of a wider outage.

## Diagnosis

|Step|Command or action|What it told me|
|---|---|---|
|1|`Search-ADAccount -LockedOut` on DC01|Confirmed that `amehta` was locked out in Active Directory.|
|2|Opened **Event Viewer → Windows Logs → Security** on DC01 and filtered for Event ID `4740`|Confirmed that an account lockout event had been recorded.|
|3|Reviewed Event ID `4740`|Confirmed the locked account was `NORTHSTAR\amehta`.|
|4|Checked **Caller Computer Name** in Event ID `4740`|Identified `CL01` as the computer from which the failed authentication attempts originated.|
|5|`Unlock-ADAccount -Identity amehta` on DC01|Removed the account lockout.|
|6|`Search-ADAccount -LockedOut` on DC01|Returned no locked accounts, confirming that `amehta` was no longer locked.|
|7|Logged into CL01 as `NORTHSTAR\amehta` using the correct password|Confirmed successful authentication after remediation.|

## Root cause

The `amehta` domain account was locked after multiple incorrect password attempts from CL01.

The W7 account lockout policy was configured with an **account lockout threshold of 5 failed attempts**, which correctly triggered the lockout.

Event ID **4740** on DC01 confirmed that the caller computer was **CL01**.

## Fix

The account was unlocked from DC01 using:

```
Unlock-ADAccount -Identity amehta
```

The account was then verified with:

```
Search-ADAccount -LockedOut
```

No locked accounts were returned.

## Verification

The `amehta` account successfully logged into CL01 using the correct password after the account was unlocked.

This confirmed that the account lockout was successfully remediated.

## Prevention / KB article

- Verify account lockout events using **Event ID 4740** in the Domain Controller Security log.
    
- Check the **Caller Computer Name** to identify the source of failed authentication attempts.
    
- Use `Search-ADAccount -LockedOut` to quickly identify currently locked accounts.
    
- Maintain an appropriate account lockout policy through Group Policy.
    
- If repeated unexpected lockouts occur, investigate the source computer for cached credentials, mapped drives, scheduled tasks, services, or other processes using an outdated password.
    

**Related KB:** Account Lockout Troubleshooting — Event ID 4740

## Time taken and what I learned

**Time taken:** Not recorded.

### What I learned

- How Active Directory account lockouts work.
    
- How to confirm a locked account with `Search-ADAccount -LockedOut`.
    
- How Event ID **4740** identifies an account lockout.
    
- How the **Caller Computer Name** can identify the source of the failed authentication attempts.
    
- How to unlock a domain account using `Unlock-ADAccount`.
    
- How to verify the remediation by testing the user's actual domain login.
    
- The importance of investigating the source of a lockout before simply unlocking the account.