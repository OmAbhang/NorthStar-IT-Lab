# NorthStar IT Lab — Network

## Network

- Network Name: lab-net
- Network Type: NAT Network
- CIDR: 192.168.50.0/24
- Default Gateway: 192.168.50.1
- DHCP Server: 192.168.50.2

## Client 01

- Hostname: CL01
- OS: Windows 11
- IPv4: 192.168.50.3
- Address Assignment: DHCP

## Validation

CL01 successfully received an IP address from the lab-net DHCP
service and successfully reached the NAT gateway.

### Gateway Test

Command:

`ping 192.168.50.1`

Result:

- Sent: 4
- Received: 4
- Lost: 0%