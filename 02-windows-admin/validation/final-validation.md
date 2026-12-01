# NorthStar IT Lab — Final Validation

## 1. Purpose

This document records the final validation of the NorthStar IT Lab Windows Administration environment.

The validation confirms that the core domain infrastructure, networking, Active Directory, Group Policy, PowerShell automation, service infrastructure, and administrative procedures were tested successfully.

---

## 2. Domain Validation

**Domain:** `northstar.lab`

**NetBIOS:** `NORTHSTAR`

**Primary Domain Controller:** `DC01.northstar.lab`

Validation command:

```
Get-ADDomain |
Select DNSRoot, NetBIOSName,PDCEmulator
```

Result:

```
DNSRoot       NetBIOSName PDCEmulator
-------       ----------- -----------
northstar.lab NORTHSTAR   DC01.northstar.lab
```

**Status:** PASS

---

## 3. DC01 Network Validation

DC01 was verified with:

- IP address: `192.168.50.10/24`
    
- Static IP configuration
    
- DNS provided locally by DC01
    
- DNS suffix: `northstar.lab`
    

**Status:** PASS

---

## 4. Core Windows Services

The following services were verified on DC01:

|Service|Status|Startup|
|---|---|---|
|NTDS|Running|Automatic|
|DNS|Running|Automatic|
|DHCP|Running|Automatic|
|Windows Server Backup Engine|Stopped|Manual|

The Windows Server Backup Engine being stopped is expected when no backup operation is currently running.

**Status:** PASS

---

## 5. DHCP Validation

Configured DHCP scope:

- Network: `192.168.50.0/24`
    
- Address range: `192.168.50.100` – `192.168.50.110`
    
- Subnet mask: `255.255.255.0`
    
- DHCP server: `192.168.50.10`
    

The scope was active and successfully provided addressing to CL01.

**Status:** PASS

---

## 6. Active Directory Structure

The following OU structure was verified:

```
NorthStar
├── Users
│   ├── HR
│   ├── Finance
│   ├── IT
│   ├── Sales
│   └── Operations
│
├── Computers
│   ├── Workstations
│   └── Servers
│
├── Groups
├── Service Accounts
└── Disabled Users
```

The environment contains the original departmental user accounts and associated security groups.

**Status:** PASS

---

## 7. Domain Client Validation

CL01 was verified as:

- Computer name: `CL01`
    
- Domain: `northstar.lab`
    
- Part of domain: `True`
    

The domain controller was successfully discovered using:

```
nltest /dsgetdc:northstar.lab
```

The command successfully located:

```
\\DC01.northstar.lab
```

with address:

```
192.168.50.10
```

**Status:** PASS

---

## 8. DNS Validation

DNS resolution was tested from CL01.

Validated records included:

```
northstar.lab
dc01.northstar.lab
```

Both resolved to:

```
192.168.50.10
```

`Resolve-DnsName` successfully resolved the domain and domain controller.

**Status:** PASS

---

## 9. Group Policy Validation

Applied Group Policy was checked on CL01 using:

```
gpresult /r
```

The following policies were applied:

- `NS-Password-Lockout`
    
- `Default Domain Policy`
    

The policies were applied from:

```
DC01.northstar.lab
```

The domain password and lockout configuration was also verified.

|Policy|Value|
|---|---|
|Minimum password length|12|
|Maximum password age|90 days|
|Password history|24|
|Password complexity|Enabled|
|Lockout threshold|5 attempts|
|Lockout duration|15 minutes|
|Observation window|15 minutes|

**Status:** PASS

> Note: The previously planned `NorthStar - WorkStation Security Baseline` GPO is not part of the final validated configuration and is therefore not claimed here.

---

## 10. PowerShell Script Validation

The following administrative scripts were tested on DC01.

### Disable-OffboardUser.ps1

Tested using:

```
C:\NorthStar\Scripts\Disable-OffboardUser.ps1 -Username "amehta"
```

The script produced `WhatIf` output confirming that the account would be disabled without actually modifying the account.

**Status:** PASS

### Get-LockedOutUsers.ps1

Executed successfully.

No locked-out users were returned during validation.

**Status:** PASS

### Get-InactiveAccounts.ps1

Tested using:

```
Get-InactiveAccounts.ps1 -DaysInactive 30
```

No matching inactive/never-logged-on accounts were returned according to the script's current logic.

**Status:** PASS

### Get-SystemHealth.ps1

Executed successfully and reported:

- Operating system information
    
- System uptime
    
- Disk information
    
- Non-running services
    
- Recent System event errors
    

No visible disk, service, or recent system-error rows were present in the recorded validation output.

**Status:** PASS

---

## 11. SOP Validation

Four administrative SOPs were tested using temporary test accounts where appropriate.

### SOP 1 — Join PC to Domain

Validated:

- Domain configuration
    
- DNS resolution
    
- Domain controller discovery
    
- Existing domain membership
    
- Computer account location
    
- `Add-Computer -OUPath` syntax
    
- Manual computer-object movement using `-WhatIf`
    

The actual rejoin operation was not performed because CL01 was already successfully joined to the domain.

**Status:** PASS

### SOP 2 — User Onboarding

Validated end-to-end:

1. Departmental OU
    
2. User creation
    
3. Security group membership
    
4. Domain authentication
    
5. HR share access
    
6. Write/Modify access
    
7. Cleanup
    

Temporary account successfully authenticated as:

```
northstar\sop.onboarding
```

The account successfully accessed and wrote to the HR share.

**Status:** PASS

### SOP 3 — User Offboarding

Validated:

1. User creation
    
2. Account disablement
    
3. Verification of disabled state
    
4. Movement to `Disabled Users`
    
5. `Disable-OffboardUser.ps1` WhatIf execution
    
6. Cleanup
    

**Status:** PASS

### SOP 4 — Password Reset

Validated:

1. Temporary user creation
    
2. Password reset
    
3. Domain authentication using the new password
    
4. Password metadata verification
    
5. Cleanup
    

Authentication succeeded as:

```
northstar\sop.pwreset
```

**Status:** PASS

---

## 12. Backup and Recovery Validation

Active Directory Recycle Bin was enabled and tested.

A temporary test user was:

1. Created
    
2. Deleted
    
3. Located in Deleted Objects
    
4. Restored
    
5. Verified as enabled and returned to the original IT OU
    

**Status:** PASS

A Windows Server System State backup was also successfully created on the dedicated `B:` backup volume.

Backup target:

```
B:
```

Backup log:

```
C:\WINDOWS\Logs\WindowsServerBackup\Backup-28-11-2026_11-42-45.log
```

**Status:** PASS

> Note: A full Active Directory restore from the System State backup was not performed. Only backup creation was validated.

---

## 13. SD01 Validation

SD01 was verified with:

- Ubuntu Server 26.04.1 LTS
    
- IP: `192.168.50.20`
    
- DNS: `192.168.50.10`
    
- Hostname: `sd01.northstar.lab`
    

Services verified:

- Apache — Active
    
- MariaDB — Active
    
- PHP — Installed
    
- GLPI — Installed and accessible locally
    

HTTP validation returned:

```
HTTP/1.1 200 OK
```

**Status:** PASS

---

## 14. Fault Troubleshooting Validation

The Windows Administration module included troubleshooting exercises covering:

- Account lockout
    
- Incorrect DNS server
    
- Incorrect default gateway
    
- SMB share permission problems
    
- NTFS permission problems
    

Each completed fault was documented with diagnosis, corrective action, and verification.

Completed faults:

- WIN-FAULT-01
    
- WIN-FAULT-02
    
- WIN-FAULT-03
    
- WIN-FAULT-04
    
- WIN-FAULT-05
    

Fault-06 was intentionally excluded from the final documentation because sufficient evidence was not retained.

---

## 15. Final Result

|Area|Result|
|---|---|
|Active Directory|PASS|
|DNS|PASS|
|DHCP|PASS|
|Domain Client|PASS|
|Group Policy|PASS|
|User & Group Management|PASS|
|File Shares & Permissions|PASS|
|PowerShell Automation|PASS|
|SOPs|PASS|
|AD Recycle Bin|PASS|
|System State Backup|PASS|
|SD01 Services|PASS|
|Fault Troubleshooting|PASS|

## Final Status

**NorthStar IT Lab — Windows Administration Module: VALIDATED**

The environment is functional and documented sufficiently for use as an entry-level Windows Administration / IT Support portfolio project.

The 3-minute demonstration recording was intentionally postponed and is not considered a blocker for the technical validation documented here.