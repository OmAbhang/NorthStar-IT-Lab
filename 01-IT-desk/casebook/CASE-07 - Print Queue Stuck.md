
# CASE-07: Print queue stuck

- **Date:** 2026-11-06
    
- **GLPI ticket number:** #4
    
- **Original scenario:** Scenario 1
    
- **Environment:** CL01
    
- **Technical account:** `NORTHSTAR\Administrator`
    
- **Recovery snapshot:** `S1-6-CASE-07-before-print-queue`
    

## How to create the problem

The Print Spooler service was stopped and a dummy spool file was placed in the Windows print spool directory to simulate a stuck print job.

The spool directory used was:

```
C:\Windows\System32\spool\PRINTERS
```

The Print Spooler service was then started again.

## Symptom (user's words)

> I can't print my invoices, the printer just says error.

## Impact / urgency / priority

- **Impact:** Medium
    
- **Urgency:** High
    
- **Suggested priority:** P2
    
- **GLPI calculated priority:** P2
    

## Tools used

- `services.msc`
    
- `net stop spooler`
    
- `net start spooler`
    
- `C:\Windows\System32\spool\PRINTERS`
    
- PowerShell
    
- Windows service verification
    

## Diagnosis steps

|Step|Command or action|What it told me|
|---|---|---|
|1|Stopped the Print Spooler service|Confirmed the print service could be controlled for safe fault reproduction.|
|2|Created a dummy `CASE07.SPL` file in `C:\Windows\System32\spool\PRINTERS`|Simulated a stuck print job in the Windows print spool.|
|3|Started the Print Spooler service|Reproduced the condition where a stale spool file remained in the print queue.|
|4|Inspected the `PRINTERS` spool directory|Confirmed the dummy spool file was present.|
|5|Cleared the contents of the `PRINTERS` directory|Removed the simulated stuck print job data without deleting the spool directory itself.|
|6|Verified the Print Spooler service|Confirmed the service was running after remediation.|

## Root cause

The simulated print failure was caused by a stuck print-spool file remaining in the Windows Print Spooler queue.

The dummy `CASE07.SPL` file was used to reproduce the condition safely in the NorthStar lab.

## Fix

The Print Spooler queue contents were cleared and the Print Spooler service was restarted.

The cleanup procedure used was:

```
net stop spooler
del /Q C:\Windows\System32\spool\PRINTERS\*.*
net start spooler
```

The spool directory itself was preserved.

## Verification

After remediation:

- The dummy spool file was removed.
    
- The spool directory was empty.
    
- Print Spooler was confirmed to be **RUNNING**.
    
- The ticket was documented with the troubleshooting and remediation steps.
    
- The CL01 recovery snapshot was restored after the controlled experiment.
    

## KB article to link

**Planned S1-9 Knowledge Base article:**

`KB — Windows: Clear a Stuck Print Queue`

The KB article should cover:

- Symptoms of a stuck print queue
    
- Checking the Print Spooler service
    
- Safely stopping the service
    
- Clearing spool files
    
- Restarting the service
    
- Verifying the queue/service afterward
    
- When to escalate to printer/driver troubleshooting
    

## Time taken / what I learned

**Time taken:** Approximately 15–20 minutes.

### What I learned

- The Windows Print Spooler service controls the processing of print jobs.
    
- A stale or corrupted spool file can prevent normal print processing.
    
- The spool queue can be cleared without deleting the spool directory itself.
    
- Service state should be verified after remediation.
    
- A controlled dummy spool file provides a safe way to reproduce the issue in a lab.
    
- A VM snapshot makes the experiment reversible.
    

## Outcome

**CASE-07 completed successfully.**

The stuck print-queue condition was safely reproduced, diagnosed, remediated, verified, and documented.

This case was originally completed as **Scenario 1 / GLPI Ticket #4** during S1-6 and is therefore not being repeated as a new technical exercise during S1-8.