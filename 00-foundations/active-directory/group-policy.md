# Group Policy Configuration

## 1. Objective

The objective of this lab is to implement and verify centralized Windows configuration using **Group Policy** in the `northstar.lab` Active Directory environment.

The lab will demonstrate how a Group Policy Object (GPO) can be created on the Domain Controller, linked to an appropriate Active Directory scope, applied to a Windows client, and verified from the client system.

The configuration will also provide practical experience with:

- GPO creation and management
    
- GPO linking
    
- Centralized Windows configuration
    
- Policy refresh using `gpupdate`
    
- Policy verification using `gpresult`
    
- Basic Group Policy troubleshooting

## 2. Group Policy Environment

The Group Policy lab is configured within the following Active Directory environment:

|Component|Configuration|
|---|---|
|Domain|`northstar.lab`|
|Domain Controller|`DC01`|
|Domain Controller IP|`192.168.50.10`|
|Windows Client|`CL01`|
|Client IP|`192.168.50.3`|
|Client OU|`Lab-Computers`|
|User OU|`Lab-Users`|
|Group OU|`Lab-Groups`|
|Security Group|`IT-Support`|

The GPO will be managed from `DC01` using the **Group Policy Management Console (GPMC)** and applied within the `northstar.lab` Active Directory environment.

The existing Active Directory structure will be used rather than creating additional OUs solely for this lab.

## 3. GPO Creation

A dedicated Group Policy Object was created for workstation security configuration.

- **GPO Name:** `NorthStar - Workstation Security Baseline`
    
- **Linked OU:** `Lab-Computers`
    
- **Target Computer:** `CL01`
    

The GPO was created using the **Group Policy Management Console (GPMC)** on `DC01`.

The GPO is intended to provide centralized security configuration for Windows workstations within the `Lab-Computers` organizational unit.

## 4. GPO Configuration

The following Windows Defender Firewall configuration was applied through the workstation security GPO:

|Firewall Profile|Configuration|
|---|---|
|Domain Profile|Firewall enabled|
|Private Profile|Firewall enabled|
|Public Profile|Not modified|

The configuration establishes a basic centralized firewall baseline for the domain and private network profiles used by the lab workstation.

## 5. GPO Application and Verification

After the workstation security GPO was configured, the policy was tested on `CL01`.

### 5.1 Policy Refresh

The following command was executed on `CL01`:

```
gpupdate /force
```

The command completed successfully for both computer and user policy processing.

### 5.2 GPO Application Verification

The following command was used to verify the Group Policy Objects applied to the client:

```
gpresult /r
```

The output confirmed that the following policies were applied:

- `NorthStar - WorkStation Security Baseline`
    
- `Default Domain Policy`
    

This confirmed that the workstation security GPO was successfully processed by `CL01`.

### 5.3 Firewall Verification

The Windows Firewall configuration was verified using:

```
netsh advfirewall show allprofiles
```

The output showed:

- Domain Profile: **ON**
    
- Private Profile: **ON**
    
- Public Profile: **ON**
    

The Domain and Private profile states are consistent with the firewall configuration applied through the workstation security GPO.

The Public Profile was not explicitly modified during this lab and remained enabled on the client.

## 6. Evidence

The following evidence was collected during the Group Policy configuration and verification process.

### 6.1 GPO Linked to Lab-Computers

The Group Policy Management Console confirmed that `NorthStar - Workstation Security Baseline` was created and linked to the `Lab-Computers` organizational unit.

![[04-gpo-linked-to-lab-computers.png]]

---

### 6.2 GPO Applied to CL01

The `gpresult /r` command confirmed that `NorthStar - WorkStation Security Baseline` was successfully applied to `CL01`.

![[05-gpo-applied-to-cl01.png]]

---

### 6.3 Firewall Configuration Verification

The `netsh advfirewall show allprofiles` command was used to verify the Windows Firewall state on `CL01`.

The Domain and Private profiles were enabled through the workstation security configuration. The Public profile was also enabled on the client but was not explicitly modified by this GPO.

![[cl01-firewall-policy.png]]

## 7. Lessons Learned

This lab provided practical experience with centralized Windows configuration using Active Directory Group Policy.

Key lessons learned:

- Group Policy allows administrators to centrally manage Windows configuration across domain-joined computers.
    
- GPOs can be linked to specific Active Directory organizational units to control their scope.
    
- `gpupdate /force` can be used to immediately request a Group Policy refresh on a client.
    
- `gpresult /r` provides useful information about which Group Policy Objects were applied to a computer.
    
- Windows Defender Firewall settings can be centrally managed through Group Policy.
    
- The Domain and Private firewall profiles were configured through the workstation security GPO.
    
- Existing Windows security settings should be distinguished from settings explicitly configured through a GPO when documenting and troubleshooting policy behavior.
    
- Evidence from both the domain controller and client provides stronger verification than relying on configuration alone.
