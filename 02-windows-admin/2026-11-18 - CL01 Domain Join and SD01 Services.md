**Project:** NorthStar IT Lab  
**Module:** 02 — Windows Administration  
**Milestone:** W3 — DHCP + Join CL01  
**Date:** 2026-11-18  
**Environment:** VMware VMnet10  
**Domain:** `northstar.lab`

---

## 1. Objective

Complete the Windows client portion of the W3 milestone by joining CL01 to the `northstar.lab` domain.

During the same day, the NorthStar infrastructure was extended with SD01, a Linux-based service server used for service-desk infrastructure and GLPI.

The final environment therefore consisted of:

```
DC01 → Windows Server 2025 → AD DS + DNS
CL01 → Windows 11 → Domain client
SD01 → Ubuntu Server 26.04.1 → Service server + GLPI
```

---

# Part A — CL01 Domain Join

## 2. CL01 Network Configuration

### VM

**VM:** CL01  
**OS:** Windows 11  
**Account:** `NORTHSTAR\Administrator` after domain join  
**Network:** VMware VMnet10

Final IPv4 configuration:

```
IP address:      192.168.50.3
Subnet mask:     255.255.255.0
Default gateway: None
DNS server:      192.168.50.10
```

The DNS server was intentionally configured as DC01 because Active Directory clients must be able to resolve the domain and locate Domain Controller services.

---

## 3. Domain Join

CL01 was joined to:

```
northstar.lab
```

The client was subsequently restarted and authenticated against the domain.

The resulting domain-qualified account was:

```
NORTHSTAR\Administrator
```

---

## 4. Domain Membership Verification

The domain relationship was verified with PowerShell:

```
Get-CimInstance Win32_ComputerSystem |
    Select-Object Name, Domain, PartOfDomain, DomainRole
```

Final result:

```
Name    Domain          PartOfDomain    DomainRole
CL01    northstar.lab   True            1
```

This confirmed:

- Computer name = `CL01`
    
- Domain = `northstar.lab`
    
- Domain membership = `True`
    
- Client workstation role = `1`
    

---

## 5. DNS Verification from CL01

The client was also tested against the domain DNS server:

```
Resolve-DnsName northstar.lab
```

The domain resolved successfully to:

```
192.168.50.10
```

This confirmed that CL01 could resolve the Active Directory domain through DC01.

---

## 6. Domain Controller Discovery

Active Directory discovery was tested with:

```
nltest /dsgetdc:northstar.lab
```

The command successfully located DC01.

This demonstrated that the client could discover its Domain Controller using the Active Directory DNS infrastructure.

---

## 7. CL01 Final State

The Windows client was therefore successfully integrated into the NorthStar domain:

```
CL01
│
├── Windows 11
├── 192.168.50.3/24
├── DNS → 192.168.50.10
├── Domain → northstar.lab
└── Domain authentication → NORTHSTAR
```

A recovery snapshot was created:

```
Foundation-Domain-Joined
```

This snapshot represents the known-good domain-joined state of CL01.

---

# Part B — SD01 Infrastructure

## 8. SD01 Purpose

SD01 was introduced as the Linux service server for the lab.

Its primary purpose is to host service-desk infrastructure and provide a realistic Linux administration component alongside the Windows environment.

Final operating system:

```
Ubuntu Server 26.04.1 LTS
```

Hostname:

```
sd01.northstar.lab
```

---

## 9. SD01 Network Configuration

SD01 was initially provided with a temporary NAT connection for downloading packages and completing installation work.

The temporary interfaces were:

```
ens33 → VMnet10
ens37 → VMnet8 NAT
```

The final lab configuration removed the NAT adapter.

Final SD01 configuration:

```
Interface:       ens33
Network:         VMnet10
IPv4:            192.168.50.20/24
Default route:   None
```

Final routing table:

```
192.168.50.0/24 dev ens33 proto kernel scope link src 192.168.50.20
```

The absence of a default route confirms that SD01 is isolated from external networks in the final lab design.

---

## 10. SD01 DNS Integration

SD01 uses DC01 as its DNS server:

```
DNS server: 192.168.50.10
```

DNS resolution was verified for:

```
northstar.lab
DC01.northstar.lab
sd01.northstar.lab
```

The expected addresses resolved successfully:

```
northstar.lab       → 192.168.50.10
DC01.northstar.lab  → 192.168.50.10
sd01.northstar.lab  → 192.168.50.20
```

A corresponding A record for SD01 was created on DC01:

```
Add-DnsServerResourceRecordA `
    -ZoneName "northstar.lab" `
    -Name "sd01" `
    -IPv4Address "192.168.50.20"
```

---

## 11. SD01 Connectivity to DC01

Connectivity from SD01 to DC01 was verified with:

```
ping -c 3 192.168.50.10
```

Result:

```
3 packets transmitted
3 packets received
0% packet loss
```

This confirmed basic network connectivity between the Linux server and Domain Controller.

---

# Part C — Linux Service Stack

## 12. SSH

OpenSSH Server was installed and enabled on SD01.

The SSH service was verified as:

```
active
enabled
```

The server was listening on TCP port 22.

SSH connectivity was tested from the host system using:

```
ssh server@192.168.50.20
```

The connection succeeded.

---

## 13. Apache Web Server

Apache HTTP Server was installed on SD01.

Installation:

```
sudo apt install apache2 -y
```

Apache was configured to start automatically and listen on HTTP port 80.

The server hostname was configured as:

```
sd01.northstar.lab
```

A dedicated Apache configuration was created for the GLPI application.

The default Apache virtual host was disabled so that the GLPI virtual host could serve the application.

Apache configuration was validated with:

```
apache2ctl configtest
```

Result:

```
Syntax OK
```

HTTP testing returned:

```
HTTP 200
```

---

# Part D — MariaDB

## 14. MariaDB Installation

MariaDB was installed to provide the database backend required by GLPI.

Installation:

```
sudo apt install mariadb-server -y
```

The MariaDB service was verified as active and enabled.

The database server was listening locally on:

```
127.0.0.1:3306
```

Installed version:

```
MariaDB 11.8.6
```

---

## 15. MariaDB Initial Security Configuration

The MariaDB security setup was performed using:

```
mariadb-secure-installation
```

The following security decisions were applied:

- Anonymous users removed
    
- Remote root login disabled
    
- Test database removed
    
- Privilege tables reloaded
    
- Ubuntu's local Unix-socket authentication for root retained
    

This produced a safer database baseline for the lab.

---

## 16. GLPI Database

A dedicated database was created for GLPI:

```
CREATE DATABASE glpidb
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
```

A dedicated database account was created:

```
CREATE USER 'glpi'@'localhost' IDENTIFIED BY '<GLPI database password>';
```

The account was granted access only to the GLPI database:

```
GRANT ALL PRIVILEGES ON glpidb.* TO 'glpi'@'localhost';
```

The credentials were tested successfully by connecting to the database as the `glpi` user.

> The actual database password is intentionally not documented here. Secrets should not be stored in project documentation.

---

# Part E — PHP and GLPI

## 17. PHP Installation

PHP was installed for the GLPI application.

Core packages included:

```
sudo apt install php8.5 libapache2-mod-php8.5 php8.5-mysql -y
```

Additional GLPI-related PHP extensions were installed:

```
php8.5-curl
php8.5-gd
php8.5-intl
php8.5-ldap
php8.5-mbstring
php8.5-xml
php8.5-zip
php8.5-bcmath
php8.5-apcu
```

The installed PHP environment was verified with the required modules.

PHP version:

```
8.5.4
```

A temporary PHP information page was used during testing and was removed afterward.

---

## 18. GLPI Installation

GLPI version:

```
12.0.2
```

The release archive was obtained from the official GLPI release repository and deployed under:

```
/var/www/glpi
```

Ownership was assigned to the Apache service account:

```
sudo chown -R www-data:www-data /var/www/glpi
```

---

## 19. GLPI Apache Virtual Host

The GLPI application was configured with:

```
ServerName:  sd01.northstar.lab
DocumentRoot: /var/www/glpi/public
```

The GLPI public directory was configured for Apache access.

URL rewriting was enabled through Apache's rewrite module.

The resulting application endpoint was:

```
http://sd01.northstar.lab
```

HTTP testing returned:

```
HTTP 200
```

---

## 20. GLPI Installation Wizard

The GLPI web installer completed the environment compatibility checks.

The majority of required checks returned:

```
OK
```

The `bz2` PHP extension generated a warning related to marketplace package formats, but it did not prevent the core GLPI installation.

The database connection was configured using:

```
SQL Server: localhost
SQL User:   glpi
Database:   glpidb
```

The existing `glpidb` database was selected and initialized successfully.

The installation completed successfully.

---

## 21. GLPI Initial Administration

The default GLPI administrator account was used for the initial login.

The administrator password was subsequently changed to a private password.

The new password is not stored in this documentation.

GLPI was then accessible through:

```
http://sd01.northstar.lab
```

---

# Part F — Final SD01 Isolation

## 22. NAT Removal

After the required packages and GLPI installation were completed, the temporary VMware NAT adapter was removed.

The final SD01 network therefore contains only:

```
ens33 → VMnet10
```

No default route remains.

This is important because the NorthStar lab is intended to operate as an isolated infrastructure environment rather than depend on Internet access during normal operation.

---

## 23. Final SD01 Network Verification

Final interface state:

```
lo     → 127.0.0.1
ens33  → 192.168.50.20/24
```

Final route:

```
192.168.50.0/24 dev ens33
```

Connectivity to DC01 remained functional after NAT removal.

---

# Part G — Final Validation

## 24. CL01

Final domain membership:

```
CL01
Domain:       northstar.lab
PartOfDomain: True
DomainRole:   1
```

DNS:

```
northstar.lab → 192.168.50.10
```

---

## 25. DC01

Final targeted diagnostics:

```
dcdiag /test:DNS /test:Advertising /test:NetLogons
```

Passed:

- Connectivity
    
- Advertising
    
- NetLogons
    
- DNS
    
- ForestDnsZones
    
- DomainDnsZones
    
- Schema
    
- Configuration
    
- `northstar` partition
    
- Enterprise DNS checks
    

---

## 26. SD01

Final services:

```
SSH       → active/enabled
Apache    → active/enabled
MariaDB   → active/enabled
GLPI      → accessible
```

HTTP test:

```
http://sd01.northstar.lab
→ HTTP 200
```

Network:

```
SD01 → DC01
192.168.50.20 → 192.168.50.10
```

Connectivity succeeded with no packet loss.

---

# 27. Snapshots

The following recovery points were maintained for the completed infrastructure:

### DC01

```
Foundation-AD-DNS-Healthy
```

### CL01

```
Foundation-Domain-Joined
```

### SD01

```
Foundation-Network-SSH-DNS
Foundation-SD01-GLPI-Ready
```

The `Foundation-SD01-GLPI-Ready` snapshot represents the final SD01 service-server state after GLPI installation and NAT removal.

---

# 28. Final Architecture

At the completion of the Nov 18 work:

```
                         VMnet10
                    192.168.50.0/24
                           │
          ┌────────────────┼────────────────┐
          │                │                │
          ▼                ▼                ▼
       DC01              CL01              SD01
   192.168.50.10     192.168.50.3     192.168.50.20
   Windows Server     Windows 11       Ubuntu Server
   AD DS              Domain Client    Apache
   DNS                                  MariaDB
   GC                                   PHP
                                        GLPI
```

The lab is intentionally isolated from external networks in its final state.

---

# 29. Lessons Learned

### 1. Domain clients depend on DNS

CL01 successfully joined and discovered the domain because it used DC01 as its DNS server.

### 2. Infrastructure services can coexist across operating systems

The NorthStar lab now combines:

- Windows Server
    
- Windows client
    
- Linux server
    
- Active Directory
    
- DNS
    
- Apache
    
- MariaDB
    
- PHP
    
- GLPI
    

This creates a more realistic administration environment than a Windows-only lab.

### 3. Temporary Internet access can be separated from the final lab design

SD01 used NAT temporarily for installation work. After the required software was installed, the NAT adapter was removed.

This preserves the isolated nature of the production-like lab environment.

### 4. Service dependencies matter

The GLPI stack demonstrates a practical dependency chain:

```
GLPI
 │
 ├── Apache
 │
 ├── PHP
 │
 └── MariaDB
```

A failure in one dependency can affect the application even when GLPI itself is installed correctly.

### 5. Recovery points should be created after major milestones

Snapshots provide a controlled way to recover from later experiments, configuration changes, or intentionally introduced faults.

---

# Status

**W3 — DHCP + Join CL01: COMPLETE**

The originally planned W3 client/domain work is complete.

Additional infrastructure completed on the same day:

**SD01 + GLPI service stack: COMPLETE**

The next unfinished project milestone is:

**W4 — OUs, Groups & 25 Users**

This work will establish the structured Active Directory environment required for the later GPO, file-share, permissions, and troubleshooting exercises.