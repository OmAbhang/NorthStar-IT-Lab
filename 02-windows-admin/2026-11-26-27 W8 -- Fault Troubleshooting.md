
**Date:** 26-11-2026 to 27-11-2026  
**Environment:** NorthStar IT Lab  
**Domain:** `northstar.lab`  
**Network:** `192.168.50.0/24`  
**DC:** `DC01` — `192.168.50.10`  
**Client:** `CL01`  
**Hypervisor:** VMware Workstation Pro

---

## Objective

W8 focused on deliberately introducing common Windows/Active Directory and network administration faults, diagnosing them systematically, applying corrective actions, and verifying that normal operation was restored.

The faults covered DNS, routing, Active Directory account lockout, SMB/share permissions, NTFS permissions, and DHCP scope exhaustion.

---

# FAULT-01 — Account Lockout

## Scenario

A domain user account was deliberately locked out to simulate a user being unable to authenticate because of repeated incorrect password attempts.

## Symptom

The user was unable to log in because the domain account had become locked.

## Diagnosis

The account lockout state was checked in the Active Directory environment.

The investigation established that the problem was an **AD account lockout**, rather than an incorrect username, DNS failure, or general domain connectivity problem.

## Root Cause

The test account had reached the configured domain account-lockout threshold.

The domain policy used during the lab included:

- Lockout threshold: **5 failed attempts**
    
- Lockout duration: **15 minutes**
    
- Observation window: **15 minutes**
    

## Fix Applied

The locked account was unlocked through Active Directory administration.

## Verification

The account was confirmed to be available for normal authentication again.

## What I Learned

Account lockout troubleshooting requires distinguishing authentication failures from network/DNS failures. In an enterprise environment, checking the account state and lockout policy is an important early troubleshooting step.

---

# FAULT-02 — Wrong DNS Server

## Scenario

CL01 was deliberately configured with an incorrect DNS server:

`10.255.255.1`

The actual NorthStar DNS server is:

`192.168.50.10`

## Symptom

The client could have network connectivity but could not correctly resolve domain names.

## Diagnosis

The client configuration was checked using:

```
ipconfig /all
```

DNS resolution was tested with:

```
nslookup
```

The configured DNS server was found to be incorrect.

The fault template specifically used DNS-resolution testing to distinguish IP connectivity from name-resolution problems.

## Root Cause

CL01 was pointing to a DNS server that did not provide the NorthStar domain's DNS records.

## Fix Applied

The DNS configuration was restored to the NorthStar DNS server:

```
192.168.50.10
```

The DNS cache was then cleared:

```
ipconfig /flushdns
```

## Verification

DNS resolution was tested again with `nslookup` and normal connectivity/name resolution was restored.

## What I Learned

DNS is critical in an Active Directory environment. A client can have a valid IP address and still fail to communicate correctly with the domain if it is using the wrong DNS server.

---

# FAULT-03 — Wrong Default Gateway

## Scenario

CL01 was deliberately configured with an incorrect default gateway:

```
192.168.50.99
```

The normal lab configuration did not use this incorrect gateway.

## Symptom

The client could communicate with local resources but routing outside the local network was affected.

## Diagnosis

The IP configuration was checked with:

```
ipconfig /all
```

The routing table was inspected with:

```
route print
```

Connectivity testing was also performed against the configured gateway.

The routing table showed that traffic was being sent through the incorrect gateway.

## Root Cause

An invalid default gateway had been configured on CL01.

## Fix Applied

The incorrect gateway configuration was removed/restored to the intended lab configuration.

## Verification

The routing table was checked again and connectivity to the appropriate network resources was verified.

## What I Learned

A wrong default gateway can cause connectivity problems even when the client has a valid IP address and subnet mask. `ipconfig /all` shows the configured values, while `route print` shows how Windows is actually routing traffic.

---

# FAULT-04 — Share Access Denied

## Scenario

A Windows file-share access problem was deliberately introduced to simulate a user being unable to access a shared resource.

The NorthStar lab contains departmental shares such as:

- HR
    
- Finance
    
- IT
    
- Sales
    
- Operations
    
- Public
    

## Symptom

A test user attempted to access a shared folder but received an **Access Denied** condition.

## Diagnosis

The user's group membership and the share-level permissions were examined.

The troubleshooting process distinguished **SMB share permissions** from NTFS permissions.

## Root Cause

The user's effective share-level permissions did not allow the requested access.

## Fix Applied

The relevant share permissions were corrected.

The existing NorthStar permission model uses role/group-based access rather than assigning permissions directly to individual users.

## Verification

The test user was able to access the intended share after the permission correction.

## What I Learned

Windows file-share access depends on more than simply creating a folder. Share permissions and NTFS permissions both affect the final access decision.

---

# FAULT-05 — NTFS Permission Denied

## Scenario

A separate NTFS permission problem was introduced to distinguish filesystem permissions from SMB share permissions.

## Symptom

A user could reach the resource but was denied access to the underlying folder because of NTFS permissions.

## Diagnosis

The folder's Security permissions were examined.

NTFS permissions were checked against the affected user's access.

The troubleshooting approach included examining permissions and effective access rather than assuming the problem was caused by networking.

## Root Cause

The user's effective NTFS permissions did not provide the required access to the folder.

## Fix Applied

The appropriate NTFS permission was restored for the required user/group.

## Verification

The user was able to access the folder after the NTFS permission was corrected.

## What I Learned

SMB share permissions and NTFS permissions are separate security layers. Troubleshooting must identify which layer is denying access before changing permissions.

---

# 
# W8 Summary

| Fault    | Problem                   | Resolution                      | Status    |
| -------- | ------------------------- | ------------------------------- | --------- |
| FAULT-01 | AD account lockout        | Unlock account / verify policy  | Completed |
| FAULT-02 | Incorrect DNS server      | Restore DNS to `192.168.50.10`  | Completed |
| FAULT-03 | Incorrect default gateway | Correct routing configuration   | Completed |
| FAULT-04 | Share access denied       | Correct share-level permissions | Completed |
| FAULT-05 | NTFS permission denied    | Correct NTFS permissions        | Completed |


## Overall Result

W8 successfully demonstrated practical troubleshooting across several layers of a Windows enterprise environment:

- Active Directory authentication
    
- DNS
    
- IPv4 routing
    
- SMB file sharing
    
- NTFS security
    
- DHCP
    

The troubleshooting approach emphasized identifying the **actual fault domain first**, making the smallest appropriate change, and then verifying that the original service was restored.

## Evidence Limitations

Screenshots were not retained for every fault. The lab work itself was completed and validated through command output and configuration checks.

For Fault-06, the final expanded-scope screenshot was retained, while the original 100% utilization screenshot was not.

No faults were recreated solely to obtain missing screenshots.