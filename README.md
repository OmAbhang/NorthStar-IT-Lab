# NorthStar IT Lab

A self-built Windows Administration and IT infrastructure lab designed to simulate a small business environment and provide hands-on practice with **Active Directory, DNS, DHCP, Group Policy, Windows administration, file permissions, PowerShell automation, troubleshooting, backup/recovery, and IT service management**.

The lab is built primarily with VMware Workstation Pro and uses Windows Server, Windows 11, and Ubuntu Server.

---

## 1. Project Goals

NorthStar IT Lab was created to develop practical skills for entry-level roles such as:

- Junior Windows Administrator
    
- IT Support / IT Infrastructure
    
- System Administrator
    
- Windows / Active Directory Administrator
    
- Security Operations / Security Support
    

The project focuses on performing and documenting realistic administrative tasks rather than only studying theory.

---

## 2. Lab Architecture

```
                         NorthStar Lab Network
                          192.168.50.0/24
                                 |
             +-------------------+-------------------+
             |                   |                   |
             |                   |                   |
          DC01                 CL01                SD01
     Windows Server 2025    Windows 11        Ubuntu Server
     192.168.50.10          DHCP client        192.168.50.20
             |                   |                   |
             |                   |                   |
       AD DS / DNS / DHCP       Domain           GLPI
       Windows Server           Client          Apache
       Backup                                  PHP
                                               MariaDB
```

### Core services

**DC01**

- Active Directory Domain Services
    
- DNS
    
- DHCP
    
- Windows Server Backup
    

**CL01**

- Windows 11 domain client
    
- Active Directory domain member
    
- Used for workstation administration and testing
    

**SD01**

- Ubuntu Server
    
- Apache
    
- PHP
    
- MariaDB
    
- GLPI
    
- SSH
    

---

## 3. Network Configuration

|Component|Configuration|
|---|---|
|Network|`192.168.50.0/24`|
|Subnet mask|`255.255.255.0`|
|DC01|`192.168.50.10`|
|SD01|`192.168.50.20`|
|DHCP range|`192.168.50.100` – `192.168.50.110`|
|DNS server|`192.168.50.10`|
|Domain|`northstar.lab`|
|NetBIOS domain|`NORTHSTAR`|

The lab uses an isolated VMware network on `VMnet10`.

DC01 uses a static IP address and acts as the primary DNS and DHCP server.

SD01 uses `192.168.50.10` as its DNS server.

---

## 4. Active Directory

### Domain

```
DNS Domain:    northstar.lab
NetBIOS Name:  NORTHSTAR
Domain Controller: DC01.northstar.lab
```

### Organizational Unit structure

```
OU=NorthStar
│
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

The structure separates users, computers, groups, service accounts, and disabled accounts while also providing departmental OUs.

### Current computer objects

The current AD computer objects are:

```
DC01
└── Domain Controllers

CL01
└── Computers
```

The `Workstations` OU exists, but CL01 has not yet been moved into it. The documented `Move-ADObject -WhatIf` test confirmed that the move can be performed safely, but the actual move was not performed.

---

## 5. Users and Groups

The lab contains departmental user accounts representing a small business environment.

Examples include:

```
amehta
vshah
ngupta
fkhan
iqureshi
```

Users are organized into departmental OUs.

### Group design

The lab uses a group-based permission model with:

- `GG-*` global security groups for departmental membership
    
- `IT-Admins`
    
- `DL-Share-*-RW` domain-local groups for share permissions
    
- `DL-Share-Public-R` for read-only public access
    

The design follows the principle of assigning permissions to groups rather than directly to individual user accounts.

---

## 6. File Shares and Permissions

Departmental shares were created on DC01:

```
C:\Shares\
├── HR
├── Finance
├── IT
├── Sales
├── Operations
└── Public
```

The permissions model separates user/group membership from resource permissions.

Example:

```
User
  ↓
GG-HR
  ↓
DL-Share-HR-RW
  ↓
HR Share
```

The lab tested both:

- Share permissions
    
- NTFS permissions
    

This distinction was also used during the troubleshooting exercises to identify whether access failures originated at the share layer or the NTFS layer.

---

## 7. DNS and DHCP

### DNS

DC01 provides DNS for the domain:

```
northstar.lab
```

The domain controller is:

```
DC01.northstar.lab
192.168.50.10
```

SD01 is configured to use:

```
192.168.50.10
```

as its DNS server.

### DHCP

The active DHCP scope is:

```
Scope:       192.168.50.0/24
Start:       192.168.50.100
End:         192.168.50.110
Subnet Mask: 255.255.255.0
State:       Active
```

---

## 8. Group Policy

The current domain GPO inventory is:

|GPO|Status|
|---|---|
|Default Domain Policy|Enabled|
|NS-Drive-Maps|Enabled|
|Default Domain Controllers Policy|Enabled|
|NS-Password-Lockout|Enabled|

The password and account lockout configuration includes:

- Minimum password length: 12 characters
    
- Password complexity: Enabled
    
- Password history: 24 passwords
    
- Maximum password age: 90 days
    
- Account lockout threshold: 5 attempts
    
- Lockout duration: 15 minutes
    
- Observation window: 15 minutes
    

GPO behavior was tested using `gpupdate /force` and `gpresult /r`.

---

## 9. PowerShell Automation

PowerShell scripts were developed to automate common administrative tasks.

### Disable-OffboardUser.ps1

Purpose:

- Locate an AD user
    
- Disable the account
    
- Use `-WhatIf` for safe testing
    

Example:

```
.\Disable-OffboardUser.ps1 -Username "username"
```

### Get-LockedOutUsers.ps1

Purpose:

- Identify currently locked-out AD accounts
    

### Get-InactiveAccounts.ps1

Purpose:

- Identify inactive accounts
    
- Report enabled accounts that have not logged on within the specified period
    
- Report accounts that have never logged on
    

### Get-SystemHealth.ps1

Purpose:

- Report operating system information
    
- Check disk capacity
    
- Identify stopped services
    
- Check recent System event log errors
    

The scripts were tested in the lab and destructive operations use safe testing practices where applicable.

**Passwords are not stored in the scripts.**

---

## 10. Backup and Recovery

A second virtual disk was added to DC01 for backup storage.

```
Disk:       20 GB
Volume:     B:
Label:      AD-Backup
Filesystem: NTFS
```

Windows Server Backup was installed and a System State backup was successfully created.

Backup command:

```
wbadmin start systemstatebackup -backuptarget:B: -quiet
```

The successful backup generated a Windows Server Backup log under:

```
C:\WINDOWS\Logs\WindowsServerBackup\
```

### Recovery scope

The lab has tested:

- System State backup creation
    
- Active Directory Recycle Bin recovery
    

A complete Active Directory restore from the System State backup has **not** been performed.

---

## 11. Active Directory Recycle Bin

The AD Recycle Bin feature was enabled for the forest.

A temporary test account was:

1. Created
    
2. Deleted
    
3. Located in Deleted Objects
    
4. Restored
    
5. Verified as enabled and returned to its original OU
    

This provided practical experience with recovering deleted Active Directory objects without performing a full AD restore.

---

## 12. SD01 — IT Service Management

SD01 runs Ubuntu Server and provides the lab's IT service management component.

### Current configuration

```
Hostname: sd01
IPv4:     192.168.50.20/24
Interface: ens33
DNS:      192.168.50.10
```

### Application stack

```
Apache
PHP 8.5.4
MariaDB
GLPI
```

Apache and MariaDB are currently active.

The local web application responds successfully with HTTP `200 OK`.

SD01 therefore provides a practical example of integrating a Linux-based service into the Windows/Active Directory lab environment.

---

## 13. SOPs

Four standard operating procedures were created and tested against the lab:

1. Join a PC to the domain
    
2. User onboarding
    
3. User offboarding
    
4. Password reset
    

### SOP testing

The procedures were validated using the actual NorthStar environment.

Testing included:

- Domain discovery
    
- DNS verification
    
- Domain join validation
    
- AD user creation
    
- OU placement
    
- Group membership
    
- Authentication
    
- File-share access
    
- Account disabling
    
- Disabled-user OU placement
    
- Password reset
    
- User authentication after password reset
    
- Cleanup of temporary test accounts
    

Temporary test accounts were removed after testing.

---

## 14. Troubleshooting Practice

The lab includes hands-on troubleshooting exercises involving common Windows administration failures.

Completed fault scenarios include:

- Account lockout
    
- Incorrect DNS configuration
    
- Incorrect default gateway
    
- Share permission failure
    
- NTFS permission failure
    

The troubleshooting process follows a structured approach:

```
Identify symptom
      ↓
Collect evidence
      ↓
Determine likely cause
      ↓
Test hypothesis
      ↓
Apply correction
      ↓
Verify functionality
      ↓
Document cause and fix
```

The exercises emphasize using command-line tools and administrative evidence rather than relying only on GUI inspection.

---

## 15. Useful Administrative Commands

### Domain information

```
Get-ADDomain
```

### Domain controllers

```
Get-ADDomainController -Filter *
```

### AD computers

```
Get-ADComputer -Filter *
```

### AD users

```
Get-ADUser -Filter *
```

### Organizational Units

```
Get-ADOrganizationalUnit -Filter *
```

### Group Policy

```
Get-GPO -All
```

### Client policy verification

```
gpupdate /force
gpresult /r
```

### DNS testing

```
nslookup northstar.lab
nslookup dc01.northstar.lab
```

### Domain controller discovery

```
nltest /dsgetdc:northstar.lab
```

---

## 16. Lab Validation Philosophy

The project follows a simple rule:

> **Configure → Test → Verify → Document**

Administrative changes are tested wherever practical, and destructive operations are performed only against temporary test objects.

The lab also uses `-WhatIf` where supported to demonstrate safe PowerShell administration before making changes.

---

## 17. Current Limitations

This is a learning and portfolio lab, not a production enterprise environment.

Current limitations include:

- Single domain controller
    
- No redundant DNS/domain controller
    
- No production-grade disaster recovery implementation
    
- No WSUS deployment
    
- No fine-grained password policies
    
- CL01 is currently in the default AD `Computers` container rather than the `Workstations` OU
    
- Full System State restoration has not been tested
    
- The lab uses an isolated virtual network rather than production infrastructure
    

These limitations are intentional or documented so that the project does not claim capabilities that have not been tested.

---

## 18. Rebuild Concept

The intended rebuild process is:

```
1. Create VMware virtual machines
        ↓
2. Configure isolated network
        ↓
3. Install Windows Server
        ↓
4. Configure DC01
        ↓
5. Install AD DS / DNS / DHCP
        ↓
6. Create domain
        ↓
7. Build OU and group structure
        ↓
8. Create users
        ↓
9. Configure GPOs
        ↓
10. Configure file shares and permissions
        ↓
11. Join Windows client
        ↓
12. Deploy SD01
        ↓
13. Install GLPI
        ↓
14. Configure automation scripts
        ↓
15. Test SOPs
        ↓
16. Perform troubleshooting exercises
        ↓
17. Configure backup
```

Detailed procedures are maintained separately in the project documentation.

---

## 19. Project Structure

The repository is organized around the administration work performed in the lab.

```
NorthStar-IT-Lab/
│
├── README.md
│
├── 00-foundations/
│
├── design/
│   └── shares-permission-matrix.md
│
├── gpo/
│   └── test-table.md
│
├── sops/
│   ├── sop-join-pc-to-domain.md
│   ├── sop-onboarding.md
│   ├── sop-offboarding.md
│   └── sop-password-reset.md
│
├── scripts/
│   ├── Disable-OffboardUser.ps1
│   ├── Get-LockedOutUsers.ps1
│   ├── Get-InactiveAccounts.ps1
│   └── Get-SystemHealth.ps1
│
└── troubleshooting/
```

---

## 20. Skills Demonstrated

The NorthStar IT Lab demonstrates practical exposure to:

### Windows Administration

- Windows Server administration
    
- Windows 11 administration
    
- Active Directory
    
- Organizational Units
    
- Users and groups
    
- Domain administration
    
- File shares
    
- NTFS permissions
    
- PowerShell
    
- Group Policy
    

### Networking

- IPv4 addressing
    
- Subnetting
    
- DNS
    
- DHCP
    
- Default gateway troubleshooting
    
- Client/server network troubleshooting
    

### Security

- Password policies
    
- Account lockout policies
    
- Least-privilege permission design
    
- Group-based access control
    
- Account offboarding
    
- Secure testing with `-WhatIf`
    

### Automation

- PowerShell scripting
    
- Parameter validation
    
- Administrative reporting
    
- System health checks
    
- Account management automation
    

### Recovery

- AD Recycle Bin
    
- System State backup
    
- Backup verification
    

### IT Operations

- SOP development
    
- Fault troubleshooting
    
- Documentation
    
- GLPI-based IT service management
    

---

## 21. Project Status

**NorthStar IT Lab — Windows Administration module: W10**

Current status:

- Core infrastructure: Complete
    
- Active Directory: Complete
    
- DNS/DHCP: Complete
    
- File shares and permissions: Complete
    
- Group Policy: Complete
    
- Troubleshooting exercises: Complete for documented W8 faults
    
- PowerShell automation: Complete
    
- AD Recycle Bin: Complete
    
- System State backup: Complete
    
- SOPs: Tested
    
- README: Current W10 deliverable
    
- Architecture documentation: To be finalized
    
- Demo recording: Pending
    
- Resume v2: Pending
    

---

## 22. Portfolio Purpose

NorthStar IT Lab is intended to demonstrate that the candidate can move beyond theoretical knowledge and perform common junior Windows administration tasks in a controlled environment.

The project focuses on being able to explain:

- How Active Directory is structured
    
- Why DNS is critical to Active Directory
    
- How DHCP supports client configuration
    
- Why permissions should be assigned through groups
    
- How to troubleshoot common Windows network and access failures
    
- How PowerShell can automate repetitive administration
    
- How user onboarding and offboarding should be handled
    
- How backups and object recovery work
    
- How administrative procedures can be documented as SOPs
    

The lab is continuously improved as new administration and security concepts are learned.