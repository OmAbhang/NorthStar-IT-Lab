# CASE-12: Browser Works Nowhere

**Case ID:** CASE-12  
**Ticket:** #16  
**Type:** Incident  
**Category:** Network  
**Impact:** Low  
**Urgency:** Medium  
**GLPI Priority:** P4  
**Requester:** Pooja More (`sales-user2`)  
**Assigned technician:** `tech-l1`  
**Status:** Solved  
**S1-8 status:** **PASS**

---

## 1. Reported Problem

> “Internet works on my phone but not my laptop.”

The case was selected for S1-8 because the original scenario represented a client-side connectivity problem affecting the browser.

The controlled fault used for reproduction was an invalid manual proxy configuration.

---

## 2. Lab Environment

**Client:** CL01  
**Operating system:** Windows 11  
**Domain:** `northstar.lab`  
**Administrative account:** `NORTHSTAR\Administrator`  
**DNS server:** DC01 — `192.168.50.10`

**Network:**

- Client IP: `192.168.50.3`
    
- Subnet mask: `255.255.255.0`
    
- Default gateway: `192.168.50.1`
    
- DNS server: `192.168.50.10`
    

### Case Snapshot

Before fault injection, the following snapshot was created:

`S1-8-CASE-12-before-proxy`

Description:

> Known-good CL01 state before CASE-12 proxy fault reproduction. Network and DNS verified working via DC01 before fault injection.

The master baseline `CL01-Pre-Network-Fault-Healthy-Baseline` was not modified.

---

## 3. Baseline Verification

Before injecting the proxy fault, the workstation was verified to have working network and DNS connectivity.

### 3.1 IP Configuration

```
ipconfig
```

Relevant result:

```
IPv4 Address . . . . . . . . . . : 192.168.50.3
Subnet Mask . . . . . . . . . . . : 255.255.255.0
Default Gateway . . . . . . . . . : 192.168.50.1
```

### 3.2 DC01 Connectivity

```
ping 192.168.50.10
```

Result:

```
Packets: Sent = 4, Received = 4, Lost = 0 (0% loss)
Minimum = 2ms
Maximum = 7ms
Average = 3ms
```

### 3.3 DNS Verification

```
nslookup example.com
```

DNS server:

```
192.168.50.10
```

Public DNS records were returned successfully, including:

```
104.20.23.154
172.66.147.243
```

**Baseline conclusion:** Network connectivity and DNS were functioning before the proxy fault was introduced.

---

## 4. Initial Proxy State

The WinHTTP proxy configuration was checked:

```
netsh winhttp show proxy
```

Result:

```
Current WinHTTP proxy settings:

    Direct access (no proxy server).
```

This confirmed that WinHTTP itself was not configured with a proxy.

The fault was therefore introduced through the Windows manual proxy configuration used by the browser.

---

## 5. Fault Injection

On CL01:

**Settings → Network & internet → Proxy → Manual proxy setup**

The following manual proxy was enabled:

```
Proxy server: 10.255.255.1
Port: 8080
```

This address represented a deliberately invalid/unreachable proxy for the lab exercise.

---

## 6. Fault Reproduction

### 6.1 Browser Test

Microsoft Edge was opened and directed to:

```
https://www.google.com
```

Result:

> Hmmm… can't reach this page

> google.com took too long to respond

```
ERR_TIMED_OUT
```

**Finding:** Browser connectivity failed after the invalid manual proxy was enabled.

---

## 7. Diagnostic Verification

With the invalid proxy still enabled, basic network connectivity was tested.

### 7.1 Ping Test

```
ping google.com
```

Result:

```
Pinging google.com [142.251.222.206] with 32 bytes of data:
Reply from 142.251.222.206: bytes=32 time=65ms TTL=112
Reply from 142.251.222.206: bytes=32 time=67ms TTL=112
Reply from 142.251.222.206: bytes=32 time=57ms TTL=112
Reply from 142.251.222.206: bytes=32 time=63ms TTL=112

Packets: Sent = 4, Received = 4, Lost = 0 (0% loss)

Minimum = 57ms
Maximum = 67ms
Average = 63ms
```

**Finding:** DNS resolution and direct network connectivity to Google were working despite the browser failure.

This isolated the fault to the browser's proxy path rather than the underlying network or DNS configuration.

---

## 8. Diagnosis

### Root Cause

An invalid manual proxy was configured on CL01:

```
10.255.255.1:8080
```

Microsoft Edge attempted to use the configured proxy for web traffic, but the proxy was unavailable.

This caused browser requests to time out.

### What Was Not the Root Cause

The investigation ruled out:

- DNS failure
    
- Loss of connectivity to DC01
    
- Loss of Internet connectivity
    
- Incorrect client IP configuration
    
- Default gateway failure
    

The successful `ping google.com` test while the browser was failing provided the key diagnostic evidence.

---

## 9. Remediation

The manual proxy was disabled:

**Settings → Network & internet → Proxy → Manual proxy setup**

```
Use a proxy server → Off
```

No network adapter configuration was changed.

No DNS configuration was changed.

No firewall configuration was changed.

No WinHTTP proxy configuration was changed.

---

## 10. Recovery Verification

After disabling the manual proxy, Microsoft Edge was opened again.

The following URL was tested:

```
https://www.google.com
```

**Result:** Google loaded successfully.

**Finding:** Browser connectivity was restored immediately after removing the invalid proxy configuration.

---

## 11. Resolution Summary

|Stage|Result|
|---|---|
|Known-good network baseline|PASS|
|DNS verification|PASS|
|Proxy fault injected|PASS|
|Browser failure reproduced|PASS|
|Direct connectivity tested|PASS|
|Root cause isolated|PASS|
|Proxy disabled|PASS|
|Browser recovery verified|PASS|
|**Final verdict**|**PASS**|

---

## 12. Technical Lesson

This case demonstrates an important service-desk troubleshooting principle:

> **Separate network-layer connectivity from application-layer connectivity.**

The browser failed while:

- DNS worked.
    
- The client had a valid IP address.
    
- The gateway was configured.
    
- DC01 was reachable.
    
- `ping google.com` succeeded.
    

Therefore, repeatedly troubleshooting the network would have been unnecessary. Checking the browser's proxy configuration isolated the actual cause.

---

## 13. Evidence / Screenshots

Recommended screenshots:

- **01** — CL01 baseline IP configuration.
    
- **02** — `nslookup example.com` through DC01.
    
- **03** — Manual proxy configuration showing `10.255.255.1:8080`.
    
- **04** — Edge showing `ERR_TIMED_OUT`.
    
- **05** — `ping google.com` succeeding while proxy fault is active.
    
- **06** — Manual proxy disabled.
    
- **07** — Google loading successfully after remediation.
    

---

## 14. Recovery / Snapshot

After documenting the case, restore:

`S1-8-CASE-12-before-proxy`

This returns CL01 to the known-good state immediately before the CASE-12 fault injection.

Do **not** modify or delete:

`CL01-Pre-Network-Fault-Healthy-Baseline`

---

## 15. Final Case Verdict

**CASE-12 — PASS**

The invalid proxy was successfully:

**Injected → Reproduced → Diagnosed → Remediated → Recovery verified**