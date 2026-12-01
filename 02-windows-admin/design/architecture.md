# NorthStar IT Lab — Windows Administration Architecture

## 1. Overview

NorthStar IT Lab is a virtualized Windows Administration and IT support environment built for hands-on practice with enterprise-style infrastructure.

The lab simulates a small organization using a Windows Server domain controller, Windows client workstation, and Linux server providing service-desk infrastructure.

The environment is hosted using VMware Workstation Pro.

---

## 2. Lab Architecture

```
                         NorthStar IT Lab
                              |
                    VMware Workstation Pro
                              |
                         VMnet10 Network
                    192.168.50.0/24
                              |
          +-------------------+-------------------+
          |                   |                   |
        DC01                CL01                SD01
  Windows Server 2025     Windows 11       Ubuntu Server
  192.168.50.10          DHCP address       192.168.50.20
                              |
          +-----------------+------------------+
          |
    northstar.lab Domain
          |
    Active Directory
          |
    DNS / DHCP / GPO
```

---

## 3. Virtual Machines

|Host|Operating System|IP Address|Primary Role|
|---|---|---|---|
|DC01|Windows Server 2025 Standard Evaluation|192.168.50.10|Domain Controller, AD DS, DNS, DHCP|
|CL01|Windows 11|DHCP|Domain Client / Workstation|
|SD01|Ubuntu Server 26.04.1 LTS|192.168.50.20|Service Desk Server / GLPI|

---

## 4. Network Configuration

### Network

- Hypervisor: VMware Workstation Pro
    
- Virtual Network: VMnet10
    
- Subnet: `192.168.50.0/24`
    
- Subnet Mask: `255.255.255.0`
    
- Domain: `northstar.lab`
    
- NetBIOS Domain Name: `NORTHSTAR`
    

### DC01

- IP: `192.168.50.10`
    
- Static configuration
    
- DNS: Local DC/DNS service
    
- Primary role: Infrastructure server
    

### CL01

- DHCP enabled
    
- DHCP server: `192.168.50.10`
    
- DNS server: `192.168.50.10`
    
- Domain: `northstar.lab`
    

### SD01

- IP: `192.168.50.20`
    
- DNS: `192.168.50.10`
    
- Hostname: `sd01.northstar.lab`
    

---

## 5. Core Windows Infrastructure

### Active Directory Domain Services

Domain:

`northstar.lab`

NetBIOS:

`NORTHSTAR`

Domain Controller:

`DC01.northstar.lab`

Active Directory provides:

- Centralized user management
    
- Computer account management
    
- Security groups
    
- Organizational Units
    
- Domain authentication
    
- Group Policy management
    

---

### Organizational Unit Structure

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
│
├── Service Accounts
│
└── Disabled Users
```

The OU structure separates users, computers, groups, service accounts, and disabled accounts for easier administration and policy management.

---

## 6. DNS

DNS is provided by DC01.

The domain DNS zone is:

`northstar.lab`

DNS is critical to the Active Directory environment because domain clients use DNS to locate domain services and the domain controller.

CL01 uses DC01 as its DNS server.

SD01 also uses DC01 for DNS resolution within the lab domain.

---

## 7. DHCP

DHCP is provided by DC01.

Configured scope:

- Network: `192.168.50.0/24`
    
- Address range: `192.168.50.100` – `192.168.50.110`
    
- DHCP server: `192.168.50.10`
    

DHCP provides dynamic network configuration for domain clients.

---

## 8. Group Policy

The lab uses Group Policy to centralize security and domain configuration.

Configured policies include:

- Default Domain Policy
    
- NS-Password-Lockout
    
- NS-Drive-Maps
    
- Default Domain Controllers Policy
    

The password and account lockout configuration includes:

- Minimum password length: 12 characters
    
- Password history: 24 passwords
    
- Maximum password age: 90 days
    
- Account lockout threshold: 5 attempts
    
- Account lockout duration: 15 minutes
    
- Observation window: 15 minutes
    
- Password complexity enabled
    

GPO application was validated on CL01 using `gpresult /r`.

---

## 9. File Services and Permissions

Departmental SMB shares were created on DC01:

- HR
    
- Finance
    
- IT
    
- Sales
    
- Operations
    
- Public
    

The lab uses security groups and resource groups to manage access.

Examples include:

- `GG-HR`
    
- `GG-Finance`
    
- `GG-IT`
    
- `GG-Sales`
    
- `GG-Operations`
    
- `DL-Share-HR-RW`
    
- `DL-Share-Public-R`
    

NTFS permissions and share permissions were tested independently during the fault-troubleshooting module.

---

## 10. Automation

PowerShell is used for common Active Directory administration and system-health tasks.

Validated scripts include:

- `Disable-OffboardUser.ps1`
    
- `Get-LockedOutUsers.ps1`
    
- `Get-InactiveAccounts.ps1`
    
- `Get-SystemHealth.ps1`
    

The scripts demonstrate basic administrative automation, account management, reporting, and system-health checks.

Destructive account operations support `-WhatIf` testing where applicable.

---

## 11. Backup and Recovery

A secondary virtual disk was added to DC01 for backup storage.

Configuration:

- Volume: `B:`
    
- Label: `AD-Backup`
    
- File system: NTFS
    
- Approximate capacity: 20 GB
    

Windows Server Backup was installed and a System State backup was successfully created.

Active Directory Recycle Bin was also enabled and tested by deleting and restoring a test user account.

---

## 12. Linux Service Desk Server

SD01 provides the service-desk component of the lab.

Software/services include:

- Ubuntu Server 26.04.1 LTS
    
- Apache
    
- MariaDB
    
- PHP
    
- GLPI 12.0.2
    
- SSH
    

SD01 is integrated into the lab DNS environment as:

`sd01.northstar.lab`

---

## 13. Administration Model

The lab follows a simplified enterprise administration model:

```
Users
  |
  +--> Organizational Units
  |
  +--> Security Groups
  |
  +--> Resource Groups
  |
  +--> File/Share Permissions
  |
  +--> Group Policy
  |
  +--> Domain Authentication
```

Administrative tasks are performed centrally through Active Directory, Group Policy, PowerShell, DNS, DHCP, and Windows administration tools.

---

## 14. Security and Troubleshooting Practice

The environment was intentionally used to simulate common Windows administration faults, including:

- Account lockout
    
- Incorrect DNS configuration
    
- Incorrect default gateway
    
- SMB share access problems
    
- NTFS permission problems
    

Each documented fault includes the observed problem, diagnosis, corrective action, and verification.

---

## 15. Architecture Summary

NorthStar IT Lab provides a small but functional enterprise-style environment for practicing:

- Windows Server administration
    
- Active Directory
    
- DNS
    
- DHCP
    
- Group Policy
    
- User and group administration
    
- SMB file sharing
    
- NTFS permissions
    
- PowerShell automation
    
- Backup and recovery
    
- Windows troubleshooting
    
- Linux server administration
    
- Service-desk operations
    

The architecture is intentionally compact so that the entire environment can be rebuilt and operated on a single workstation using VMware Workstation Pro.