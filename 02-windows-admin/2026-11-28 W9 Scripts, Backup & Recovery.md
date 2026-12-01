
**Date:** 28 November 2026  
**Environment:** NorthStar IT Lab  
**Domain:** `northstar.lab`  
**Primary Server:** DC01  
**Client:** CL01

---

## Objective

The goal of W9 was to practice basic Windows Server administration automation, Active Directory recovery, and system-state backup.

Tasks completed:

- PowerShell administration scripts
    
- Safe script testing with `-WhatIf`
    
- Active Directory Recycle Bin
    
- Deleted-user recovery
    
- Windows Server Backup
    
- Active Directory System State backup
    
- Script modification practice
    

---

# 1. PowerShell Administration Scripts

Scripts were stored in:

```
C:\NorthStar\Scripts
```

## 1.1 Disable-OffboardUser.ps1

Purpose: safely simulate disabling a user account during an offboarding process.

The script uses:

```
Disable-ADAccount -Identity $user -WhatIf
```

Tested against:

```
amehta
```

The `-WhatIf` output confirmed that the operation would modify the intended account without actually disabling it.

**Result:** PASS

**Important:** The test account was not actually disabled.

---

## 1.2 Get-LockedOutUsers.ps1

Purpose: identify currently locked-out Active Directory users.

The script queries all domain users and checks the `LockedOut` property.

Test result:

```
No currently locked-out users found.
```

**Result:** PASS

---

## 1.3 Get-InactiveAccounts.ps1

Purpose: identify enabled Active Directory accounts that have not logged on within a specified number of days.

Example test:

```
C:\NorthStar\Scripts\Get-InactiveAccounts.ps1 -DaysInactive 30
```

The script executed successfully.

No matching inactive accounts were returned during the test.

**Result:** PASS

The script was subsequently modified as practice to also identify accounts that have never logged on.

---

## 1.4 Get-SystemHealth.ps1

Purpose: provide a basic health check for the Windows Server.

The script checks:

- Operating system information
    
- Last boot time
    
- Disk space
    
- Non-running services
    
- Recent System event-log errors
    

Tested on:

```
DC01
```

Observed system information:

```
OS: Microsoft Windows Server 2025 Standard Evaluation
Version: 10.0.26100
Computer: DC01
```

The script executed successfully.

**Result:** PASS

---

# 2. Active Directory Recycle Bin

## 2.1 Enable Recycle Bin

The Active Directory Recycle Bin feature was initially checked and found to be disabled.

It was then enabled for:

```
northstar.lab
```

The feature was subsequently verified through Active Directory.

**Result:** PASS

> Note: Enabling the AD Recycle Bin is an irreversible forest-level configuration change.

---

## 2.2 Create Test User

A temporary test account was created:

```
Name: Recycle Bin Test User
Username: recycle.test
OU: IT
Enabled: True
```

A password satisfying the domain password policy was used.

---

## 2.3 Delete Test User

The test account was deleted using:

```
Remove-ADUser -Identity "recycle.test" -Confirm:$false
```

Normal AD user lookup no longer returned the account.

**Result:** PASS

---

## 2.4 Locate Deleted Object

The deleted object was located using:

```
Get-ADObject -Filter 'SamAccountName -eq "recycle.test"' -IncludeDeletedObjects
```

The object was found in:

```
CN=Deleted Objects
```

**Result:** PASS

---

## 2.5 Restore Test User

The deleted object was restored using its ObjectGUID.

After restoration, the account was verified:

```
Name: Recycle Bin Test User
Username: recycle.test
OU: IT
Enabled: True
```

The account returned to its original OU.

**Result:** PASS

### Recovery Validation

This successfully demonstrated the basic Active Directory Recycle Bin workflow:

```
Create User
    ↓
Delete User
    ↓
Locate Deleted Object
    ↓
Restore User
    ↓
Verify User
```

---

# 3. Windows Server Backup

## 3.1 Add Backup Disk

A second virtual disk was added to DC01.

Disk configuration:

```
Disk: 1
Size: ~20 GB
Partition Style: GPT
Status: Online
```

---

## 3.2 Configure Backup Volume

The disk was initialized and formatted as NTFS.

Backup volume:

```
Drive: B:
Label: AD-Backup
File System: NTFS
Size: ~19.98 GB
```

The volume was verified as healthy.

**Result:** PASS

---

## 3.3 Install Windows Server Backup

Windows Server Backup was installed using:

```
Install-WindowsFeature Windows-Server-Backup
```

Installation result:

```
Success: True
Exit Code: Success
Restart Required: No
```

**Result:** PASS

---

# 4. System State Backup

A System State backup of DC01 was created on the dedicated backup volume.

Command used:

```
wbadmin start systemstatebackup -backuptarget:B: -quiet
```

The backup operation completed successfully.

Final result:

```
The backup operation successfully completed.
The backup of the system state successfully completed.
```

Backup log:

```
C:\WINDOWS\Logs\WindowsServerBackup\Backup-28-11-2026_11-42-45.log
```

**Result:** PASS

### Backup Scope

The System State backup provides important recovery data for the domain controller, including Active Directory-related system state.

---

# 5. Recovery Testing Scope

The following recovery operation **was tested**:

- Active Directory Recycle Bin deletion and restoration of a test user.
    

The following recovery operation **was NOT tested**:

- Full Active Directory/System State restoration from the Windows Server Backup.
    

This distinction is important because performing an actual domain-controller System State restore is an advanced recovery procedure and was outside the scope of this milestone.

---

# 6. W9 Results

|Area|Result|
|---|---|
|PowerShell administration scripts|PASS|
|Safe `-WhatIf` testing|PASS|
|Locked-out account detection|PASS|
|Inactive account detection|PASS|
|System health script|PASS|
|AD Recycle Bin|PASS|
|Deleted user recovery|PASS|
|Backup disk configuration|PASS|
|Windows Server Backup installation|PASS|
|System State backup|PASS|
|System State restore testing|NOT TESTED|

---

# 7. Skills Demonstrated

This milestone demonstrated practical experience with:

- PowerShell automation
    
- Active Directory administration
    
- Safe administrative testing
    
- User account lifecycle management
    
- AD Recycle Bin
    
- Deleted-object recovery
    
- Windows Server Backup
    
- System State backup
    
- Basic Windows Server health monitoring
    
- Recovery planning and documentation
    

---

# Milestone Status

**W9 — COMPLETED ✅**

The planned W9 tasks were completed and validated. No additional W9 lab work is required.