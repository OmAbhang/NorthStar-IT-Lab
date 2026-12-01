# Domain Client Configuration

## 1. Objective

The objective of this lab was to configure a Windows 11 client as a domain member of the `northstar.lab` Active Directory environment.

The client, `CL01`, was configured to use the Domain Controller's DNS service, joined to the `northstar.lab` domain, and verified through domain authentication and network configuration checks.

## 2. Client Environment

The Windows 11 client used in the lab was configured with the following environment:

- **Hostname:** `CL01`
    
- **Operating System:** Windows 11
    
- **Lab network:** `lab-net`
    
- **IPv4 address:** `192.168.50.3`
    
- **Address assignment:** DHCP
    
- **Subnet mask:** `255.255.255.0`
    
- **Default gateway:** `192.168.50.1`
    
- **DHCP server:** `192.168.50.2`
    
- **DNS server:** `192.168.50.10`
    
- **Active Directory domain:** `northstar.lab`
    

The client remained on DHCP for its IP configuration while using the Domain Controller at `192.168.50.10` as its DNS server.

## 3. DNS Configuration

Before joining the domain, the DNS configuration on `CL01` was changed so that the client could resolve the Active Directory domain through the Domain Controller.

The Ethernet adapter was kept on DHCP for IPv4 addressing, while the DNS server was configured manually:

- **DNS server:** `192.168.50.10`
    
- **DNS server:** `DC01`
    
- **Active Directory domain:** `northstar.lab`
    

DNS resolution was tested before attempting the domain join:

```
nslookup northstar.lab
```

The query successfully resolved `northstar.lab` to:

```
192.168.50.10
```

This confirmed that `CL01` could resolve the Active Directory domain through `DC01` before proceeding with the domain join.

## 4. Domain Join

The Windows 11 client was joined to the `northstar.lab` Active Directory domain.

The following steps were performed:

1. The computer name was changed from the default Windows hostname to `CL01`.
    
2. The computer was configured to join the `northstar.lab` domain.
    
3. Domain administrator credentials were provided when prompted.
    
4. Windows displayed the confirmation message:  
    `Welcome to the northstar.lab domain`.
    
5. `CL01` was restarted to complete the domain-join process.
    
6. After reboot, the login screen provided the **Other User** option for domain authentication.
    
7. The client was successfully authenticated using the `NORTHSTAR` domain account.
    

After the restart, `CL01` was a member of the `northstar.lab` domain.

## 5. Authentication Verification

After joining the domain and restarting `CL01`, domain authentication was verified.

The **Other User** option was used at the Windows login screen to authenticate with the `NORTHSTAR` domain account.

After logging in, the following command was executed:

```
whoami
```

The command returned:

```
northstar\administrator
```

This confirmed that the session was authenticated against the `northstar.lab` Active Directory domain rather than using a local Windows account.

## 6. Final Network Verification

After the domain join and successful domain authentication, the final network configuration of `CL01` was verified using:

```
ipconfig /all
```

The verification confirmed:

- **Hostname:** `CL01`
    
- **DNS suffix:** `northstar.lab`
    
- **IPv4 address:** `192.168.50.3`
    
- **Address assignment:** DHCP
    
- **Default gateway:** `192.168.50.1`
    
- **DHCP server:** `192.168.50.2`
    
- **DNS server:** `192.168.50.10`
    

The final configuration confirmed that `CL01` remained connected to the lab network through DHCP while using `DC01` as its DNS server for the Active Directory environment.

## 7. Evidence

The following evidence was collected during the domain client configuration.

### 7.1 DNS Configuration

Before the domain join, `CL01` was configured to use `192.168.50.10` as its DNS server, allowing the client to resolve the `northstar.lab` domain.

### 7.2 Domain Join

Windows confirmed:

```
Welcome to the northstar.lab domain
```

This confirmed that `CL01` was successfully joined to the Active Directory domain.

### 7.3 Domain Authentication

After rebooting and signing in with the domain account, the following command was used:

```
whoami
```

Result:

```
northstar\administrator
```

This verified successful domain authentication.

### 7.4 Final Network Configuration

The final `ipconfig /all` verification confirmed:

- Hostname: `CL01`
    
- IPv4: `192.168.50.3`
    
- Gateway: `192.168.50.1`
    
- DHCP: `192.168.50.2`
    
- DNS: `192.168.50.10`
    
- DNS suffix: `northstar.lab`
    

A VirtualBox snapshot named **CL01 - Domain Joined Baseline** was also created after the domain join and authentication verification.

## 8. Lessons Learned

The domain-join process provided practical experience with configuring and validating a Windows client in an Active Directory environment.

Key lessons learned:

- A Windows client must be able to resolve the Active Directory domain through the correct DNS server before attempting a domain join.
    
- DHCP can continue to provide the client's IP configuration while DNS is manually directed to the Domain Controller.
    
- Changing the computer hostname before joining the domain makes the resulting Active Directory computer account easier to identify and manage.
    
- Successful domain authentication can be verified with the `whoami` command.
    
- `ipconfig /all` provides useful evidence for validating the client's final network and DNS configuration.
    
- A successful domain join establishes the foundation for centralized authentication, Group Policy, and Windows administration.
