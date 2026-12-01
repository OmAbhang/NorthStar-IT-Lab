# Active Directory Deployment

## 1. Objective

This lab documents the deployment of a Windows Server–based Active Directory environment for the NorthStar IT Lab.

The objective was to configure a Windows Server as a Domain Controller, deploy Active Directory Domain Services (AD DS), create the `northstar.lab` domain, configure the associated DNS service, and establish the foundation for centralized identity and Windows system administration.

The deployment was performed in an isolated VirtualBox lab network using the `192.168.50.0/24` address space.

## 2. Environment
### Virtualization

- Hypervisor: VirtualBox
    
- Lab network: `lab-net`
    
- Network: `192.168.50.0/24`
    
- Gateway: `192.168.50.1`
    
- DHCP server: `192.168.50.2`
    

### Domain Controller

- Hostname: `DC01`
    
- Operating System: Windows Server 2025 Standard Evaluation (Desktop Experience)
    
- IPv4 address: `192.168.50.10`
    
- Subnet mask: `255.255.255.0`
    
- DNS: `192.168.50.10`
    
- Domain: `northstar.lab`
    
- NetBIOS domain name: `NORTHSTAR`
    

### Domain Client

- Hostname: `CL01`
    
- Operating System: Windows 11
    
- IPv4 address: `192.168.50.3`
    
- Address assignment: DHCP
    
- DNS server: `192.168.50.10`
    
- Domain: `northstar.lab`

## 3. AD DS Installation

Active Directory Domain Services (AD DS) was installed on `DC01` using Windows Server Manager.

The installation was performed using the following process:

1. Opened **Server Manager**.
    
2. Selected **Manage → Add Roles and Features**.
    
3. Selected **Role-based or feature-based installation**.
    
4. Selected `DC01` as the destination server.
    
5. Selected the **Active Directory Domain Services** server role.
    
6. Accepted the required additional features.
    
7. Confirmed the selected roles and features.
    
8. Started the installation.
    
9. Waited for the installation to complete successfully.
    

After installation, Server Manager provided the option to **Promote this server to a domain controller**.

## 4. Domain Controller Promotion

After installing AD DS, `DC01` was promoted to a Domain Controller.

The promotion was configured using the following settings:

1. Selected **Promote this server to a domain controller** from Server Manager.
    
2. Selected **Add a new forest**.
    
3. Set the root domain name to `northstar.lab`.
    
4. Enabled the **DNS Server** option.
    
5. Enabled the **Global Catalog (GC)** option.
    
6. Left **Read-only domain controller (RODC)** disabled.
    
7. Configured a **Directory Services Restore Mode (DSRM)** password.
    
8. DNS delegation was not configured because this was a new internal lab domain.
    
9. Confirmed the NetBIOS domain name as `NORTHSTAR`.
    
10. Kept the default database, log, and SYSVOL paths:
    
    - `C:\Windows\NTDS`
        
    - `C:\Windows\NTDS`
        
    - `C:\Windows\SYSVOL`
        
11. Ran the prerequisite checks.
    
12. The prerequisite checks completed successfully.
    
13. Started the domain controller installation.
    
14. `DC01` restarted automatically after the promotion completed.
    

After the reboot, the Windows Server login environment showed the `NORTHSTAR` domain, confirming that the server had been promoted into the new Active Directory forest.

## 5. Domain Configuration

The new Active Directory forest was configured with the following domain:

- **FQDN:** `northstar.lab`
    
- **NetBIOS name:** `NORTHSTAR`
    
- **Domain Controller:** `DC01`
    
- **Domain Controller IPv4:** `192.168.50.10`
    
- **DNS role:** Installed on `DC01`
    
- **Global Catalog:** Enabled
    

The default Active Directory database and SYSVOL locations were retained:

- `C:\Windows\NTDS`
    
- `C:\Windows\SYSVOL`
    

The domain controller was successfully initialized after the promotion and reboot.

The `northstar.lab` domain became the central identity and authentication authority for the Windows lab environment.

## 6. Verification

The Active Directory deployment was verified after the Domain Controller promotion.

### Domain Controller Verification

The system properties on `DC01` confirmed:

- Computer name: `DC01`
    
- Full computer name: `DC01.northstar.lab`
    
- Domain: `northstar.lab`
    

### DNS Verification

DNS resolution was tested using `nslookup`.

Querying the domain:

```
nslookup northstar.lab
```

resolved the domain to:

```
192.168.50.10
```

Querying the fully qualified Domain Controller hostname:

```
nslookup DC01.northstar.lab
```

also resolved to:

```
192.168.50.10
```

These tests confirmed that the Active Directory domain and Domain Controller DNS records were resolving correctly within the lab environment.

## 7. Evidence

The following evidence was collected during the deployment.

### 7.1 Active Directory and DNS Roles

Server Manager confirmed that the **Active Directory Domain Services (AD DS)** and **DNS** roles were installed on `DC01`.

  ![[01-dc01-server-manager.png]]

---

### 7.2 Domain Controller and Domain Membership

System Properties confirmed the following configuration:

- Computer name: `DC01`
    
- Full computer name: `DC01.northstar.lab`
    
- Domain: `northstar.lab`
    

  ![[02-dc01-domain-membership.png]]

---

### 7.3 DNS Resolution Verification

DNS resolution was verified using `nslookup`.

The domain `northstar.lab` resolved to `192.168.50.10`, and `DC01.northstar.lab` also resolved to `192.168.50.10`.

  ![[03-dns-resolution-verification.png]]

---

### 7.4 VirtualBox Snapshot

A VirtualBox snapshot was created for `DC01` after the initial operating system and network configuration.

The snapshot provides a recovery point for the lab environment before subsequent configuration changes.

## 8. Lessons Learned

The deployment provided practical experience with the fundamentals of Windows Server and Active Directory infrastructure.

Key lessons learned:

- Active Directory Domain Services provides centralized identity and domain management for Windows environments.
    
- A Domain Controller is a critical component of an Active Directory domain and should have a stable network configuration.
    
- DNS is tightly integrated with Active Directory and is essential for domain and service discovery.
    
- The Domain Controller should use itself as the primary DNS server for the Active Directory domain.
    
- Domain clients must be able to resolve the Active Directory domain and Domain Controller through DNS before joining the domain.
    
- Server Manager provides a centralized interface for installing and managing Windows Server roles.
    
- Verification with tools such as `nslookup` provides direct evidence that DNS and domain resolution are functioning correctly.
    
- VirtualBox snapshots provide useful recovery points before making major changes to a lab environment.