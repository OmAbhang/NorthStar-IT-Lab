# CASE-08: Disk almost full

- **Date:** 2026-11-09
    
- **GLPI ticket number:** #13
    
- **Environment:** CL01
    
- **Technical account:** `NORTHSTAR\Administrator`
    
- **Recovery snapshot:** `S1-8-CASE-08-before-disk-full`
    

## How to create the problem

A large dummy file was created on the system drive to safely simulate a disk-almost-full condition:

```
fsutil file createnew C:\bigfile.dat 50000000000
```

The file size was approximately 46.57 GB.

## Symptom (user's words)

> My disk says it's full and I can't save files.

## Impact / urgency / priority

- **Impact:** Low
    
- **Urgency:** Medium
    
- **Suggested priority:** P4
    
- **GLPI calculated priority:** Low / P4
    

## Tools used

- Windows Settings → System → Storage
    
- PowerShell
    
- `Get-PSDrive`
    
- `fsutil`
    
- `Get-Item`
    
- `Remove-Item`
    
- `Test-Path`
    

## Diagnosis steps

|Step|Command or action|What it told me|
|---|---|---|
|1|`Get-PSDrive C` before reproduction|CL01 had 24.07 GB used and 54.85 GB free before the fault was created.|
|2|`fsutil file createnew C:\bigfile.dat 50000000000`|Created a controlled large dummy file to reproduce the disk-almost-full condition.|
|3|`Get-PSDrive C` after file creation|Disk usage increased to 70.63 GB and free space dropped to 8.28 GB.|
|4|Settings → System → Storage|Windows reported 70.6 GB used, 8.24 GB free, with 46.5 GB categorized as Other.|
|5|`Get-Item C:\bigfile.dat`|Confirmed `bigfile.dat` was 46.57 GB and located at `C:\bigfile.dat`.|

## Root cause

The simulated disk-space problem was caused by the large `C:\bigfile.dat` file consuming approximately 46.57 GB of the system drive.

The file reduced available free space from approximately 54.85 GB to 8.28 GB.

## Fix

The deliberately created dummy file was removed:

```
Remove-Item C:\bigfile.dat -Force
```

The file was then verified as absent:

```
Test-Path C:\bigfile.dat
```

Result:

```
False
```

## Verification

Disk space was checked again after removing the file.

Final state:

```
Used: 24.07 GB
Free: 54.84 GB
```

The workstation returned to essentially the same disk state as before the fault was introduced.

## KB article to link

**Planned S1-9 Knowledge Base article:**  
`KB — Windows Workstation: Disk Almost Full`

The KB article should cover:

- Symptoms of low disk space
    
- Checking Windows Storage
    
- Identifying large files/categories
    
- Safe cleanup methods
    
- Temporary files and Recycle Bin
    
- Avoiding deletion of system-critical files
    
- Verification after cleanup
    

## Time taken / what I learned

**Time taken:** Approximately 15–20 minutes.

### What I learned

- A disk-full report should be verified with actual free-space measurements rather than assumed.
    
- Windows Storage can help identify which category is consuming disk space.
    
- A large file can be used to safely reproduce a disk-space incident in a controlled lab.
    
- Quantitative before/after measurements provide stronger troubleshooting evidence.
    
- The exact offending file should be identified before removing data.
    
- After remediation, disk space should be measured again to verify recovery.
    
- The original Scenario 9 / GLPI Ticket #13 investigated the same user-reported issue but did not reproduce the fault. CASE-08 provided the controlled technical reproduction and remediation.
    

## Outcome

**CASE-08 completed successfully.**

The disk-almost-full condition was deliberately reproduced, diagnosed, remediated, and verified without making permanent changes to the CL01 workstation.