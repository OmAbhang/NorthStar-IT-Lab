**Date:** 21 November 2026  
**VMs:** DC01, CL01  
**Primary account:** `NORTHSTAR\Administrator`

## Objective

Configure department-based Windows file shares on DC01 using the AGDLP security model.

The objective was to ensure:

- Each department can access its own shared folder.
    
- Users cannot access other departments' folders.
    
- All authenticated users can access the Public share.
    
- Public is read-only for standard users.
    
- Share permissions and NTFS permissions work together.
    
- Access is controlled through Active Directory groups rather than individual user permissions.
    

## Lab Environment

|Component|Configuration|
|---|---|
|Domain|`northstar.lab`|
|File Server|`DC01`|
|File Share Root|`C:\Shares`|
|Client|`CL01`|
|Network|`192.168.50.0/24`|
|DC01 IP|`192.168.50.10`|

## Share Structure

```
C:\Shares
├── Finance
├── HR
├── IT
├── Operations
├── Public
└── Sales
```

## Security Model

The lab uses AGDLP:

```
User Account
    ↓
Global Group (GG-*)
    ↓
Domain Local Group (DL-Share-*)
    ↓
NTFS Permission
```

Department groups:

- `GG-HR` → `DL-Share-HR-RW`
    
- `GG-Finance` → `DL-Share-Finance-RW`
    
- `GG-IT` → `DL-Share-IT-RW`
    
- `GG-Sales` → `DL-Share-Sales-RW`
    
- `GG-Operations` → `DL-Share-Operations-RW`
    

Public access:

- Department Global Groups → `DL-Share-Public-R`
    

## Share Configuration

All six folders were published as SMB shares:

|Share|Path|
|---|---|
|HR|`C:\Shares\HR`|
|Finance|`C:\Shares\Finance`|
|IT|`C:\Shares\IT`|
|Sales|`C:\Shares\Sales`|
|Operations|`C:\Shares\Operations`|
|Public|`C:\Shares\Public`|

Share-level permission was configured as:

```
Everyone → Full Control
```

The restrictive security boundary is implemented through NTFS permissions.

## NTFS Permissions

Department shares use:

```
Administrators        → Full Control
SYSTEM                → Full Control
CREATOR OWNER         → Full Control
DL-Share-<Dept>-RW    → Modify
```

Public uses:

```
Administrators        → Full Control
SYSTEM                → Full Control
CREATOR OWNER         → Full Control
DL-Share-Public-R     → Read & Execute
```

NTFS inheritance was disabled on the share folders and inherited `NORTHSTAR\Users` permissions were removed.

## Result

The configuration successfully separates department access while allowing read-only access to Public.

Detailed testing and verification are documented in the following sections.

## Verification

### 1. SMB Share Verification

**VM:** DC01  
**Account:** `NORTHSTAR\Administrator`

The configured SMB shares were verified using PowerShell:

```
Get-SmbShare |
    Where-Object {$_.Name -in @("HR","Finance","IT","Sales","Operations","Public")} |
    Select-Object Name,Path
```

Expected and verified result:

```
Finance    C:\Shares\Finance
HR         C:\Shares\HR
IT         C:\Shares\IT
Operations C:\Shares\Operations
Public     C:\Shares\Public
Sales      C:\Shares\Sales
```

All six required SMB shares were present and pointed to the correct folders.

### 2. NTFS ACL Verification

The ACLs were checked on the department folders.

Example:

```
Get-Acl C:\Shares\HR |
    Select-Object -ExpandProperty Access
```

The department folders contained:

- `CREATOR OWNER` → Full Control
    
- `SYSTEM` → Full Control
    
- `Administrators` → Full Control
    
- Corresponding `DL-Share-<Dept>-RW` → Modify
    

The `NORTHSTAR\Users` inherited permissions were removed.

Public was verified separately:

```
Get-Acl C:\Shares\Public |
    Select-Object -ExpandProperty Access
```

`DL-Share-Public-R` had **Read & Execute** permissions only.

### 3. AGDLP Verification

The five department Global Groups were individually verified.

|Global Group|Members|Result|
|---|---|---|
|`GG-HR`|4|✅ Correct|
|`GG-Finance`|5|✅ Correct|
|`GG-IT`|4|✅ Correct|
|`GG-Sales`|5|✅ Correct|
|`GG-Operations`|7|✅ Correct|
|**Total**|**25**|**✅**|

The Domain Local Group mappings were also individually verified:

|Domain Local Group|Member|Result|
|---|---|---|
|`DL-Share-HR-RW`|`GG-HR`|✅|
|`DL-Share-Finance-RW`|`GG-Finance`|✅|
|`DL-Share-IT-RW`|`GG-IT`|✅|
|`DL-Share-Sales-RW`|`GG-Sales`|✅|
|`DL-Share-Operations-RW`|`GG-Operations`|✅|

This confirmed the intended AGDLP chain:

```
25 User Accounts
      ↓
5 Global Groups
      ↓
5 Domain Local Groups
      ↓
NTFS Modify Permissions
```

### 4. Functional Access Testing

Testing was performed from **CL01** using department users.

The following results were obtained:

|Test User|HR|Finance|IT|Sales|Operations|Public|
|---|---|---|---|---|---|---|
|`amehta` — HR|✅|❌|❌|❌|❌|✅|
|`vshah` — Finance|❌|✅|❌|❌|❌|✅|
|`ngupta` — IT|❌|❌|✅|❌|❌|✅|
|`fkhan` — Sales|❌|❌|❌|✅|❌|✅|
|`iqureshi` — Operations|❌|❌|❌|❌|✅|✅|

`✅` = Access allowed  
`❌` = Access denied

This confirmed that users could access their own department share, were denied access to other department shares, and could access Public.

### 5. Write Access Testing

Write operations were tested on department shares.

Examples:

- HR user `amehta` created and renamed an HR test file.
    
- IT user `ngupta` created and renamed an IT test file.
    
- Sales user `fkhan` created and renamed a Sales test file.
    
- Operations user `iqureshi` created and renamed an Operations test file.
    

These tests confirmed that the corresponding department users received effective **Modify** access.

### 6. Public Read-Only Testing

The Public share was tested using an HR user.

The user could access:

```
\\DC01\Public
```

However, attempting to create a file resulted in:

```
Destination Folder Access Denied
```

This confirmed that Public provides read access without granting standard users write permission.

## Final W5 Result

W5 — File Shares and Permissions was completed successfully.

The lab now demonstrates:

- SMB share creation
    
- Share-level permissions
    
- NTFS permissions
    
- Permission inheritance control
    
- AGDLP
    
- Department-based access control
    
- Read-only shared resources
    
- Cross-department access isolation
    
- Functional permission testing
    
- PowerShell-based verification
    

**Status: COMPLETE ✅**