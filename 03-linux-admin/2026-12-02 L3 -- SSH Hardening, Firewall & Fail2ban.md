
**Module:** 3 - Linux Administration  
**Roadmap Date:** 2026-12-02  
**Host:** LNX01  
**IP:** `192.168.50.21`  
**OS:** Ubuntu Server 26.04.1 LTS

---

## Objective

Harden the Linux server baseline by:

- Configuring SSH key-based authentication
    
- Disabling SSH password authentication
    
- Disabling direct root SSH login
    
- Limiting SSH authentication attempts
    
- Enabling UFW with only required inbound ports
    
- Installing and configuring Fail2ban for SSH
    
- Configuring unattended security updates
    
- Verifying system time synchronization
    
- Returning the VM to the isolated NorthStar VMnet10 network after package installation
    

---

## 1. Snapshot

A VMware snapshot was created before making security changes.

**Snapshot:** `before-hardening`

**Description:**

> L3 baseline before SSH hardening, UFW firewall, fail2ban, unattended-upgrades, and time configuration.

---

## 2. SSH Key Authentication

An Ed25519 SSH key was generated on the Windows administration workstation.

The public key was copied to LNX01 and key-based login was tested from a second PowerShell terminal.

Key authentication succeeded using:

```
ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no server@192.168.50.21
```

The SSH key has a passphrase.

**Security note:** The private key and passphrase are not stored in the project repository.

---

## 3. SSH Hardening

The following SSH hardening configuration was installed as:

```
/etc/ssh/sshd_config.d/00-northstar-hardening.conf
```

The configuration includes:

```
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
LoginGraceTime 30
ClientAliveInterval 300
ClientAliveCountMax 2
X11Forwarding no
```

The configuration was validated before reloading SSH:

```
sudo sshd -t
```

No errors were returned.

SSH was then reloaded:

```
sudo systemctl reload ssh
```

Effective SSH settings were verified with:

```
sudo sshd -T | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|maxauthtries|logingracetime|clientaliveinterval|clientalivecountmax|x11forwarding)'
```

Verified effective configuration:

```
port 22
logingracetime 30
maxauthtries 3
clientaliveinterval 300
clientalivecountmax 2
permitrootlogin no
pubkeyauthentication yes
passwordauthentication no
x11forwarding no
```

Password-only SSH access was tested:

```
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password server@192.168.50.21
```

Result:

```
server@192.168.50.21: Permission denied (publickey).
```

This confirmed that password-based SSH authentication is refused while public-key authentication remains available.

---

## 4. UFW Firewall

Initial state:

```
Status: inactive
```

The firewall defaults were configured as:

```
sudo ufw default deny incoming
sudo ufw default allow outgoing
```

Required ports were then allowed:

```
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
```

UFW was enabled:

```
sudo ufw enable
```

Final verification:

```
sudo ufw status verbose
```

Result:

```
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), disabled (routed)

To                         Action      From
--                         ------      ----
22/tcp                     ALLOW IN    Anywhere
80/tcp                     ALLOW IN    Anywhere
22/tcp (v6)                ALLOW IN    Anywhere (v6)
80/tcp (v6)                ALLOW IN    Anywhere (v6)
```

The firewall therefore has a default-deny inbound policy while allowing SSH and HTTP.

Port 80 was allowed because it will be required by the later Nginx web-server task.

---

## 5. Temporary NAT Connectivity for Package Installation

NorthStar's VMnet10 network is intentionally isolated and does not provide Internet access.

A temporary second VMware network adapter was therefore added to LNX01 using NAT.

During this temporary configuration:

```
ens33 → 192.168.50.21/24
ens37 → 192.168.33.129/24
```

Internet connectivity was verified:

```
ping -c 3 1.1.1.1
```

The temporary NAT connection was used to install required packages.

After package installation and configuration, the NAT adapter was removed.

Final network verification confirmed that only the NorthStar interface remained:

```
lo     UNKNOWN  127.0.0.1/8 ::1/128
ens33  UP       192.168.50.21/24
```

Final routing table:

```
192.168.50.0/24 dev ens33 proto kernel scope link src 192.168.50.21
```

There is no default route.

This confirms that LNX01 was returned to the intended isolated VMnet10 environment.

---

## 6. Fail2ban

Fail2ban was not initially installed.

It was installed while the temporary NAT connection was active:

```
sudo apt install -y fail2ban
```

The service was verified as running.

The project `jail.local` configuration was installed as:

```
/etc/fail2ban/jail.local
```

Relevant configuration:

```
[DEFAULT]
ignoreip = 127.0.0.1/8 192.168.50.0/24
bantime  = 1h
findtime = 10m
maxretry = 5

[sshd]
enabled = true
port    = ssh
backend = systemd
```

The NorthStar lab network is included in `ignoreip` so normal lab administration traffic cannot accidentally ban the administrator's lab address.

The configuration was validated:

```
sudo fail2ban-client -t
```

Result:

```
OK: configuration test is successful
```

Fail2ban was restarted to load the configuration:

```
sudo systemctl restart fail2ban
```

The SSH jail was verified:

```
sudo fail2ban-client status sshd
```

Final status:

```
Status for the jail: sshd
|- Filter
|  |- Currently failed: 0
|  |- Total failed:     0
|  `- Journal matches:  _SYSTEMD_UNIT=ssh.service + _COMM=sshd
`- Actions
   |- Currently banned: 0
   |- Total banned:     0
   `- Banned IP list:
```

Fail2ban service state was also verified:

```
sudo systemctl is-enabled fail2ban
sudo systemctl is-active fail2ban
```

Result:

```
enabled
active
```

No deliberate failed-login attack was performed because configuration validation and jail status were sufficient for this baseline task.

---

## 7. Unattended Security Updates

The package was already installed on LNX01:

```
sudo apt install -y unattended-upgrades
```

Result:

```
unattended-upgrades is already the newest version (2.12ubuntu9).
```

The automatic update configuration was enabled through:

```
sudo dpkg-reconfigure -plow unattended-upgrades
```

The configuration dialog was completed with **Yes** to enable automatic download and installation of stable updates.

---

## 8. Time Synchronization

System time was checked using:

```
timedatectl
```

Result:

```
Local time:              Sat 2026-12-02 06:06:46 UTC
Universal time:          Sat 2026-12-02 06:06:46 UTC
RTC time:                Sat 2026-12-02 06:06:45
Time zone:               Etc/UTC (UTC, +0000)
System clock synchronized: yes
NTP service:             active
RTC in local TZ:         no
```

The server was left configured for UTC because the clock was already synchronized and NTP was active.

No timezone change was required.

---

## 9. Final Security Verification

Final SSH verification:

```
sudo sshd -T | grep -E '^(permitrootlogin|passwordauthentication|pubkeyauthentication|maxauthtries)'
```

Result:

```
maxauthtries 3
permitrootlogin no
pubkeyauthentication yes
passwordauthentication no
```

Final Fail2ban verification:

```
enabled
active
```

Final UFW state:

```
Status: active
22/tcp ALLOW
80/tcp ALLOW
```

Final network state:

```
ens33 → 192.168.50.21/24
```

No default route was present.

---

## 10. Final State

LNX01 now has the following security baseline:

|Area|Final State|
|---|---|
|SSH public-key authentication|Enabled|
|SSH password authentication|Disabled|
|Root SSH login|Disabled|
|SSH MaxAuthTries|3|
|SSH login grace period|30 seconds|
|SSH keepalive|300 seconds / 2 counts|
|X11 forwarding|Disabled|
|UFW|Active|
|Default inbound policy|Deny|
|SSH port|22/tcp allowed|
|HTTP port|80/tcp allowed|
|Fail2ban|Enabled and active|
|SSH Fail2ban jail|Enabled|
|Fail2ban max retry|5|
|Fail2ban ban time|1 hour|
|Unattended-upgrades|Enabled|
|NTP|Active|
|Clock synchronized|Yes|
|Timezone|UTC|
|NorthStar network isolation|Restored|

---

## Evidence

No additional screenshots were required for L3.

The important results were verified directly through command output, including:

- SSH effective configuration
    
- Password SSH rejection
    
- UFW active rules
    
- Fail2ban configuration validation
    
- Fail2ban SSH jail status
    
- Unattended-upgrades configuration
    
- NTP/time synchronization
    
- Final isolated network state
    

---

## Result

**L3 — Secure SSH, Firewall, Fail2ban: COMPLETE**

LNX01 has been hardened with key-only SSH authentication, disabled root/password SSH access, a default-deny UFW firewall, Fail2ban protection for SSH, unattended security updates, and synchronized UTC time.

The temporary NAT adapter used for package installation was removed after configuration, restoring the lab's isolated VMnet10 network.