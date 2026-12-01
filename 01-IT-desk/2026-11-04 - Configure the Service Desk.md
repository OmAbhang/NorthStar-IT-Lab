# S1-4 — Configure the Service Desk

**Project:** NorthStar ServiceDesk  
**Milestone:** S1-4 — Configure the Service Desk  
**Date:** 2026-11-04  
**Status:** Complete  
**Platform:** GLPI 12.0.1  
**Server:** SD01 — Ubuntu Server 26.04.1 LTS

---

## 1. Objective

Configure GLPI as a small-company service desk with:

- A realistic organizational entity
    
- ITIL-aligned ticket categories
    
- Technician and requester accounts
    
- Business-hour calendar
    
- Priority-based SLA management
    
- Ticket templates
    
- Automatic SLA assignment
    
- Functional requester-to-technician verification
    

---

## 2. Entity

The default GLPI root entity was renamed to:

**NorthStar Logistics**

This provides a realistic organizational context for the service desk.

---

## 3. ITIL Categories

Configured the following category tree:

```
NorthStar Logistics
├── Hardware
│   ├── Laptop/Desktop
│   ├── Monitor
│   └── Printer
├── Software
│   ├── Installation
│   ├── Update
│   └── License
├── Network
│   ├── No connectivity
│   ├── Slow
│   └── VPN
├── Account/Access
│   ├── Password reset
│   ├── Account locked
│   └── Access request
├── Email
│   ├── Cannot send/receive
│   ├── Spam
│   └── Mailbox access
├── Printing
│   ├── Printer offline
│   ├── Print quality
│   └── Driver
└── Security
    ├── Malware
    ├── Phishing
    └── Suspicious activity
```

### Category design rationale

The categories are organized around the type of service or technical problem rather than around individual technicians.

This makes ticket routing and reporting easier.

Examples:

- Connectivity problems → Network
    
- Password/account problems → Account/Access
    
- Email problems → Email
    
- Malware/phishing → Security
    
- Physical equipment → Hardware
    

The tree is intentionally broad at the top level and more specific at the second level. This prevents an overly large category list while still allowing useful ticket classification.

---

## 4. Users

### Technicians

|Username|Name|Profile|
|---|---|---|
|`tech-l1`|L1 Technician|Technician|
|`tech-l2`|L2 Technician|Technician|

### Requesters

|Username|Name|Simulated department/user category|Profile|
|---|---|---|---|
|`hr-user1`|Priya Sharma|HR|Self-Service|
|`hr-user2`|Amit Patil|HR|Self-Service|
|`finance-user1`|Rahul Kulkarni|Finance|Self-Service|
|`finance-user2`|Neha Joshi|Finance|Self-Service|
|`it-user1`|Rohan Mehta|IT|Self-Service|
|`it-user2`|Kunal Shinde|Operations|Self-Service|
|`sales-user1`|Vikram Desai|Sales|Self-Service|
|`sales-user2`|Pooja More|Sales|Self-Service|

Distribution:

- HR — 2
    
- Finance — 2
    
- IT — 1
    
- Operations — 1
    
- Sales — 2
    

> GLPI user categories were used to simulate department distribution for this lab. They are not being treated as a full HR/organizational directory implementation.

All accounts use strong unique passwords. Passwords are intentionally not documented in the project repository.

---

## 5. Business Hours

The existing GLPI **Default** calendar was configured as:

|Day|Working hours|
|---|---|
|Monday|08:00–17:00|
|Tuesday|08:00–17:00|
|Wednesday|08:00–17:00|
|Thursday|08:00–17:00|
|Friday|08:00–17:00|
|Saturday|No working hours|
|Sunday|No working hours|

This calendar is used by the SLA calculations.

---

## 6. Service Levels and SLA Configuration

The project SLA matrix defines:

|Priority|First response / ownership|Target resolution|
|---|---|---|
|P1|15 minutes|4 hours|
|P2|30 minutes|8 hours|
|P3|4 hours|3 days|
|P4|1 day|5 days|

SLA measurements use the configured Monday–Friday 08:00–17:00 business calendar.

### Service levels created

- P1 — 15 min first response / 4 hr target resolution
    
- P2 — 30 min first response / 8 hr target resolution
    
- P3 — 4 hr first response / 3 day target resolution
    
- P4 — 1 day first response / 5 day target resolution
    

### SLA records

Each service level has separate **Time to Own (TTO)** and **Time to Resolve (TTR)** definitions.

|SLA tier|Time to Own|Time to Resolve|
|---|---|---|
|P1|P1 - Time to Own — 15 min|P1 - Time to Resolve — 4 hr|
|P2|P2 - Time to Own — 30 min|P2 - Time to Resolve — 8 hr|
|P3|P3 - Time to Own — 4 hr|P3 - Time to Resolve — 3 days|
|P4|P4 - Time to Own — 1 day|P4 - Time to Resolve — 5 days|

The longer-duration P3/P4 SLAs were configured without forcing the deadline to the end of a working day.

---

## 7. Automatic SLA Assignment

GLPI 12 uses:

**Administration → Rules → Business rules for tickets**

to automatically assign SLA targets based on ticket priority.

The following rules were created and activated:

|GLPI Priority|Assigned SLA|
|---|---|
|Major|P1|
|High|P2|
|Very high|P2|
|Medium|P3|
|Low|P4|
|Very low|P4|

Each rule assigns both:

- SLA Time to own
    
- SLA Time to resolve
    

### Rule-engine verification

All six priority values were individually tested through GLPI's **Test rules engine**.

Every test returned:

**Validation: Yes**

Verified mappings:

```
Major     → P1 - Time to Own / P1 - Time to Resolve
High      → P2 - Time to Own / P2 - Time to Resolve
Very high → P2 - Time to Own / P2 - Time to Resolve
Medium    → P3 - Time to Own / P3 - Time to Resolve
Low       → P4 - Time to Own / P4 - Time to Resolve
Very low  → P4 - Time to Own / P4 - Time to Resolve
```

This confirmed that the rule engine correctly translates GLPI priority into the project's SLA tiers.

---

## 8. Ticket Templates

Created two service-desk templates:

### Password reset

**Comments:**  
`Standard template for user password reset requests`

### New software request

**Comments:**  
`Standard template for new software installation requests`

The built-in **Default** template was left unchanged.

---

## 9. Configuration Verification

### Administrative verification

- Root entity renamed to NorthStar Logistics
    
- ITIL category tree created
    
- Technician accounts created
    
- Requester accounts created
    
- Simulated department distribution created
    
- Business-hours calendar configured
    
- P1 service level configured
    
- P2 service level configured
    
- P3 service level configured
    
- P4 service level configured
    
- TTO and TTR SLA records created
    
- Automatic SLA rules created
    
- All six GLPI priority mappings tested
    
- Password reset ticket template created
    
- New software request ticket template created
    

### Functional Verification

A real requester-to-technician test was performed.

**Test requester:**

- **Name:** Priya Sharma
    
- **Position:** HR Executive
    
- **Username:** `hr-user1`
    

**Ticket:** `#3 — SLA verification P2`

**Ticket values:**

- Urgency: **High**
    
- Impact: **Medium**
    
- Priority: **High**
    
- Category: **Email → Cannot send/receive mail**
    
- Request source: **Helpdesk**
    

The project priority matrix defines:

**Medium impact + High urgency → P2**

The ticket was created by the requester and then opened by `tech-l1`.

The **Service levels** section automatically showed:

- **TTO:** `P2 - Time to Own` — deadline **16:57**
    
- **TTR:** `P2 - Time to Resolve` — deadline **15:27 on 2026-11-06**
    

No SLA was manually assigned to the ticket.

This verified the complete workflow:

```
Requester creates ticket
        ↓
Impact + Urgency
        ↓
GLPI calculates Priority
        ↓
Business rule matches Priority
        ↓
Correct SLA automatically assigned
        ↓
TTO/TTR deadlines calculated
        ↓
Technician sees SLA in ticket
```

Therefore, automatic SLA assignment and business-calendar calculation are **functionally verified**.

---

## 10. Lessons Learned

### GLPI 12 navigation

The GLPI 12 interface uses some different terminology from older GLPI documentation.

For example:

- **Service levels** is used instead of simply referring to an SLA configuration page.
    
- Automatic ticket SLA assignment is configured through:  
    **Administration → Rules → Business rules for tickets**
    

### Priority vs urgency

Urgency and priority are different fields.

A ticket can have:

```
Urgency = High
Impact = Medium
Priority = High
```

The SLA rule operates on the resulting **Priority**, not directly on Urgency.

### SLA assignment vs SLA definition

Creating service levels and SLA records alone does not guarantee that tickets receive them automatically.

The ticket business rules are required to connect ticket priority to the appropriate SLA.

### Business-calendar calculation

The SLA deadline is calculated using the configured working hours rather than simply adding calendar hours.

This was demonstrated by the real Ticket #3 verification.

---

## 11. Configuration Notes

The following administrator-side configuration is now complete:

```
Entity
  ↓
ITIL Categories
  ↓
Users / Profiles
  ↓
Business Calendar
  ↓
Service Levels
  ↓
SLA TTO/TTR definitions
  ↓
Ticket Business Rules
  ↓
Ticket Templates
  ↓
Functional Ticket Verification
```

No requester or technician password is stored in this documentation.

---

## 12. Portfolio Evidence

Recommended evidence for this milestone:

1. NorthStar Logistics entity configuration
    
2. ITIL category tree
    
3. Technician/requester user configuration
    
4. Business-hours calendar
    
5. P1–P4 service levels
    
6. SLA TTO/TTR configuration
    
7. Business rules for ticket priority → SLA
    
8. Rule-engine validation results
    
9. Ticket templates
    
10. Ticket #3 showing:
    

- Impact
    
- Urgency
    
- Priority
    
- Category
    
- Automatically assigned TTO
    
- Automatically assigned TTR
    

The most important functional evidence is **Ticket #3**, because it demonstrates that the configuration works end-to-end rather than merely existing in the administration interface.

---

## 13. Interview Talking Points

### Why use categories?

> I designed the category tree around common IT service domains such as hardware, software, network, account/access, email, printing and security. Each domain has specific subcategories so tickets can be classified consistently and reported on later.

### Why use impact and urgency?

> Priority should reflect both business impact and urgency. A problem affecting many users is more significant than an isolated issue, while urgency represents how quickly the business needs the issue resolved.

### How does the SLA assignment work?

> I configured GLPI business rules to map the calculated ticket priority to the appropriate service level. The rule assigns both time-to-own and time-to-resolve targets.

### How did you verify it?

> I created a real requester ticket rather than relying only on configuration checks. A medium-impact, high-urgency email incident produced a high GLPI priority, automatically received the P2 SLA, and GLPI calculated the TTO and TTR deadlines using the configured business calendar.

### What did you learn?

> I learned that defining an SLA is not enough. The service desk also needs the rule layer that connects ticket priority to the SLA. I verified both the rule engine and the complete requester-to-technician workflow.

---

## 14. Status

**S1-4 — Configure the Service Desk: COMPLETE ✅**

All required configuration and functional verification for this milestone has been completed.

**Next milestone:** S1-5 — Add Assets