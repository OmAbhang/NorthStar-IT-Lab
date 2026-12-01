- **Date:** 2026-11-10
    
- **GLPI ticket number:** Not yet assigned
    
- **Environment:** CL01
    
- **Snapshot:** `S1-8-CASE-20-before-duplicate-ip`
    
- **Result:** **BLOCKED — pre-existing duplicate-IP condition**
    

## Symptom

> “Windows says there is an IP address conflict.”

## Impact / Urgency / Priority

- **Impact:** Low
    
- **Urgency:** Medium
    
- **Priority:** P3
    

## Intended Fault

The planned controlled reproduction was to temporarily assign SD01 and CL01 the same IPv4 address and observe the resulting duplicate-IP condition.

The controlled fault was **not introduced** because CL01 already reported its configured address as duplicate before the exercise began.

## Diagnosis

|Step|Command / Action|What it showed|
|---|---|---|
|1|Created snapshot `S1-8-CASE-20-before-duplicate-ip`|Preserved CL01 state|
|2|Checked SD01 IPv4 configuration|SD01 was using `192.168.50.20/24`|
|3|`Get-NetIPConfiguration` on CL01|CL01 had `192.168.50.3` and APIPA `169.254.250.101`|
|4|`Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias "Ethernet"`|`192.168.50.3` was already in `Duplicate` state|
|5|Reviewed baseline before introducing controlled fault|Duplicate-IP condition already existed|

### CL01 evidence

```
IPAddress       PrefixLength AddressState PrefixOrigin SuffixOrigin
---------       ------------ ------------ ------------ ------------
192.168.50.3              24    Duplicate         Dhcp         Dhcp
169.254.250.101           16    Preferred    WellKnown         Link
```

Additional configuration:

```
IPv4DefaultGateway : 192.168.50.1
DNSServer          : 192.168.50.10
```

## Root Cause

The exact source of the existing duplicate-IP condition was **not isolated during this exercise**.

The important finding is that CL01 reported:

```
192.168.50.3 → AddressState: Duplicate
```

before the planned duplicate-IP demonstration was performed.

Therefore, assigning another address to deliberately create a conflict would have contaminated the exercise and made the evidence unreliable.

## Fix

No network changes were made.

The existing condition was intentionally preserved for documentation.

The current CL01 will subsequently be retired and replaced with a clean Windows 11 VM.

## Verification

The pre-existing condition was successfully verified through PowerShell:

```
Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias "Ethernet"
```

The controlled duplicate-IP scenario itself was **not reproduced**.

**Result: BLOCKED.**

## KB Article

**KB-PENDING — Windows Duplicate IP Address Troubleshooting**

A finalized KB article will be created after the case is successfully reproduced on the replacement CL01.

## Time Taken / What I Learned

This exercise reinforced the importance of establishing a baseline before deliberately reproducing a fault.

A fault that already exists must be distinguished from the fault being intentionally introduced.

Because CL01 already reported `192.168.50.3` as **Duplicate**, the controlled exercise was stopped rather than producing misleading evidence.

The current CL01 will be replaced with a clean Windows 11 VM, after which CASE-20 can be reproduced under controlled conditions.