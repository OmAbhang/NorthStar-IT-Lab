**Period:** 23–25 November 2026  
**VMs:** DC01, CL01  
**Domain:** `northstar.lab`

---

## Objective

Implement and verify Group Policy in the NorthStar IT Lab.

The W7 work covers:

- Domain password and account lockout policy
    
- Department-based network drive mappings
    
- Security-group-based targeting
    
- Client-side GPO verification
    
- Functional access testing
    

---

# 1. GPO - NS-Password-Lockout

## Purpose

Apply a centralized domain password and account lockout policy.

### GPO Configuration

**GPO:** `NS-Password-Lockout`

**Linked to:** `northstar.lab`

### Password Policy

|Setting|Value|
|---|---|
|Enforce password history|24 passwords|
|Maximum password age|90 days|
|Minimum password age|1 day|
|Minimum password length|12 characters|
|Password complexity|Enabled|
|Reversible encryption|Disabled|

### Account Lockout Policy

|Setting|Value|
|---|---|
|Account lockout threshold|5 invalid attempts|
|Account lockout duration|15 minutes|
|Reset lockout counter after|15 minutes|
|Administrator account lockout|Enabled|

### Verification

On DC01:

```
Get-ADDefaultDomainPasswordPolicy |
    Select-Object MinPasswordLength,MaxPasswordAge,MinPasswordAge,PasswordHistoryCount,
                  ComplexityEnabled,LockoutThreshold,LockoutDuration,LockoutObservationWindow
```

Verified values:

- Minimum password length = 12
    
- Maximum password age = 90 days
    
- Minimum password age = 1 day
    
- Password history = 24
    
- Complexity = True
    
- Lockout threshold = 5
    
- Lockout duration = 15 minutes
    
- Lockout observation window = 15 minutes
    

On CL01:

```
gpupdate /force
gpresult /r
```

`NS-Password-Lockout` was shown as an applied Computer GPO.

---

# 2. GPO - NS-Drive-Maps

## Purpose

Automatically map department file shares according to the user's security-group membership.

**GPO:** `NS-Drive-Maps`

**Linked to:** `NorthStar\Users`

Configuration was performed under:

`User Configuration → Preferences → Windows Settings → Drive Maps`

## Drive Mapping Configuration

|Drive|Share|Targeting|Reconnect|
|---|---|---|---|
|H:|`\\DC01\HR`|`NORTHSTAR\GG-HR`|Yes|
|F:|`\\DC01\Finance`|`NORTHSTAR\GG-Finance`|Yes|
|I:|`\\DC01\IT`|`NORTHSTAR\GG-IT`|Yes|
|S:|`\\DC01\Sales`|`NORTHSTAR\GG-Sales`|Yes|
|O:|`\\DC01\Operations`|`NORTHSTAR\GG-Operations`|Yes|
|P:|`\\DC01\Public`|Everyone|Yes|

Department mappings use **Item-level targeting** based on the corresponding Global Security Group.

Public has no item-level targeting and is therefore mapped for all users within the linked OU.

---

# 3. GPO Client Verification

## Initial Test

Testing was first attempted with:

`NORTHSTAR\Administrator`

`gpresult /r` showed:

```
USER SETTINGS
Applied Group Policy Objects
    N/A
```

The reason was that the Administrator account is located in the default:

`CN=Users`

container rather than the:

`NorthStar\Users`

OU where `NS-Drive-Maps` is linked.

The Administrator account was therefore not used for the functional drive-mapping test.

---

# 4. Functional Drive-Mapping Tests

## HR User

**User:** `NORTHSTAR\amehta`

Expected:

- H: → `\\DC01\HR`
    
- P: → `\\DC01\Public`
    

Result:

- H: mapped successfully
    
- P: mapped successfully
    
- Other department drives were not mapped
    

PowerShell verification:

```
Get-PSDrive -PSProvider FileSystem
```

Confirmed:

```
H  \\DC01\HR
P  \\DC01\Public
```

---

## Finance User

**User:** `NORTHSTAR\vshah`

Result:

- F: → `\\DC01\Finance` ✅
    
- P: → `\\DC01\Public` ✅
    
- Other department drives were not mapped
    

---

## IT User

**User:** `NORTHSTAR\ngupta`

Result:

- I: → `\\DC01\IT` ✅
    
- P: → `\\DC01\Public` ✅
    
- Other department drives were not mapped
    

---

## Sales User

**User:** `NORTHSTAR\fkhan`

Result:

- S: → `\\DC01\Sales` ✅
    
- P: → `\\DC01\Public` ✅
    
- Other department drives were not mapped
    

---

## Operations User

**User:** `NORTHSTAR\iqureshi`

Result:

- O: → `\\DC01\Operations` ✅
    
- P: → `\\DC01\Public` ✅
    
- Other department drives were not mapped
    

---

# 5. Public Share Read-Only Verification

Testing was performed as:

`NORTHSTAR\iqureshi`

The user could access:

`P: → \\DC01\Public`

Attempting to create a new text file resulted in:

**Destination Folder Access Denied**

This confirms that:

- The Public drive is successfully mapped.
    
- Users can access the Public share.
    
- The existing NTFS permissions from W5 correctly prevent users from writing to Public.
    

---

# 6. W7 Status

### Completed

- Created `NS-Password-Lockout`
    
- Configured password policy
    
- Configured account lockout policy
    
- Verified effective AD password policy
    
- Created `NS-Drive-Maps`
    
- Configured HR drive mapping
    
- Configured Finance drive mapping
    
- Configured IT drive mapping
    
- Configured Sales drive mapping
    
- Configured Operations drive mapping
    
- Configured Public drive mapping
    
- Verified HR targeting
    
- Verified Finance targeting
    
- Verified IT targeting
    
- Verified Sales targeting
    
- Verified Operations targeting
    
- Verified Public read-only behavior
    

## Current Result

The NorthStar lab successfully applies centralized Group Policy and automatically maps department-specific SMB shares based on Active Directory security-group membership.

This demonstrates practical use of:

- Group Policy Management
    
- Group Policy Preferences
    
- Item-level targeting
    
- Active Directory security groups
    
- SMB network shares
    
- NTFS permissions
    
- AGDLP-based access control
    
- Client-side GPO troubleshooting and verification