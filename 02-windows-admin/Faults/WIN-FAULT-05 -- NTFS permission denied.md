# FAULT-05: NTFS permission denied

- **Date:** 2026-11-26
    
- **Environment:** CL01 on lab-net
    
- **Sprint / project:** 00-foundations
    

## How to create the fault

Created `C:\Data\Private` on CL01 and deliberately added an explicit NTFS deny entry for the standard test user `NORTHSTAR\amehta`.

The fault was created with:

```
icacls "C:\Data\Private" /deny "NORTHSTAR\amehta:(OI)(CI)(F)"
```

This caused `amehta` to receive no effective access to the folder.

## Symptom (in the user's words)

> "I can open the computer normally, but when I try to open the Private folder, Windows says I don't have permission to access it."

## Impact and priority

- **Impact:** The affected user could not access the required local folder.
    
- **Urgency:** Medium
    
- **Priority:** P2
    

## Diagnosis steps

|Step|Command or action|What it told me|
|---|---|---|
|1|Logged in as `NORTHSTAR\amehta` and attempted to open `C:\Data\Private`|Confirmed the user received an Access Denied / permission error.|
|2|`Properties → Security → Advanced → Effective Access` for `NORTHSTAR\amehta`|All effective permissions were denied and access was limited by File Permissions.|
|3|`icacls "C:\Data\Private"`|Confirmed an explicit `NORTHSTAR\amehta:(OI)(CI)(N)` entry was present.|
|4|Reviewed the NTFS ACL|Confirmed the explicit deny was overriding the user's inherited permissions.|

## Root cause

An explicit NTFS **Deny** permission had been assigned to `NORTHSTAR\amehta` on `C:\Data\Private`.

Although the folder also had inherited permissions such as `Authenticated Users:(M)`, the explicit deny prevented `amehta` from receiving effective access.

The effective access check confirmed that the user's permissions were blocked by the file-system permissions.

## Fix applied

Removed the explicit deny entry:

```
icacls "C:\Data\Private" /remove:d "NORTHSTAR\amehta"
```

Then granted `amehta` Modify permission:

```
icacls "C:\Data\Private" /grant "NORTHSTAR\amehta:(OI)(CI)(M)"
```

Verified the resulting ACL with:

```
icacls "C:\Data\Private"
```

The resulting ACL contained:

```
NORTHSTAR\amehta:(OI)(CI)(M)
```

## Verification

Logged in as `NORTHSTAR\amehta` and successfully opened:

```
C:\Data\Private
```

The folder opened without an Access Denied error, confirming that the NTFS permission issue was resolved.

### Evidence

- `access-denied.png` — demonstrates the original permission problem.
    
- `effective-access.png` — demonstrates that `amehta` had no effective permissions and that access was limited by File Permissions.
    
- `access-restored.png` — demonstrates successful access after correcting the NTFS permissions.
    

## Prevention / related KB article

**KB — NTFS Permission Denied**

When a user cannot access a Windows folder:

1. Confirm the affected user and the exact resource.
    
2. Check the folder's **Security → Advanced → Effective Access**.
    
3. Use `icacls` to inspect the actual NTFS ACL.
    
4. Look specifically for explicit **Deny** entries.
    
5. Remove unnecessary deny permissions.
    
6. Grant the minimum required permission, such as Read or Modify.
    
7. Test access again using the affected user's account.
    

Avoid changing permissions blindly. Diagnose the effective access and ACL first.

## Time taken

**Approximately 30–40 minutes**, including recreating the fault cleanly after the initial attempt and performing diagnosis and verification.

## What I learned

- NTFS permissions directly control access to local Windows folders.
    
- An explicit **Deny** can override otherwise available permissions.
    
- **Effective Access** is useful for determining what a specific user can actually do with a resource.
    
- `icacls` provides a command-line view of the NTFS ACL.
    
- Troubleshooting should identify the specific permission causing the denial before changing the ACL.
    
- Permissions should be restored with the minimum access required rather than granting unnecessary Full Control.