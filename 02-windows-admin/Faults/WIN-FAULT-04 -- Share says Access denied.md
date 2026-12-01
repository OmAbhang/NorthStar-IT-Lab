- **Date:** 2026-11-26
    
- **GLPI ticket:** N/A
    
- **Environment:** DC01 + CL01 (lab environment)
    

## How to create the fault

A user was removed from their department `GG-*` security group while the corresponding `GG-*` group remained a member of the `DL-Share-*` group.

For this fault:

- User: `amehta`
    
- Department group: `GG-HR`
    
- Share group: `DL-Share-HR-RW`
    
- Share: `\\DC01\HR`
    

The user `amehta` was removed from `GG-HR`.

## Symptom (user's words)

> "I can log in, but when I try to open the HR shared folder, I get Access denied."

## Impact and priority

The affected user could log in normally but could not access the HR departmental file share required for their work.

**Priority:** P2 — user access to a required departmental resource was unavailable.

## Diagnosis

|Step|Command or action|What it told me|
|---|---|---|
|1|`Get-ADPrincipalGroupMembership amehta \| Select-Object Name`|`amehta` was only a member of `Domain Users`; the expected `GG-HR` membership was missing.|
|2|`Get-ADGroupMember "DL-Share-HR-RW"`|`GG-HR` was still correctly assigned to `DL-Share-HR-RW`.|
|3|`Get-Acl "C:\Shares\HR" \| Select-Object -ExpandProperty Access`|The HR folder had `Modify` permission assigned to `NORTHSTAR\DL-Share-HR-RW`.|
|4|`Get-ADGroupMember "GG-HR"`|`amehta` was absent from `GG-HR`, confirming the broken membership path.|

The permission path was therefore:

`amehta` → `GG-HR` → `DL-Share-HR-RW` → HR folder

The ACL itself was correctly configured; the user's membership in the source security group was the problem.

## Root cause

`amehta` had been removed from the `GG-HR` security group.

Because `GG-HR` remained a member of `DL-Share-HR-RW`, the share permissions were still correctly configured, but `amehta` no longer received those permissions through the intended group-membership chain.

The user's existing logon token also did not contain the restored group membership until the user logged off and logged back on.

## Fix

Restored `amehta` to the `GG-HR` security group:

```
Add-ADGroupMember -Identity "GG-HR" -Members "amehta"
```

Verified the membership:

```
Get-ADPrincipalGroupMembership amehta | Select-Object Name
```

The result showed:

- `Domain Users`
    
- `GG-HR`
    

The user then signed out and signed back in on CL01 so that the new group membership was reflected in the logon token.

## Verification

After signing back in as `NORTHSTAR\amehta`, the user successfully opened:

```
\\DC01\HR
```

The HR share contents were accessible, confirming that the permission issue was resolved.

### Evidence

- `share-access-denied.png` — demonstrates the original access-denied symptom.
    
- `group-membership-diagnosis.png` — demonstrates the missing `GG-HR` membership and correct `DL-Share-HR-RW` membership.
    
- `share-access-restored.png` — demonstrates successful access after restoring the group membership and refreshing the user's logon token.
    

## Prevention / KB article

**KB — Department Share Access Denied**

When a domain user receives Access Denied on a departmental share:

1. Confirm the user is a member of the correct `GG-*` department group.
    
2. Confirm the `GG-*` group is a member of the corresponding `DL-Share-*-RW` group.
    
3. Check the NTFS ACL on the target folder.
    
4. Remember that recently changed AD group membership may not appear in the user's current logon token.
    
5. Have the user sign out and sign back in after restoring group membership.
    
6. Retest the share using the UNC path.
    

The lab follows the AGDLP model:

`User → Global Group → Domain Local Group → Resource Permission`

## Time taken and what I learned

**Time taken:** Approximately 15–20 minutes.

**What I learned:**

- Share access can fail even when the NTFS ACL is configured correctly.
    
- Group membership is an important part of the Windows authorization path.
    
- The user's logon token contains the security group memberships used for authorization.
    
- After changing AD group membership, the user may need to log off and back on before the new permissions take effect.
    
- Troubleshooting should verify the complete permission chain rather than changing NTFS permissions immediately.
    
- The AGDLP model provides a structured way to manage access to departmental resources.