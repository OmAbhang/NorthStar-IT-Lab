# SOP: Join a PC to the domain

- **Purpose:** Add a Windows client to northstar.lab.
- **Scope:** NorthStar Logistics, domain northstar.lab
- **Owner:** [FILL]  **Last updated:** [FILL]

> This is a DRAFT. Follow it in your lab, fix anything that does not match reality, and add screenshots.

## Prerequisites
- Approved ticket; rights to do the task; [FILL]

## Steps
1. Confirm the PC gets DHCP and DNS 192.168.50.10 (`ipconfig /all`).
2. Check name resolution: `nslookup northstar.lab`.
3. Rename the PC following the naming standard (for example CL02), restart.
4. Join: Settings > System > About > Domain or workgroup, or `Add-Computer -DomainName northstar.lab -Credential NORTHSTAR\Administrator -Restart`.
5. After restart, log in as a domain user.
6. In ADUC move the computer object to OU=Workstations.
7. Run `gpupdate /force` and `gpresult /r` to confirm policies apply.
8. Record the asset in GLPI.

## Verification
[FILL: what you check to prove it worked]

## Rollback
Remove from the domain (switch to a workgroup) and delete the stale computer object in AD.

## Notes / known issues
[FILL]
