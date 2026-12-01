
# DNS Configuration and Verification

## 1. Objective

The objective of this lab was to configure and verify DNS functionality for the `northstar.lab` Active Directory environment.

The DNS service was deployed on `DC01` and configured to provide name resolution for the Active Directory domain and Domain Controller. DNS resolution was then tested to confirm that domain names correctly resolve to the Domain Controller's IP address.

## 2. DNS Environment

The NorthStar lab uses the following DNS environment:

- **DNS server:** `DC01`
    
- **DNS server IP:** `192.168.50.10`
    
- **Active Directory domain:** `northstar.lab`
    
- **Domain Controller FQDN:** `DC01.northstar.lab`
    
- **Lab network:** `192.168.50.0/24`
    
- **Gateway:** `192.168.50.1`
    
- **DHCP server:** `192.168.50.2`
    

`DC01` provides DNS services for the internal `northstar.lab` domain and acts as the primary DNS server for the Windows lab environment.

## 3. DNS Configuration

DNS was installed as part of the Domain Controller deployment on `DC01`.

The DNS configuration was established as part of the Active Directory forest creation:

- DNS Server role installed on `DC01`
    
- DNS server address: `192.168.50.10`
    
- Active Directory domain: `northstar.lab`
    
- Domain Controller FQDN: `DC01.northstar.lab`
    

The Windows Server DNS service provides name resolution for the internal Active Directory domain.

The client configuration was also aligned with the Active Directory DNS infrastructure. `CL01` uses `192.168.50.10` as its DNS server so that it can resolve the `northstar.lab` domain and locate the Domain Controller.

No external public DNS server was configured as the primary DNS server for the domain client.

## 4. DNS Verification

DNS resolution was verified directly from `DC01` using the `nslookup` utility.

The following tests were performed:

```
nslookup northstar.lab
```

Result:

```
192.168.50.10
```

The Domain Controller's fully qualified hostname was also tested:

```
nslookup DC01.northstar.lab
```

Result:

```
192.168.50.10
```

Both DNS queries successfully resolved to the IP address of `DC01`.

This confirmed that the `northstar.lab` domain and `DC01.northstar.lab` hostname were being resolved correctly by the lab's DNS service.

## 5. Evidence

The following evidence was collected during DNS configuration and verification.

### 5.1 DNS Resolution

The `nslookup` tests confirmed that both the Active Directory domain and Domain Controller hostname resolve to the Domain Controller's IP address.

  ![[03-dns-resolution-verification.png]]

The screenshot shows:

- `northstar.lab` resolving to `192.168.50.10`
    
- `DC01.northstar.lab` resolving to `192.168.50.10`
    

This provides direct evidence that DNS resolution for the internal Active Directory environment is functioning correctly.

## 6. Lessons Learned

The DNS configuration reinforced the importance of DNS in an Active Directory environment.

Key lessons learned:

- Active Directory relies heavily on DNS for domain and service discovery.
    
- Domain clients should use the internal Active Directory DNS server rather than relying directly on public DNS servers.
    
- A Domain Controller commonly provides DNS services for the Active Directory domain.
    
- `nslookup` is a useful command-line tool for testing DNS name resolution.
    
- Testing both the domain name and the Domain Controller's FQDN provides practical verification of DNS functionality.
    
- Correct DNS configuration should be verified before troubleshooting Windows domain-join or authentication problems.
