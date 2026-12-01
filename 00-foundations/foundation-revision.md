
# NorthStar IT Lab — Foundations Revision

**Module:** 00 — Foundations  
**Status:** Complete  
**Revision date:** 2 November 2026

## 1. What We Built

A small Windows domain-based IT infrastructure environment using VirtualBox.

|Component|Configuration|
|---|---|
|Hypervisor|Oracle VirtualBox|
|Network|`lab-net`|
|Network range|`192.168.50.0/24`|
|Gateway|`192.168.50.1`|
|DHCP server|`192.168.50.2`|
|Domain Controller|`DC01`|
|Server OS|Windows Server 2025|
|Client|`CL01` — Windows 11|
|Domain|`northstar.lab`|
|NetBIOS name|`NORTHSTAR`|

## 2. Networking Fundamentals

We configured and verified:

- IPv4 addressing and subnet mask.
    
- Default gateway.
    
- DHCP and DNS server settings.
    
- Static IP configuration for the domain controller.
    
- Client IP configuration through DHCP.
    
- Basic network connectivity using `ping`.
    
- DNS resolution using `nslookup`.
    

**Important addresses:**

- DC01: `192.168.50.10`
    
- CL01: `192.168.50.3`
    
- Gateway: `192.168.50.1`
    
- DHCP: `192.168.50.2`
    

## 3. Windows Server and Active Directory

We performed the following tasks:

1. Installed Windows Server 2025 Standard Evaluation.
    
2. Configured the server hostname as `DC01`.
    
3. Assigned its static IPv4 address.
    
4. Installed the Active Directory Domain Services role.
    
5. Promoted DC01 to a domain controller.
    
6. Created the new forest `northstar.lab`.
    
7. Installed and configured DNS as part of the domain controller setup.
    

**Key concepts learned:**

- Active Directory Domain Services (AD DS).
    
- Domain controller (DC).
    
- Domain and forest.
    
- DNS integration with Active Directory.
    
- Global Catalog.
    
- SYSVOL and NTDS.
    

## 4. DNS Configuration

DC01 provides DNS for the lab domain.

We verified:

- `northstar.lab` resolves to `192.168.50.10`.
    
- `DC01.northstar.lab` resolves to `192.168.50.10`.
    
- The LDAP domain controller SRV record resolves:  
    `_ldap._tcp.dc._msdcs.northstar.lab`
    
- CL01 uses `192.168.50.10` as its DNS server.
    

**Commands practised:**

```
ipconfig /all
nslookup northstar.lab
nslookup DC01.northstar.lab
nslookup -type=SRV _ldap._tcp.dc._msdcs.northstar.lab
```

## 5. Domain Client Configuration

We configured the Windows 11 machine as `CL01`.

Tasks completed:

1. Changed the computer name to `CL01`.
    
2. Configured its DNS server to point to DC01.
    
3. Joined the `northstar.lab` domain.
    
4. Restarted the client.
    
5. Logged in using domain credentials.
    
6. Verified domain authentication.
    

**Authentication verification:**

```
whoami
```

Expected and observed output:

```
northstar\administrator
```

## 6. Organizational Units, Users and Groups

Created the following Active Directory structure:

```
northstar.lab
├── Lab-Users
│   └── Test User
├── Lab-Computers
│   └── CL01
└── Lab-Groups
    └── IT-Support
```

Tasks completed:

- Created the `Lab-Users` OU.
    
- Created the `Lab-Computers` OU.
    
- Created the `Lab-Groups` OU.
    
- Created the domain user `test.user`.
    
- Created the global security group `IT-Support`.
    
- Added Test User to IT-Support.
    
- Moved CL01 into Lab-Computers.
    
- Verified group membership.
    

**Concept:** Role-based access control (RBAC) — users receive permissions through security group membership rather than assigning permissions individually.

## 7. Group Policy and Windows Firewall

Created the workstation security baseline GPO:

`NorthStar - WorkStation Security Baseline`

Tasks completed:

- Configured Windows Firewall policy.
    
- Linked the GPO to `Lab-Computers`.
    
- Updated Group Policy on CL01.
    
- Verified the applied policy.
    
- Checked firewall profiles and policy.
    

**Commands practised:**

```
gpupdate /force
gpresult /r
netsh advfirewall show allprofiles
```

Verified firewall state:

- Domain Profile: ON
    
- Private Profile: ON
    
- Public Profile: ON
    

The Domain and Private profiles were configured through our GPO. Public was already enabled and was not explicitly modified through that GPO.

## 8. Troubleshooting and Verification

We performed end-to-end checks:

|Test|Result|
|---|---|
|Domain authentication|Passed|
|Client network configuration|Passed|
|Gateway connectivity|Passed|
|DC01 connectivity|Passed|
|Domain DNS lookup|Passed|
|DC01 FQDN lookup|Passed|
|LDAP SRV lookup|Passed|
|GPO application|Passed|
|Firewall verification|Passed|
|DC diagnostic tests|Mostly passed; SystemLog test failed|

We also investigated DC01 System Event Log warnings.

**Known issue:** Storage-related Event ID 129 warnings (`storahci`, `RaidPort0`) and other system-log warnings were observed. The host physical disk reported Healthy, but the precise cause of the virtual machine storage resets remains unresolved.

This is documented for future troubleshooting. It has not been marked as fixed.

## 9. VirtualBox Snapshots

Created baseline snapshots:

- `CL01 - Base OS and Network`
    
- `DC01 - Base OS and Network`
    
- `CL01 - Domain Joined Baseline`
    

These provide rollback points during future lab exercises.

## 10. Documentation and Evidence

Maintained the project records in Obsidian.

Current documentation includes:

- `lab-network.md`
    
- `ad-deployment.md`
    
- `dns.md`
    
- `domain-client.md`
    
- `group-policy.md`
    
- `final-verification.md`
    

Evidence screenshots are stored in the Active Directory evidence folder.

## 11. Skills Practised

By completing Foundations, we have practised:

- Basic IPv4 network configuration.
    
- DHCP and DNS troubleshooting.
    
- Windows Server installation and configuration.
    
- Active Directory deployment.
    
- Domain joining and authentication.
    
- OU, user and security group management.
    
- Basic RBAC concepts.
    
- Group Policy configuration and verification.
    
- Windows Firewall policy management.
    
- Command-line diagnostics.
    
- Event Viewer investigation.
    
- Virtual machine snapshots.
    
- Technical documentation and evidence collection.
    

## 12. Current Lab Status

**Foundation build:** Complete  
**Core functionality checks:** Passed  
**Documentation:** Complete  
**Evidence:** Captured  
**Known issue:** DC01 storage-related warnings remain under investigation  
**GitHub publication:** Not yet started

---

**Next module:** 01 — IT Support / Help Desk

**Working principle:** PLAN → BUILD → TEST → BREAK → TROUBLESHOOT → FIX → DOCUMENT → EVIDENCE