**Date:** 2026-11-22  
**Module:** W6 — Architecture  
**Status:** Complete

---

## 1. Objective

The objective of W6 was to document and verify the architecture of the NorthStar IT Lab against the actual running virtual machines.

The architecture verification covered:

- Virtual network topology
    
- IP addressing
    
- Server and client roles
    
- Active Directory and DNS relationships
    
- SMB file-share architecture
    
- AGDLP permission flow
    
- ServiceDesk/GLPI server role
    
- Actual infrastructure verification
    

---

## 2. Lab Network

The NorthStar IT Lab uses an isolated VMware host-only network.

|Property|Value|
|---|---|
|Network|`VMnet10`|
|Subnet|`192.168.50.0/24`|
|Subnet Mask|`255.255.255.0`|
|Default Gateway|None|
|DHCP|Not installed on DC01|
|Network Type|Isolated lab network|

The lab intentionally has no default gateway because the environment is designed as an isolated internal infrastructure lab.

---

## 3. Virtual Machine Topology

```
                         NorthStar IT Lab
                         192.168.50.0/24
                                |
             +------------------+------------------+
             |                  |                  |
             |                  |                  |
            DC01               CL01               SD01
     Windows Server 2025    Windows 11       Ubuntu Server
      192.168.50.10        192.168.50.3      192.168.50.20
             |                  |                  |
             |                  |                  |
          AD DS              Domain Client       GLPI
           DNS                 northstar.lab    ServiceDesk
           SMB
        File Shares
```

---

## 4. IP Addressing

|Host|Operating System|IPv4|Subnet Mask|Gateway|
|---|---|---|---|---|
|DC01|Windows Server 2025|`192.168.50.10`|`255.255.255.0`|None|
|CL01|Windows 11|`192.168.50.3`|`255.255.255.0`|None|
|SD01|Ubuntu Server 26.04.1 LTS|`192.168.50.20`|`/24`|None|

### Verification

The addresses were verified directly on all three running virtual machines using their respective network configuration commands.

---

## 5. DC01 — Infrastructure Server

**Hostname:** `DC01`  
**FQDN:** `DC01.northstar.lab`  
**IPv4:** `192.168.50.10`

DC01 provides the core Windows infrastructure services for the lab.

### Verified roles

- Active Directory Domain Services
    
- DNS Server
    
- SMB File Services
    

AD DS and DNS were verified as installed.

The DNS service was verified as:

```
Status: Running
Start Type: Automatic
```

### DHCP clarification

DHCP was explicitly verified during W6.

The result was:

```
DHCP Server: Available
```

Therefore, DHCP is **not installed or running on DC01** and is not documented as an active NorthStar infrastructure service.

The current lab uses static IP addressing.

---

## 6. Active Directory Architecture

The Active Directory domain is:

```
northstar.lab
```

The NetBIOS domain name is:

```
NORTHSTAR
```

CL01 was verified as a domain member:

```
Domain: northstar.lab
```

The logged-in identity was verified as:

```
NORTHSTAR\Administrator
```

### Authentication relationship

```
CL01
  |
  | Domain authentication
  v
DC01
  |
  +-- Active Directory Domain Services
  |
  +-- northstar.lab
```

---

## 7. DNS Architecture

DC01 provides DNS for the NorthStar domain.

The following AD-integrated zones were verified:

```
northstar.lab
_msdcs.northstar.lab
```

Both were confirmed as:

```
ZoneType: Primary
IsDsIntegrated: True
```

### DNS configuration on CL01

CL01 uses:

```
DNS Server: 192.168.50.10
DNS Suffix: northstar.lab
DNS Search List: northstar.lab
```

This means CL01 uses DC01 as its DNS server for domain name resolution.

### DNS resolution verification

The following records were successfully resolved:

```
DC01.northstar.lab → 192.168.50.10

northstar.lab → 192.168.50.10
```

### DNS relationship

```
CL01
  |
  | DNS queries
  v
DC01 — 192.168.50.10
  |
  +-- northstar.lab
  +-- _msdcs.northstar.lab
  +-- DC01.northstar.lab
```

---

## 8. CL01 — Windows Domain Client

**Hostname:** `CL01`  
**Operating System:** Windows 11  
**IPv4:** `192.168.50.3`

CL01 is the primary Windows workstation in the lab.

Its verified configuration includes:

- Static IPv4 address
    
- DNS pointing to DC01
    
- Primary DNS suffix `northstar.lab`
    
- Domain membership in `northstar.lab`
    

Verified identity:

```
northstar\administrator
```

Verified domain:

```
northstar.lab
```

CL01 therefore functions as a domain-joined Windows client that consumes services provided by DC01.

---

## 9. SD01 — Linux ServiceDesk Server

**Hostname:** `sd01.northstar.lab`  
**Operating System:** Ubuntu Server 26.04.1 LTS  
**IPv4:** `192.168.50.20`

SD01 provides the Linux-based ServiceDesk layer of the lab.

The server hosts:

```
GLPI
```

Its role is separate from the Windows domain-controller and file-server functions provided by DC01.

---

## 10. SMB File-Share Architecture

DC01 provides six SMB file shares.

|Share|Local Path|Purpose|
|---|---|---|
|HR|`C:\Shares\HR`|HR departmental files|
|Finance|`C:\Shares\Finance`|Finance departmental files|
|IT|`C:\Shares\IT`|IT departmental files|
|Sales|`C:\Shares\Sales`|Sales departmental files|
|Operations|`C:\Shares\Operations`|Operations departmental files|
|Public|`C:\Shares\Public`|Shared read-only area|

The shares are accessed through UNC paths such as:

```
\\DC01\HR
\\DC01\Finance
\\DC01\IT
\\DC01\Sales
\\DC01\Operations
\\DC01\Public
```

All six shares were verified as present on DC01.

---

## 11. Permission Architecture — AGDLP

Departmental file-share access follows the AGDLP model.

```
User
  |
  v
Global Group
  |
  v
Domain Local Group
  |
  v
NTFS Permission
  |
  v
Department Share
```

Example — HR:

```
HR Users
   |
   v
GG-HR
   |
   v
DL-Share-HR-RW
   |
   v
NTFS Modify
   |
   v
C:\Shares\HR
   |
   v
\\DC01\HR
```

The HR mapping was directly verified:

```
DL-Share-HR-RW
    └── GG-HR
```

Users are therefore not directly assigned NTFS permissions.

---

## 12. Public Share Architecture

The Public share uses a read-only Domain Local group.

Verified mapping:

```
GG-HR
GG-Finance
GG-IT
GG-Sales
GG-Operations
       |
       v
DL-Share-Public-R
       |
       v
NTFS Read & Execute
       |
       v
C:\Shares\Public
       |
       v
\\DC01\Public
```

The Public NTFS permission was verified as:

```
NORTHSTAR\DL-Share-Public-R
ReadAndExecute
```

It does not have Modify permission.

This provides a common area where departmental users can access shared information without receiving write access.

---

## 13. Overall Service Relationships

```
                         NorthStar IT Lab
                         192.168.50.0/24
                                |
          +---------------------+---------------------+
          |                     |                     |
          v                     v                     v
        DC01                   CL01                  SD01
   192.168.50.10          192.168.50.3          192.168.50.20
          |                     |                     |
          |                     |                     |
     +----+----+                |                   GLPI
     |         |                |
    AD DS     DNS               |
     |         |                |
     |         +<---------------+
     |          DNS
     |
     +--------------------+
     |                    |
 Authentication        SMB/File Shares
     |                    |
     v                    v
   CL01             HR / Finance / IT
                    Sales / Operations
                         / Public
```

---

## 14. W6 Verification Summary

|Component|Verification|Result|
|---|---|---|
|DC01 hostname/IP|`hostname`, `ipconfig`|Passed|
|CL01 hostname/IP|`hostname`, `ipconfig`|Passed|
|SD01 hostname/IP|`hostname`, `ip addr`|Passed|
|CL01 DNS configuration|`ipconfig /all`|Passed|
|CL01 domain membership|`whoami`, `systeminfo`|Passed|
|AD DS installation|`Get-WindowsFeature`|Passed|
|DNS installation|`Get-WindowsFeature`|Passed|
|DNS service|`Get-Service DNS`|Running|
|AD-integrated DNS zones|`Get-DnsServerZone`|Passed|
|DNS resolution|`Resolve-DnsName`|Passed|
|SMB shares|`Get-SmbShare`|Passed|
|HR NTFS permissions|`Get-Acl`|Passed|
|Public NTFS permissions|`Get-Acl`|Passed|
|HR AGDLP mapping|`Get-ADGroupMember`|Passed|
|Public AGDLP mapping|`Get-ADGroupMember`|Passed|
|DHCP role|`Get-WindowsFeature`|Not installed|

---

## 15. Final Architecture State

The NorthStar IT Lab currently consists of three isolated virtual machines on `192.168.50.0/24`.

**DC01** is the central Windows infrastructure server providing:

- Active Directory
    
- DNS
    
- SMB file services
    

**CL01** is the Windows domain client consuming authentication, DNS, and file services from DC01.

**SD01** provides the Linux ServiceDesk/GLPI platform.

The lab uses static IPv4 addressing and has no default gateway. DHCP is not currently deployed.

The architecture and its major service relationships were verified against the actual running lab on **2026-11-24**.

---

## W6 Status

**Technical verification:** Complete  
**Architecture documentation:** Complete  
**Module status:** **W6 COMPLETE**