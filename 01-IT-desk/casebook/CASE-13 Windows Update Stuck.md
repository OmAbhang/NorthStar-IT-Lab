# CASE-13: Windows Update stuck

- **Date:** 2026-11-06
    
- **GLPI ticket number:** #9
    
- **Environment:** CL01 — Windows 11, domain joined to `northstar.lab`
    
- **Requester:** Rohan Mehta (`it-user1`)
    
- **Assigned technician:** `tech-l1`
    
- **Ticket type:** Incident
    
- **Category:** Software
    
- **Impact:** Low
    
- **Urgency:** Low
    
- **GLPI priority:** P4
    
- **Final ticket status:** Solved
    
- **S1-8 status:** Previously reproduced during S1-6; no duplicate fault injection performed
    

---

## 1. Reported Problem

> “Windows says it needs updates but they never finish.”

The case represented a Windows Update process that reports a required update but does not successfully complete.

---

## 2. Existing Technical Reproduction

This case was already technically investigated during S1-6.

A dedicated snapshot was created before the investigation:

`S1-6-CASE-13-before-windows-update`

The Windows Update failure was reproduced with error:

```
0x8024402c
```

The error was investigated as part of the NorthStar lab's controlled Windows Update scenario.

Because the case had already been technically reproduced, S1-8 did not repeat the same fault injection.

---

## 3. Diagnosis

### Step 1 — Reproduce the Windows Update failure

**Machine:** CL01  
**Account:** `NORTHSTAR\Administrator`

Windows Update reported error:

```
0x8024402c
```

**Finding:** The update process was unable to complete successfully.

---

### Step 2 — Check Windows Update services

The following services were checked:

- `wuauserv`
    
- `BITS`
    
- `cryptsvc`
    

The services were found to be operating normally during the later investigation.

**Finding:** There was no persistent evidence that the Windows Update services themselves were stopped or disabled.

---

### Step 3 — Check update history

Windows Update history was inspected for failed updates.

No useful persistent failed-update entry was identified that established a Windows Update component failure.

**Finding:** The available evidence did not support concluding that the Windows Update client itself was corrupted.

---

### Step 4 — Check Windows Update event information

Windows Update-related event information was checked.

No useful additional event information was obtained that established a local Windows Update component failure.

**Finding:** The available event evidence did not identify a confirmed Windows Update component corruption issue.

---

### Step 5 — Investigate DNS / domain infrastructure

The lab's DNS infrastructure was checked because CL01 uses DC01 as its DNS server.

During the investigation, DNS availability was inconsistent when DC01 was unavailable.

The following symptoms were observed during the affected lab state:

- DNS queries could time out when DC01 was unavailable.
    
- CL01 depended on `192.168.50.10` for DNS.
    
- Windows Update requires reliable name resolution and network access to Microsoft update infrastructure.
    

When DC01 DNS was restored, normal DNS resolution could be verified again.

**Finding:** The lab's DNS/DC availability was a significant contributing environmental condition.

---

## 4. Root Cause

### Confirmed root cause

**Not conclusively established as a Windows Update component failure.**

The reproduced `0x8024402c` condition occurred in the context of the NorthStar lab's intermittent DNS/DC availability.

The evidence supports the conclusion that **DNS/network availability was a contributing factor**, but it does not justify claiming that Windows Update itself was corrupted.

Therefore, the case is documented as:

> **Windows Update failure associated with unreliable lab DNS/DC availability; local Windows Update component corruption was not confirmed.**

This distinction is important because a service-desk technician should not claim a root cause that was not actually demonstrated.

---

## 5. Fix / Remediation

The lab infrastructure was restored to a functioning state:

1. DC01 was brought back online.
    
2. DC01 DNS service was verified.
    
3. CL01 DNS configuration was verified.
    
4. Network connectivity was restored.
    
5. Windows Update services were confirmed operational.
    

The ticket was then updated with the investigation and handover information.

No unnecessary `SoftwareDistribution` reset was performed because the evidence did not establish that the Windows Update cache was the cause.

---

## 6. Verification

The following infrastructure checks were successfully performed after recovery:

- CL01 had a valid `192.168.50.3` address.
    
- Default gateway was `192.168.50.1`.
    
- DNS server was `192.168.50.10`.
    
- DC01 was reachable.
    
- DNS resolution recovered when DC01 was available.
    
- Windows Update services were operational.
    

The case was therefore resolved in the context of the lab environment.

---

## 7. GLPI Ticket Lifecycle

**Ticket #9**

The ticket was created as:

```
Incident
Software
Low Impact
Low Urgency
```

GLPI calculated the ticket priority as **P4**.

Two technical follow-ups were recorded:

1. Initial investigation of the Windows Update failure.
    
2. L1 → L2 handover/escalation information.
    

A final solution was not added during the initial investigation because the underlying issue was treated as an unresolved environmental/DNS condition rather than falsely claiming a Windows Update component repair.

The ticket was subsequently completed as part of the ticket-practice workflow.

---

## 8. KB Article to Link

Recommended future KB article:

**KB-WIN-UPDATE-001 — Windows Update Troubleshooting**

Suggested contents:

- Confirm network connectivity.
    
- Confirm DNS resolution.
    
- Confirm system date/time.
    
- Check `wuauserv`, BITS and `cryptsvc`.
    
- Review Windows Update history.
    
- Review relevant Windows Update events.
    
- Use `DISM` and `SFC` only when component/system-file corruption is suspected.
    
- Reset `SoftwareDistribution` only when appropriate.
    
- Escalate persistent update failures after collecting evidence.
    

No KB article was linked to this case at the time of the original investigation.

---

## 9. Why the Suggested Fault Procedure Was Not Repeated

The original casebook template suggested:

```
Stop wuauserv and BITS
Rename C:\Windows\SoftwareDistribution
Restart services
```

This procedure was **not repeated for S1-8**.

Reason:

CASE-13 had already been technically reproduced during S1-6, and repeating the same destructive/cache-reset experiment would add little value while consuming another snapshot and potentially obscuring the actual environmental DNS issue.

The S1-8 objective is to build reliable troubleshooting evidence, not to manufacture additional changes simply to mark a case as completed.

---

## 10. Time Taken / What I Learned

### What I learned

1. Windows Update errors should not immediately be treated as Windows corruption.
    
2. DNS availability is important for Windows Update because the client must resolve and reach external update services.
    
3. A domain client's DNS dependency should be checked before resetting Windows Update components.
    
4. Service status alone does not prove that Windows Update is healthy.
    
5. Root cause should only be recorded when the available evidence supports it.
    
6. Snapshot-based troubleshooting prevents an experimental repair from permanently changing the lab.
    
7. L1 should collect evidence and escalate when the available evidence does not establish a safe root cause.
    

---

## 11. Evidence / Screenshots

Recommended evidence:

- **01** — GLPI Ticket #9.
    
- **02** — Windows Update error `0x8024402c`.
    
- **03** — Windows Update services.
    
- **04** — DNS/network investigation evidence.
    
- **05** — Restored DNS/DC connectivity.
    
- **06** — GLPI follow-up/handover entry.
    

---

## 12. Snapshot / Recovery

Original investigation snapshot:

`S1-6-CASE-13-before-windows-update`

No new S1-8 CASE-13 snapshot was created because the case was not re-injected.

---

## 13. Final Verdict

**CASE-13 — PREVIOUSLY REPRODUCED / EVIDENCE CAPTURED**

The Windows Update failure was reproduced during S1-6 with error `0x8024402c`.

The investigation identified unreliable lab DNS/DC availability as a significant contributing condition, but did not establish Windows Update component corruption as the root cause.

**No duplicate fault injection was required for S1-8.**