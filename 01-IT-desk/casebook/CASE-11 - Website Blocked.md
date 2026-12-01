# CASE-11: Website Blocked

**Case ID:** CASE-11  
**Ticket:** #12  
**Type:** Incident  
**Category:** Network  
**Impact:** Low  
**Urgency:** Medium  
**GLPI Priority:** P3  
**Requester:** Pooja More (`sales-user2`)  
**Assigned technician:** `tech-l1`  
**Status:** Solved  
**S1-8 status:** **PASS**

---

## 1. Reported Problem

> “Facebook... I mean our CRM site won't open but others do.”

The original service-desk ticket could not identify the actual CRM URL, so the initial S1-6 investigation only verified that general Internet access and DNS were functioning.

For S1-8, a controlled website-blocking fault was reproduced using the Windows hosts file with `example.com` as the test hostname.

---

## 2. Lab Environment

**Client:** CL01  
**Operating system:** Windows 11  
**Domain:** `northstar.lab`  
**Administrative account:** `NORTHSTAR\Administrator`  
**DNS server:** DC01 — `192.168.50.10`

**Known-good baseline snapshot:**

`CL01-Pre-Network-Fault-Healthy-Baseline`

A case-specific snapshot was created before fault injection:

`S1-8-CASE-11-before-website-block`

Description:

> Known-good CL01 state before CASE-11 website-block reproduction. Network and DNS verified working via DC01 before fault injection.

---

## 3. Fault Injection

The Windows hosts file was modified on CL01:

```
C:\Windows\System32\drivers\etc\hosts
```

The following entry was enabled:

```
127.0.0.1       example.com
```

This intentionally redirected `example.com` to the local loopback address instead of its normal public IP address.

---

## 4. Reproduction Evidence

### 4.1 Ping Test

**Command:**

```
ping example.com
```

**Result:**

```
Pinging example.com [127.0.0.1] with 32 bytes of data:
Reply from 127.0.0.1: bytes=32 time<1ms TTL=128
Reply from 127.0.0.1: bytes=32 time<1ms TTL=128
Reply from 127.0.0.1: bytes=32 time<1ms TTL=128
Reply from 127.0.0.1: bytes=32 time<1ms TTL=128

Packets: Sent = 4, Received = 4, Lost = 0 (0% loss)
```

**Finding:** Windows resolved `example.com` to `127.0.0.1`, confirming the hosts-file override was active.

---

### 4.2 Direct DNS Verification

**Command:**

```
nslookup example.com
```

**Result:**

```
Server:  UnKnown
Address:  192.168.50.10

Non-authoritative answer:
Name:    example.com
Addresses:  2606:4700:8d75:72db:f29e:4ba:ef6b:ff98
           172.66.147.243
           104.20.23.154
```

**Finding:** DC01 DNS was healthy and returned legitimate public DNS records.

This demonstrated that the problem was **not a DNS-server failure**. The client-side hosts file was overriding normal name resolution used by the application.

---

### 4.3 Browser Verification

Microsoft Edge was opened on CL01 and directed to:

```
http://example.com
```

Result:

> Hmmm… can't reach this page  
> `example.com refused to connect.`  
> `ERR_CONNECTION_REFUSED`

**Finding:** The hosts-file override redirected the browser to `127.0.0.1`, where no web server was listening on the requested service, producing a connection-refused error.

---

## 5. Diagnosis

### Root Cause

A manually configured entry in the Windows hosts file redirected:

```
example.com → 127.0.0.1
```

This caused applications using the Windows name-resolution path to connect to the local machine instead of the legitimate destination.

### Important Diagnostic Finding

`nslookup` continued to return the real DNS records from:

```
192.168.50.10
```

while:

```
ping example.com
```

resolved to:

```
127.0.0.1
```

This distinction confirmed that the DNS infrastructure itself was functioning correctly.

---

## 6. Remediation

The following line was removed from:

```
C:\Windows\System32\drivers\etc\hosts
```

Removed:

```
127.0.0.1       example.com
```

No DNS-server configuration was changed.

No firewall configuration was changed.

No proxy configuration was changed.

---

## 7. Recovery Verification

After removing the hosts-file entry:

```
ping example.com
```

returned:

```
Pinging example.com [104.20.23.154] with 32 bytes of data:
Reply from 104.20.23.154: bytes=32 time=25ms TTL=55
Reply from 104.20.23.154: bytes=32 time=29ms TTL=55
Reply from 104.20.23.154: bytes=32 time=39ms TTL=55
Reply from 104.20.23.154: bytes=32 time=44ms TTL=55

Packets: Sent = 4, Received = 4, Lost = 0 (0% loss)

Minimum = 25ms
Maximum = 44ms
Average = 34ms
```

**Finding:** Normal public DNS resolution and network connectivity were restored.

---

## 8. Resolution Summary

|Stage|Result|
|---|---|
|Known-good baseline|PASS|
|Fault injected|PASS|
|Fault reproduced|PASS|
|DNS infrastructure checked|PASS|
|Application impact reproduced|PASS|
|Root cause identified|PASS|
|Remediation applied|PASS|
|Recovery verified|PASS|
|**Final verdict**|**PASS**|

---

## 9. GLPI Ticket Lifecycle

**Ticket:** #12

The ticket was investigated as a network incident. The original CRM URL was unavailable, so `example.com` was used only as a controlled lab reproduction target.

The technical investigation established that a client-side hosts-file override can cause a website-specific connectivity failure even when general Internet access and DNS infrastructure are healthy.

Follow-up and solution were recorded in GLPI and the ticket was marked **Solved**.

---

## 10. Lessons Learned

1. A website-specific connectivity problem does not automatically indicate a DNS-server failure.
    
2. The Windows hosts file can override normal hostname resolution.
    
3. `ping` and `nslookup` can produce different results because they use different name-resolution paths.
    
4. Comparing client-side resolution with direct DNS resolution is useful when diagnosing hostname-specific problems.
    
5. Controlled fault injection with a VM snapshot allows safe reproduction and recovery without permanently damaging the workstation.
    

---

## 11. Evidence / Screenshots

Recommended screenshots for the case:

- **01** — Hosts file with `127.0.0.1 example.com` enabled.
    
- **02** — `ping example.com` resolving to `127.0.0.1`.
    
- **03** — `nslookup example.com` returning public DNS records through `192.168.50.10`.
    
- **04** — Edge showing `ERR_CONNECTION_REFUSED`.
    
- **05** — Hosts entry removed.
    
- **06** — Recovery `ping example.com` resolving to the public address.
    

---

## 12. Recovery / Snapshot

After documenting the fault and recovery, restore:

`S1-8-CASE-11-before-website-block`

This returns CL01 to the state that existed immediately before CASE-11 fault injection.

Do **not** modify or delete:

`CL01-Pre-Network-Fault-Healthy-Baseline`

That snapshot is the verified master baseline for future network-fault experiments.