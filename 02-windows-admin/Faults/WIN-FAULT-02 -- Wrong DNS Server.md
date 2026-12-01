 **Date:** 2026-11-26
    
- **GLPI ticket:** N/A — no GLPI ticket was created for this lab exercise
    
- **Environment:** CL01 on lab-net
    
- **Sprint / project:** 00-foundations
    

## How to create the fault

A static DNS server was configured on CL01 with the intentionally incorrect address:

`10.255.255.1`

The IP address, subnet mask, and other network settings were left unchanged.

## Symptom (user's words)

> I can reach the server, but DNS names are not resolving.

## Impact and priority

- **Impact:** CL01 could communicate with DC01 by IP address, but DNS name resolution was unavailable.
    
- **Urgency:** Medium — DNS resolution is required for normal domain and network-name operations.
    
- **Priority:** P2 — the issue affected one workstation and there was no evidence of a wider network outage.
    

## Diagnosis

|Step|Command or action|What it told me|
|---|---|---|
|1|`ipconfig /all` on CL01|Confirmed that the configured DNS server was `10.255.255.1`, which was incorrect for the NorthStar lab.|
|2|`ping 192.168.50.10`|Confirmed that CL01 could successfully reach DC01 at the network layer.|
|3|`nslookup example.com`|Failed with **No response from server**, confirming that the configured DNS server was not responding.|
|4|`nslookup northstar.lab`|Failed with **No response from server**, confirming that the NorthStar domain could not be resolved using the incorrect DNS server.|
|5|Reviewed the network configuration|Confirmed that the problem was isolated to the DNS server configuration rather than connectivity to DC01.|

## Root cause

The CL01 workstation was configured to use the incorrect DNS server:

`10.255.255.1`

The NorthStar lab uses **DC01 (**`**192.168.50.10**`**) as the DNS server** for the `northstar.lab` domain.

Because CL01 was querying the incorrect, non-responsive DNS server, DNS name resolution failed.

## Fix applied

The DNS server configuration on CL01 was changed from:

`10.255.255.1`

to:

`192.168.50.10`

The DNS resolver cache was then flushed using:

```
ipconfig /flushdns
```

## Verification

The DNS configuration was verified using:

```
nslookup northstar.lab
```

The lookup successfully returned:

```
Server:  192.168.50.10

Name:    northstar.lab
Address: 192.168.50.10
```

Connectivity to DC01 was also verified:

```
ping 192.168.50.10
```

Result:

- 4 packets sent
    
- 4 packets received
    
- 0% packet loss
    

This confirmed that DNS resolution and connectivity to DC01 were working after remediation.

## Prevention / related KB article

- Ensure domain-joined Windows clients use the internal Active Directory DNS server.
    
- Verify DNS configuration with `ipconfig /all` when name resolution fails.
    
- Use `nslookup` to identify which DNS server is being queried.
    
- Test connectivity to the DNS server separately from DNS resolution.
    
- Avoid changing multiple network settings simultaneously during troubleshooting.
    

**Related KB:** Wrong DNS Server / DNS Resolution Troubleshooting

## Time taken

Not recorded.

## What I learned

- How to identify the DNS server configured on a Windows workstation.
    
- How to distinguish a network connectivity problem from a DNS resolution problem.
    
- How `nslookup` can identify the DNS server being queried.
    
- How to use `ping` to verify connectivity to the DNS server.
    
- How to correct a Windows DNS configuration.
    
- How `ipconfig /flushdns` clears the local DNS resolver cache.
    
- Why domain-joined Windows clients should use the Active Directory DNS server for the domain.