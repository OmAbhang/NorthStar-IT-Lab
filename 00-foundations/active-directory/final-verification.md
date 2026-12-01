
# NorthStar IT Lab — Final Foundation Verification

## 1. Objective

Perform end-to-end verification of the NorthStar IT Lab Foundation environment after deploying Active Directory, DNS, domain joining, organizational units, security groups, and Group Policy.

## 2. Lab Environment

|Component|Configuration|
|---|---|
|Domain Controller|DC01|
|Client|CL01|
|Server OS|Windows Server 2025|
|Client OS|Windows 11|
|Domain|northstar.lab|
|Domain Controller IP|192.168.50.10|
|Client IP|192.168.50.3|
|Gateway|192.168.50.1|
|DHCP Server|192.168.50.2|
|DNS Server (client)|192.168.50.10|
|Network|192.168.50.0/24|

## 3. Client Authentication Verification

Command:

`whoami`

Observed output:

`northstar\administrator`

**Result:** Passed. CL01 successfully authenticated using the domain Administrator account.

## 4. Client Network Verification

Command:

`ipconfig /all`

|Parameter|Observed value|
|---|---|
|IPv4 Address|192.168.50.3|
|Subnet Mask|255.255.255.0|
|Default Gateway|192.168.50.1|
|DHCP Server|192.168.50.2|
|DNS Server|192.168.50.10|

**Result:** Passed. CL01 has the expected DHCP configuration and uses DC01 for DNS.

## 5. Connectivity Verification

|Test|Command|Result|
|---|---|---|
|Gateway|`ping 192.168.50.1`|4 sent, 4 received, 0 lost|
|Domain Controller|`ping 192.168.50.10`|4 sent, 4 received, 0 lost|

**Result:** Passed. CL01 can communicate with the gateway and DC01.

## 6. DNS Verification

### 6.1 Domain resolution

Command:

`nslookup northstar.lab`

Observed resolved address: `192.168.50.10`

### 6.2 Domain Controller hostname resolution

Command:

`nslookup DC01.northstar.lab`

Observed resolved address: `192.168.50.10`

### 6.3 LDAP SRV record

Command:

`nslookup -type=SRV _ldap._tcp.dc._msdcs.northstar.lab`

Observed:

- Target: `dc01.northstar.lab`
    
- Port: `389`
    
- Priority: `0`
    
- Weight: `100`
    
- Resolved IPv4: `192.168.50.10`
    

### 6.4 Explicit DNS server verification

The SRV lookup was repeated by explicitly querying `192.168.50.10`. The record resolved successfully.

**Result:** Passed. Domain DNS records and the LDAP service record resolve successfully.

Note: The DNS server appeared as `Unknown` in some nslookup outputs because reverse hostname resolution was not available for its IP address. Forward resolution succeeded.

## 7. Group Policy Verification

Command:

`gpresult /r`

Applied Group Policy Objects:

- NorthStar - WorkStation Security Baseline
    
- Default Domain Policy
    

**Result:** Passed. The workstation security baseline is applied to CL01.

## 8. Windows Firewall Verification

Command:

`netsh advfirewall show allprofiles`

|Profile|State|Firewall Policy|
|---|---|---|
|Domain|ON|BlockInbound, AllowOutbound|
|Private|ON|BlockInbound, AllowOutbound|
|Public|ON|BlockInbound, AllowOutbound|

Configuration note:

- Domain and Private firewall settings were configured through the workstation GPO.
    
- Public firewall was already enabled and was not explicitly configured through this GPO.
    

**Result:** Passed. All three firewall profiles are enabled.

## 9. Domain Controller Diagnostics

Command:

`dcdiag`

Most diagnostic tests passed, including:

- Connectivity
    
- Advertising
    
- SysVolCheck
    
- NetLogons
    
- MachineAccount
    
- ObjectsReplicated
    
- Replications
    
- Services
    
- VerifyReferences
    
- DNS application partition checks
    
- Domain LocatorCheck
    

However, the `SystemLog` test failed due to recorded system errors and warnings.

### 9.1 Observed issues

1. Storage controller reset warnings — Event ID 129 (`storahci`).
    
2. Disk I/O retry warnings.
    
3. DNS LDAP SRV lookup timeout events.
    
4. A dynamic DNS registration failure event.
    
5. Unexpected shutdown and recovery events.
    
6. Time synchronization warning for the forest-root PDC emulator.
    

The `DFSREvent` and `KccEvent` tests displayed warnings but passed their diagnostic tests.

## 10. Storage Investigation

### 10.1 VirtualBox configuration

|Setting|Observed configuration|
|---|---|
|Controller|SATA|
|Controller Type|AHCI|
|Port Count|2|
|Virtual Disk|Windows Server 2025.vdi|
|Host I/O Cache|Disabled|

### 10.2 Host physical disk health

Command:

`Get-PhysicalDisk | Select FriendlyName, HealthStatus, OperationalStatus`

Observed:

|Property|Result|
|---|---|
|Model|SAMSUNG MZAL4512HBLU-00BL2|
|Health Status|Healthy|
|Operational Status|OK|

**Assessment:** The host physical disk reports healthy status. This does not establish the cause of the guest storage-controller warnings.

## 11. Known Issues and Follow-up

The following items remain under observation:

- Investigate recurring Event ID 129 storage-controller resets.
    
- Monitor disk I/O retry and device reset events.
    
- Review DNS timeout and dynamic registration events if they recur.
    
- Review time synchronization configuration for the PDC emulator.
    
- Re-run `dcdiag` after further observation and troubleshooting.
    

No storage-controller changes or disk modifications were made during this investigation.

## 12. Final Assessment

The core NorthStar Foundation environment is operational.

Verified functionality includes:

- Domain authentication
    
- Client network configuration
    
- Gateway and domain controller connectivity
    
- DNS resolution
    
- LDAP SRV record resolution
    
- Group Policy application
    
- Windows Firewall baseline
    

The Domain Controller has unresolved SystemLog warnings and errors that require follow-up.

**Foundation practical build: Complete.**

**Known issues: Documented for future investigation.**