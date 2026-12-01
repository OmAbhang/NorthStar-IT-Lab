**Date:** 2026-11-26  
**GLPI Ticket:** N/A  
**Environment:** CL01 — Windows 11 domain client  
**Network:** VMnet10 / `192.168.50.0/24`

---

## 1. Symptom

CL01 was configured with an incorrect default gateway of `192.168.50.99`.

The client could communicate with devices on the local lab subnet, but the configured gateway was not a valid gateway for the NorthStar lab network.

---

## 2. Impact / Priority

**Impact:** Incorrect network routing configuration on CL01.

**Priority:** P2 — Medium

The incorrect gateway could cause connectivity problems for traffic requiring a default route.

---

## 3. Diagnosis

The following checks were performed on **CL01** as `NORTHSTAR\Administrator`.

### IP Configuration

`ipconfig /all` showed:

- IPv4 Address: `192.168.50.3`
    
- Subnet Mask: `255.255.255.0`
    
- Default Gateway: `192.168.50.99`
    
- DNS Server: `192.168.50.10`
    

### Gateway Test

```
ping 192.168.50.99
```

Result:

```
Reply from 192.168.50.3: Destination host unreachable.
```

This confirmed that the configured gateway was unreachable.

### Routing Table

`route print` showed a default route using:

```
0.0.0.0/0 → 192.168.50.99
```

This confirmed that CL01 was attempting to use the incorrect gateway.

**Evidence:** `gateway-fault-diagnosis.png`

---

## 4. Root Cause

The default gateway on CL01 had been incorrectly configured as:

```
192.168.50.99
```

The NorthStar lab uses an isolated VMnet10 network and intentionally does not require a default gateway.

The correct CL01 configuration is therefore:

```
IP Address:      192.168.50.3
Subnet Mask:     255.255.255.0
Default Gateway: [blank]
DNS Server:      192.168.50.10
```

---

## 5. Fix

On **CL01** as `NORTHSTAR\Administrator`:

1. Opened the IPv4 network configuration.
    
2. Removed the incorrect default gateway `192.168.50.99`.
    
3. Kept the existing IP address, subnet mask, and DNS configuration unchanged.
    
4. Verified the resulting configuration using `ipconfig /all`.
    
5. Verified connectivity to DC01 using `ping 192.168.50.10`.
    
6. Verified the routing table using `route print`.
    

---

## 6. Verification

After the fix:

- IPv4 address remained `192.168.50.3`.
    
- Subnet mask remained `255.255.255.0`.
    
- Default gateway was blank.
    
- DNS remained `192.168.50.10`.
    
- DC01 (`192.168.50.10`) was reachable.
    
- The incorrect route through `192.168.50.99` was removed.
    

**Evidence:**

- `gateway-fix-ipconfig.png`
    
- `gateway-fix-routing.png`
    

---

## 7. Prevention / Knowledge Base

When troubleshooting gateway-related connectivity issues:

1. Check `ipconfig /all`.
    
2. Verify the default gateway against the network design.
    
3. Test the gateway with `ping`.
    
4. Inspect routing with `route print`.
    
5. Remember that isolated lab networks may intentionally have **no default gateway**.
    
6. Do not add a gateway simply because a Windows adapter configuration contains a field for one.
    

---

## 8. Time to Resolve

Approximately **15–20 minutes**.

---

## 9. What I Learned

This fault demonstrated how an incorrect default gateway affects IP routing and how to distinguish a gateway problem from a DNS problem.

I also learned that the correct configuration depends on the network architecture. In the NorthStar isolated lab, the absence of a default gateway is intentional, while DNS is provided by DC01 at `192.168.50.10`.