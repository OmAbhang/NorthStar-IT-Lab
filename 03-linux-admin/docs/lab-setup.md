# LNX01 Lab Setup

## Purpose

LNX01 is the dedicated Linux administration practice server for NorthStar IT Lab. It is separate from SD01, which hosts the production-like GLPI service desk workload.

## System

|Item|Configuration|
|---|---|
|Hostname|`lnx01`|
|Operating System|Ubuntu 26.04.1 LTS|
|Architecture|x86-64|
|Hypervisor|VMware Workstation Pro|
|vCPU|2|
|RAM|2 GB|
|OS Disk|20 GB|
|Network Interface|`ens33`|
|MAC Address|`00:0c:29:16:ce:7e`|

## Network

|Item|Configuration|
|---|---|
|VMware Network|`VMnet10`|
|Network|`192.168.50.0/24`|
|LNX01 IP|`192.168.50.21/24`|
|Gateway|None|
|DNS|`192.168.50.10`|
|Search Domain|`northstar.lab`|

VMnet10 is intentionally isolated from the Internet. LNX01 therefore has no default route and is not expected to reach public Internet addresses.

The verified routing table contains only the local NorthStar network:

```
192.168.50.0/24 dev ens33 proto kernel scope link src 192.168.50.21
```

An Internet connectivity test to `1.1.1.1` returned:

```
ping: connect: Network is unreachable
```

This is expected for the current isolated lab topology.

## SSH Access

OpenSSH Server was installed during the LNX01 installation.

The Windows host can connect to LNX01 using:

```
ssh server@192.168.50.21
```

SSH connectivity was successfully verified.

The initial SSH connection reported a changed host key because the previous LNX01 VM had been deleted and recreated. The old `192.168.50.21` entries were removed from the Windows `known_hosts` file using:

```
ssh-keygen -R 192.168.50.21
```

The new ED25519 host key was then accepted.

## Package Updates

The Sprint 3 guide calls for:

```
sudo apt update
sudo apt full-upgrade -y
```

This was attempted but could not reach the Ubuntu repositories because VMnet10 has no Internet gateway. The operation was stopped rather than modifying the isolated NorthStar network.

Controlled temporary Internet access will be provided later when required for package installation or updates. The permanent NorthStar lab network will remain isolated.

## Verification

Completed L1 verification:

- [x] Hostname verified as `lnx01`
- [x] IP address verified as `192.168.50.21/24`
- [x] `ens33` verified as UP
- [x] OpenSSH connectivity verified from Windows
- [x] VMnet10 routing verified
- [x] Internet isolation verified
- [x] No unnecessary changes made to the NorthStar network