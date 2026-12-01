# Ticket Practice and Case Summary

**Project:** NorthStar IT Lab  
**Project Area:** `01-IT-desk`  
**Milestone:** S1-6 — Ticket Practice, 20 Tickets  
**Planned Dates:** 2026-11-06 to 2026-11-07  
**Service Desk:** GLPI 12.0.1  
**Primary Technician:** `tech-l1`

---

## 1. Objective

The purpose of S1-6 was to practice the complete service-desk ticket lifecycle using realistic IT support scenarios.

The exercise covered:

- Ticket creation
    
- Requester identification
    
- Incident vs. Request classification
    
- ITIL category selection
    
- Impact and urgency assessment
    
- GLPI priority calculation
    
- Technician assignment
    
- L1 investigation
    
- Safe fault reproduction
    
- Follow-up documentation
    
- Solution documentation
    
- Escalation where appropriate
    
- Ticket closure
    

The scenarios intentionally covered multiple departments and common IT service-desk categories rather than repeating the same type of issue.

---

## 2. Ticket Register

|Scenario|GLPI Ticket|Department|Issue|Type|Category|Outcome|
|---|---|---|---|---|---|---|
|1|#4|Finance|Invoice printer error|Incident|Printing|Solved|
|2|#6|HR|Very slow laptop|Incident|Hardware|Solved|
|3|#7|Sales|Forgotten password|Request|Account/Access|Solved|
|4|#8|Operations|Warehouse office has no Internet|Incident|Network|Solved|
|5|#9|IT|Windows updates never finish|Incident|Software|Escalated|
|6|#10|Finance|Certificate warning on websites|Incident|Network|Solved|
|7|#11|HR|7-Zip installation request|Request|Software|Solved|
|8|#12|Sales|CRM website unavailable|Incident|Network|Solved|
|9|#13|Operations|Disk reported as full|Incident|Hardware|Solved|
|10|#14|Finance|Cannot connect to desktop from home|Incident|Network|Solved|
|11|#15|HR|Browser ads/crashes|Incident|Software|Solved|
|12|#16|Sales|Internet works on phone, not laptop|Incident|Network|Solved|
|13|#17|IT|IP address conflict|Incident|Network|Solved|
|14|#18|Finance|Finance folder access denied|Incident|Account/Access|Solved|
|15|#19|Operations|169.254/APIPA address|Incident|Network|Solved|
|16|#20|HR|Sound stopped working|Incident|Hardware|Solved|
|17|#21|Sales|Account reported as locked|Request|Account/Access|Solved|
|18|#22|Finance|Second monitor request|Request|Hardware|Solved|
|19|#23|Operations|User clicked suspicious prize-email link|Incident|Security|Solved|
|20|#24|HR|Suspicious CEO gift-card email|Incident|Security|Solved|

> **Note:** GLPI ticket numbering is not identical to the scenario numbering because earlier ticket activity produced gaps in the ticket IDs. The scenario number is the S1-6 case number; the GLPI number is the actual ticket record.

---

## 3. Scenario Coverage

### Hardware

Scenarios included:

- Slow workstation
    
- Disk-space complaint
    
- Audio failure
    
- Second-monitor request
    

These demonstrated both **incident troubleshooting** and **hardware requests**.

---

### Software

Scenarios included:

- Windows Update failure
    
- 7-Zip installation
    
- Browser instability
    

The Windows Update scenario also demonstrated an **L1 → L2 escalation workflow** when the issue could not be resolved at L1.

---

### Network

Network troubleshooting was the largest portion of the exercise and included:

- Complete network outage
    
- Certificate warning
    
- CRM connectivity issue
    
- Remote desktop connectivity
    
- Incorrect DNS
    
- Duplicate IP address
    
- APIPA address
    

The network scenarios were useful for connecting the GLPI service-desk workflow with the underlying NorthStar IT Lab infrastructure.

---

### Account / Access

Scenarios included:

- Forgotten password
    
- NTFS permission denied
    
- Reported account lockout
    

The account-lockout scenario also demonstrated an important support principle: **do not modify security policy simply to manufacture a fault**. The existing domain policy had an account-lockout threshold of `0`, so the reported lockout could not be safely reproduced without changing the lab's security configuration.

---

### Security

The final two scenarios covered:

- Suspicious prize email with a clicked link
    
- Suspicious CEO gift-card request
    

These were handled as security incidents without opening suspicious links, interacting with the sender, or purchasing gift cards.

---

## 4. Technical Fault Reproduction

Several scenarios used controlled fault reproduction with snapshots or documented casebook procedures.

Examples included:

### Printer spooler fault

The print spooler condition was reproduced and the print queue was cleared safely.

### Network adapter failure

A workstation network adapter was deliberately disabled to reproduce a complete connectivity failure and then restored.

### Duplicate IP

SD01 was temporarily assigned the same address as CL01 to reproduce an IP conflict. ARP information was used to identify the active MAC address, after which SD01 was restored to its intended address.

### NTFS permissions

A controlled folder-permission fault was reproduced using a standard local test account. Access was denied as expected and inherited permissions were restored.

### Wrong DNS configuration

A deliberately incorrect DNS server was configured to demonstrate how name resolution fails even when the network itself may still be available.

---

## 5. Safe Troubleshooting Principles

During S1-6, the following principles were applied:

1. **Use snapshots before deliberate fault reproduction when practical.**
    
2. **Change one thing at a time.**
    
3. **Do not fabricate missing casebook procedures.**
    
4. **Do not troubleshoot unrelated infrastructure problems unless they block the ticket.**
    
5. **Do not change security policy simply to manufacture a fault.**
    
6. **Do not interact with suspicious phishing links or attachments.**
    
7. **Restore deliberately introduced changes after testing.**
    
8. **Document what was actually observed rather than claiming a fault was reproduced when it was not.**
    

---

## 6. Escalation Example

### Ticket #9 — Windows Update

The Windows Update scenario could not be cleanly resolved at L1.

The investigation identified an update error and involved checking the workstation and supporting DNS environment. The issue was documented and handed over as an **L1 → L2 escalation** rather than inventing a resolution.

This demonstrated that a service desk technician should know when to stop troubleshooting and escalate.

---

## 7. Important Non-Reproduction Examples

Not every ticket required or justified a technical fault simulation.

### Ticket #12 — CRM website

The actual CRM URL was not provided, so a fictional CRM endpoint was not invented. General Internet and DNS connectivity were checked and the ticket was documented accordingly.

### Ticket #13 — Disk full

The workstation had approximately 53.62 GB free, so the reported disk-full condition could not be reproduced. No files were unnecessarily deleted.

### Ticket #20 — Audio

The specific FAULT-06 procedure was not available in the current casebook. No unsupported audio configuration changes were made.

### Ticket #21 — Account lockout

The existing AD test account was enabled and not locked out. The domain's lockout threshold was `0`, meaning account lockout was disabled. No domain security policy changes were made merely to reproduce the report.

These cases demonstrate **evidence-based troubleshooting rather than forced troubleshooting**.

---

## 8. Ticket Lifecycle

The standard workflow practiced during the milestone was:

```
Requester
   ↓
Create Ticket
   ↓
Classify Request / Incident
   ↓
Set Category
   ↓
Assess Impact + Urgency
   ↓
GLPI Calculates Priority
   ↓
Assign Technician
   ↓
Investigate
   ↓
Add Follow-up
   ↓
Resolve / Escalate
   ↓
Add Solution
   ↓
Solved
```

---

## 9. Skills Demonstrated

S1-6 provided practical experience with:

- ITIL-style incident management
    
- Request management
    
- Ticket categorization
    
- Impact and urgency assessment
    
- Priority calculation
    
- SLA-aware ticket handling
    
- L1 troubleshooting
    
- L1 → L2 escalation
    
- Active Directory troubleshooting
    
- Windows networking
    
- DNS troubleshooting
    
- DHCP troubleshooting
    
- IP addressing
    
- NTFS permissions
    
- Windows services
    
- Software installation
    
- Security incident handling
    
- Technical documentation
    
- Evidence-based troubleshooting
    

---

## 10. Outcome

**S1-6 — COMPLETE**

All **20 planned ticket scenarios** were completed.

The exercise produced practical GLPI service-desk evidence covering:

- Hardware
    
- Software
    
- Network
    
- Account/Access
    
- Security
    
- Requests
    
- Incidents
    
- Escalation
    
- Safe fault reproduction
    
- Ticket resolution
    

The individual GLPI tickets remain the detailed operational record. This document serves as the **portfolio-level index and summary of the 20-case exercise**.

---

## 11. Evidence

Primary evidence:

- GLPI Tickets **#4–#24** corresponding to the 20 scenarios
    
- Individual ticket follow-ups
    
- Individual ticket solutions
    
- Casebook fault procedures where applicable
    
- VirtualBox snapshots used for controlled fault reproduction
    
- NorthStar IT Lab infrastructure used for technical investigation