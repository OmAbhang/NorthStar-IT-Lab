# SD01 — Ubuntu Server Setup

**Date:** 2 November 2026  
**Project:** NorthStar ServiceDesk  
**Milestone:** S1-1 — Build SD01  
**Status:** Complete

---

## 1. Objective

Build an Ubuntu Server VM to host the NorthStar ServiceDesk application (GLPI) and provide a Linux environment for server administration practice.

---

## 2. VM Configuration

|Component|Configuration|
|---|---|
|VirtualBox VM Name|`Ubuntu Server`|
|Hostname|`SD01`|
|Operating System|Ubuntu Server 26.04.1 LTS|
|Architecture|AMD64|
|RAM|2 GB|
|CPU|2 vCPU|
|Virtual Disk|30 GB|
|Network Adapter|NAT Network|
|Network Name|`lab-net`|
|SSH Server|OpenSSH|

### Deviation from Project Guide

The original project guide specified:

- Ubuntu Server 24.04 LTS
    
- 25 GB virtual disk
    

The implementation uses:

- Ubuntu Server 26.04.1 LTS
    
- 30 GB virtual disk
    

The change was intentional and does not affect the Linux administration objectives of S1-1.

---

## 3. Ubuntu Server Installation

Ubuntu Server was installed without a graphical desktop environment.

### Installation choices

- Keyboard layout: English (US)
    
- Ubuntu Server installation selected
    
- Third-party drivers: Not selected
    
- Network configuration during installation: DHCP
    
- Proxy: Blank
    
- Storage: Guided entire disk with LVM
    
- Disk encryption: Disabled
    
- Hostname: `SD01`
    
- Administrative user: `server`
    
- Ubuntu Pro: Skipped
    
- OpenSSH Server: Installed
    
- SSH password authentication: Enabled
    
- SSH key import: Not used
    
- Featured snaps: Not installed
    

The system was successfully installed and the `server` account was used for administration.

---

## 4. Initial System Configuration

After installation:

```
sudo apt update && sudo apt full-upgrade -y
```

The package update and full upgrade completed successfully.

A manual reboot was performed afterward.

After reboot, SSH was found to be inactive and was started and enabled manually:

```
sudo systemctl start ssh
sudo systemctl enable ssh
systemctl status ssh --no-pager
```

Final result:

```
Active: active (running)
```

SSH is configured to start automatically at boot.

---

## 5. Network Configuration

### Final SD01 Network Configuration

|Parameter|Value|
|---|---|
|Network Interface|`enp0s3`|
|IPv4 Address|`192.168.50.20/24`|
|Default Gateway|`192.168.50.1`|
|DNS Server|`10.172.102.24`|
|Network|`192.168.50.0/24`|
|DHCP|Enabled|

The address is provided through DHCP with a VirtualBox DHCP reservation for SD01.

The address therefore appears in Ubuntu as a DHCP-assigned address rather than a manually configured Netplan static address.

---

## 6. VirtualBox NAT Network

The existing VirtualBox NAT Network `lab-net` was used.

### NAT Network

|Parameter|Value|
|---|---|
|Network|`192.168.50.0/24`|
|Gateway|`192.168.50.1`|
|DHCP|Enabled|
|DHCP Server|`192.168.50.2`|
|DHCP Pool|`192.168.50.3 – 192.168.50.254`|
|Network Mask|`255.255.255.0`|
|IPv6|Disabled|

The DHCP configuration was inspected using:

```
& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" list dhcpservers
```

### DHCP Reservation

The planned SD01 address `192.168.50.20` was inside the existing DHCP pool.

Instead of modifying the DHCP pool, a per-VM DHCP reservation was created:

```
& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" dhcpserver modify --network="lab-net" --vm="Ubuntu Server" --fixed-address=192.168.50.20
```

Verification confirmed the reservation:

```
Fixed Address: 192.168.50.20
```

After restarting the VM, SD01 received `192.168.50.20`.

---

## 7. Network Verification

Gateway connectivity was verified:

```
ping -c 4 192.168.50.1
```

Result: 4/4 packets received, 0% packet loss.

Internet connectivity was verified:

```
ping -c 4 1.1.1.1
```

Result: 4/4 packets received, 0% packet loss.

The network interface was inspected using:

```
ip addr
```

Final interface:

```
enp0s3
IPv4: 192.168.50.20/24
MAC: 08:00:27:f1:40:4f
```

---

## 8. SSH Configuration and Remote Access

SSH is listening on TCP port `22`.

The following command was used to inspect listening sockets:

```
ss -tuln
```

Important result:

```
tcp LISTEN 0 4096 0.0.0.0:22
tcp LISTEN 0 4096 [::]:22
```

This confirms that SSH is listening for incoming connections on port 22.

### VirtualBox Port Forwarding

A VirtualBox port-forwarding rule was configured:

|Parameter|Value|
|---|---|
|Rule Name|`SSH-SD01`|
|Protocol|TCP|
|Host IP|`127.0.0.1`|
|Host Port|`2221`|
|Guest IP|`192.168.50.20`|
|Guest Port|`22`|

The connection path is:

```
Windows
127.0.0.1:2221
      ↓
VirtualBox lab-net
      ↓
SD01
192.168.50.20:22
      ↓
OpenSSH
```

### Windows SSH Verification

SSH access from Windows PowerShell was successfully tested:

```
ssh -p 2221 server@127.0.0.1
```

The connection succeeded and produced:

```
Welcome to Ubuntu 26.04.1 LTS
server@sd01:~$
```

The logged-in user was verified with:

```
whoami
```

Result:

```
server
```

---

## 9. SSH Log Verification

SSH activity was inspected using:

```
journalctl -u ssh --no-pager -n 10
```

The logs showed SSH listening on port 22 and a successful login:

```
Accepted password for server from 192.168.50.1
```

This provided evidence that the SSH service and remote administration path were functioning correctly.

---

## 10. Linux Command Practice

All 22 commands listed for S1-1 were practiced.

|#|Command|Purpose|
|---|---|---|
|1|`ls`|List files and directories|
|2|`cd`|Change directory|
|3|`pwd`|Display current working directory|
|4|`cat`|Read small text files|
|5|`less`|Read and scroll through larger files|
|6|`nano`|Edit text files|
|7|`grep`|Search for text inside files|
|8|`find`|Search for files and directories|
|9|`cp`|Copy files/directories|
|10|`mv`|Move or rename files/directories|
|11|`rm`|Remove files/directories|
|12|`mkdir`|Create directories|
|13|`chmod`|Change permissions|
|14|`chown`|Change ownership|
|15|`sudo`|Execute commands with elevated privileges|
|16|`apt`|Manage packages|
|17|`systemctl`|Manage systemd services|
|18|`journalctl`|Read systemd journal logs|
|19|`ip`|Inspect network configuration|
|20|`ss`|Inspect network sockets and listening services|
|21|`df`|Check filesystem capacity|
|22|`du`|Check disk usage of files/directories|

### Practical Exercises

The commands were practiced using harmless test operations, including:

- Reading `/etc/hostname`
    
- Inspecting `/etc/passwd`
    
- Creating `/tmp/test.txt`
    
- Editing the file using `nano`
    
- Searching for the file with `find`
    
- Searching file contents with `grep`
    
- Copying the file with `cp`
    
- Renaming the copy with `mv`
    
- Removing the renamed file with `rm`
    
- Creating `/tmp/northstar-test`
    
- Changing directory permissions with `chmod`
    
- Changing directory ownership with `chown`
    
- Checking root privileges with `sudo`
    
- Inspecting the SSH service with `systemctl`
    
- Inspecting SSH logs with `journalctl`
    
- Inspecting network interfaces with `ip`
    
- Inspecting listening sockets with `ss`
    
- Checking filesystem capacity with `df`
    
- Checking directory disk usage with `du`
    

---

## 11. Filesystem Verification

The command:

```
df -h
```

was used to inspect filesystem capacity.

### Root filesystem

|Parameter|Value|
|---|---|
|Size|14 GB|
|Used|5.1 GB|
|Available|8.0 GB|
|Usage|39%|
|Mount|`/`|

### `/boot`

|Parameter|Value|
|---|---|
|Size|2.0 GB|
|Used|96 MB|
|Available|1.7 GB|
|Usage|6%|
|Mount|`/boot`|

The 30 GB virtual disk uses LVM. The root logical volume does not currently consume the entire available virtual disk capacity, leaving additional capacity available inside the volume group.

---

## 12. Disk Usage Practice

The command:

```
du -sh /tmp/northstar-test
```

was used to inspect the disk usage of the test directory.

Result:

```
0       /tmp/northstar-test
```

The directory was empty, so its reported content usage was 0.

This demonstrated the difference between:

- `df` — filesystem-level available/used capacity
    
- `du` — disk usage of specific files/directories
    

---

## 13. Issues Encountered and Resolutions

### Issue 1 — Ubuntu Server has no GUI

Ubuntu Server was installed without a graphical desktop.

**Resolution:** No GUI was required. Server administration is performed through the terminal and SSH.

---

### Issue 2 — VirtualBox console administration was inconvenient

Copying and working with terminal output directly inside the VirtualBox console was inconvenient.

**Resolution:** SSH from Windows PowerShell was configured and successfully tested.

---

### Issue 3 — SSH became inactive after reboot

After reboot, SSH showed:

```
Active: inactive (dead)
```

**Resolution:**

```
sudo systemctl start ssh
sudo systemctl enable ssh
```

SSH was then verified as:

```
Active: active (running)
```

---

### Issue 4 — Planned IP was inside DHCP pool

The planned address `192.168.50.20` was within the DHCP pool `192.168.50.3–192.168.50.254`.

**Resolution:** A VirtualBox DHCP reservation was created for the SD01 VM instead of manually assigning a conflicting static address.

Final SD01 address:

```
192.168.50.20/24
```

---

### Issue 5 — DHCP range was not visible in the VirtualBox GUI

The DHCP pool information was not exposed in the expected GUI section in the installed VirtualBox version.

**Resolution:** `VBoxManage` was used to inspect the DHCP configuration.

---

### Minor command typo during cleanup

The command:

```
rmdir/ tmp/northstar-test
```

was entered accidentally.

Bash returned:

```
-bash: rmdir/: No such file or directory
```

No changes were made.

The correct command was then executed:

```
rmdir /tmp/northstar-test
```

---

## 14. Cleanup

Temporary practice artifacts were removed after completing command practice:

```
rm -f /tmp/test.txt
rmdir /tmp/northstar-test
```

Final verification confirmed that neither path existed.

---

## 15. S1-1 Final Verification

The following requirements were verified:

- Ubuntu Server installed
    
- Hostname configured as `SD01`
    
- Administrative user created
    
- OpenSSH installed
    
- System updated and upgraded
    
- SSH service running
    
- SSH enabled at boot
    
- SD01 connected to `lab-net`
    
- DHCP reservation configured
    
- Final IP verified as `192.168.50.20/24`
    
- Gateway connectivity verified
    
- Internet connectivity verified
    
- VirtualBox SSH port forwarding configured
    
- Windows → SD01 SSH connection verified
    
- SSH listening on port 22 verified
    
- SSH logs inspected
    
- All 22 required Linux commands practiced
    
- Disk capacity verified
    
- Temporary test artifacts removed
    

### S1-1 Status

**COMPLETE**

SD01 is installed, updated, networked, remotely accessible through SSH, and ready for the next NorthStar ServiceDesk milestone.

---

## 16. Learning Outcomes

This milestone provided practical experience with:

- Ubuntu Server installation
    
- Linux command-line administration
    
- APT package management
    
- systemd service management
    
- OpenSSH configuration and troubleshooting
    
- SSH remote administration
    
- IPv4 addressing and CIDR notation
    
- DHCP and DHCP reservations
    
- Default gateways and DNS
    
- VirtualBox NAT Networks
    
- VirtualBox port forwarding
    
- Linux filesystem capacity
    
- Linux disk usage
    
- File permissions
    
- File ownership
    
- Linux system logs
    
- Network socket inspection
    
- Basic server troubleshooting
    

---

## 17. Next Milestone

**S1-2 — Continue the NorthStar ServiceDesk build according to** `**01-IT-desk/GUIDE.md**`**.**