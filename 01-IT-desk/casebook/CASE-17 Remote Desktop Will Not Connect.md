- **Date:** 2026-11-10
    
- **GLPI ticket number:** Not yet assigned
    
- **Environment:** CL01 — Windows 11 lab workstation; SD01 used as the remote TCP test host
    

## How to create the problem

Created snapshot `S1-8-CASE-17-before-rdp-firewall` before making changes.

On CL01, logged in as `NORTHSTAR\Administrator`.

Remote Desktop was enabled and verified first:

- `TermService` → Running
    
- TCP 3389 → Listening on `0.0.0.0` and `::`
    

A temporary Windows Defender Firewall rule was then created:

```
New-NetFirewallRule `
  -DisplayName "NorthStar-CASE17-Block-RDP" `
  -Direction Inbound `
  -Protocol TCP `
  -LocalPort 3389 `
  -Action Block `
  -Profile Any
```

The rule was verified as enabled, inbound, and blocking TCP 3389.

## Symptom (user's words)

> I can't connect to my computer through Remote Desktop.

## Impact / urgency / priority

**Impact:** Low  
**Urgency:** Medium  
**Priority:** P3

## Tools to use

- Windows Defender Firewall
    
- Remote Desktop / `TermService`
    
- PowerShell
    
- `Get-NetTCPConnection`
    
- `Get-NetFirewallRule`
    
- `Test-NetConnection` / TCP connectivity testing
    
- SD01 `nc`
    
- VirtualBox snapshots
    

## Diagnosis steps

|Step|Command or action|What it told me|
|---|---|---|
|1|`Get-Service TermService`|Confirmed Remote Desktop service was initially stopped, so it had to be enabled before testing the firewall fault.|
|2|Enabled Remote Desktop in Windows Settings|Started the RDP service and prepared TCP 3389 for testing.|
|3|`Get-NetTCPConnection -LocalPort 3389 -State Listen`|Confirmed TCP 3389 was listening on IPv4 `0.0.0.0` and IPv6 `::`.|
|4|Created `NorthStar-CASE17-Block-RDP`|Introduced a controlled inbound TCP 3389 firewall block.|
|5|`Get-NetFirewallRule -DisplayName "NorthStar-CASE17-Block-RDP"`|Confirmed the rule was enabled, inbound, and set to Block.|
|6|`ping -c 4 192.168.50.3` from SD01|Confirmed SD01 could reach CL01 at the network layer before the TCP test.|
|7|`nc -vz -w 5 192.168.50.3 3389; echo "Exit code: $?"`|TCP 3389 failed with exit code 1 while the explicit firewall block was active.|
|8|Verified CL01 firewall and TCP state|Confirmed RDP remained listening while the firewall rule was blocking inbound TCP 3389.|
|9|Removed `NorthStar-CASE17-Block-RDP`|Removed the intentionally created firewall fault.|
|10|Post-removal TCP test from SD01|Test still failed, but subsequent inspection showed CL01 had `192.168.50.3 (Duplicate)` and an APIPA address. Therefore this result could not be attributed to the CASE-17 firewall rule.|
|11|Restored `S1-8-CASE-17-before-rdp-firewall`|Returned CL01 to its pre-exercise state and removed all CASE-17 changes.|

## Root cause

For the controlled CASE-17 fault, the root cause was an **explicit Windows Defender Firewall rule blocking inbound TCP port 3389**.

The RDP service was running and TCP 3389 was listening, but the firewall rule prevented the inbound TCP connection.

The later post-remediation connectivity failure was **not diagnosed as a firewall problem** because CL01 subsequently showed a duplicate `192.168.50.3` address and an APIPA address. That network condition was outside the intended CASE-17 fault and was not modified during this exercise.

## Fix

Removed the temporary firewall rule:

```
Remove-NetFirewallRule -DisplayName "NorthStar-CASE17-Block-RDP"
```

The rule was subsequently confirmed absent.

The lab was then restored from the pre-exercise VirtualBox snapshot.

## Verification

The controlled fault was successfully reproduced:

- RDP service: **Running**
    
- TCP 3389: **Listening**
    
- Firewall rule: **Enabled / Inbound / Block**
    
- SD01 → CL01 TCP 3389: **Failed, exit code 1**
    

The explicit firewall rule was successfully removed.

A clean post-removal TCP success could not be conclusively demonstrated because CL01 subsequently exhibited an unrelated duplicate-IP/APIPA condition:

```
IPv4 Address: 192.168.50.3 (Duplicate)
Autoconfiguration IPv4 Address: 169.254.250.101
```

Therefore, the post-fix network test is recorded as **inconclusive**, not as a false success.

The CL01 snapshot was restored afterward.

**Result: PASS — controlled firewall fault reproduced and removed; post-remediation network verification limited by unrelated IP duplication.**

## KB article to link

**KB-RDP-001 — Remote Desktop Connection Failure: TCP 3389 and Windows Firewall Diagnosis**

## Time taken / what I learned

Approximately 30–40 minutes.

Key lessons:

- Always verify that `TermService` is running before diagnosing RDP connectivity.
    
- Confirm TCP 3389 is actually listening before blaming the firewall.
    
- Test from another machine rather than relying only on local checks.
    
- A firewall rule can block TCP 3389 even when the RDP service itself is healthy.
    
- Use a clearly named temporary firewall rule so the fault can be removed safely.
    
- A failed post-fix test must not automatically be blamed on the original fault.
    
- The later duplicate-IP/APIPA condition demonstrated why network-layer evidence must be checked before interpreting TCP connectivity results.
    
- Snapshots provide a reliable way to return the lab to its pre-exercise state.