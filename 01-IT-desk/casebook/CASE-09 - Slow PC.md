# CASE-09: Slow PC

- **Date:** 2026-11-06
    
- **GLPI ticket number:** #6
    
- **Original scenario:** Scenario 2
    
- **Environment:** CL01
    
- **Technical account:** `NORTHSTAR\Administrator`
    
- **Recovery snapshot:** `S1-6-CASE-09-before-slow-pc`
    

## How to create the problem

A controlled CPU-load condition was created on CL01 to simulate a slow workstation. The system was monitored during the temporary load and then returned to its normal state.

No permanent startup applications or unnecessary software were installed.

## Symptom (user's words)

> My laptop is so slow I can't finish anything.

## Impact / urgency / priority

- **Impact:** Low
    
- **Urgency:** Medium
    
- **Suggested priority:** P4
    
- **GLPI calculated priority:** Low / P4
    

## Tools used

- Windows Task Manager
    
- Resource monitoring
    
- CPU and memory utilization measurements
    
- Process monitoring
    
- PowerShell
    

## Diagnosis steps

|Step|Command or action|What it told me|
|---|---|---|
|1|Checked CL01 baseline resource usage|CPU was approximately 2–4% and memory usage was approximately 2.2 GB of 4 GB. No runaway process was present at baseline.|
|2|Monitored the workstation while under controlled CPU load|System responsiveness decreased while CPU resources were deliberately consumed.|
|3|Observed running processes and resource utilization|The temporary workload demonstrated how sustained CPU utilization can cause workstation sluggishness.|
|4|Stopped the controlled workload|System responsiveness returned toward the normal baseline.|
|5|Rechecked system resources|No persistent runaway process or abnormal workload remained after the test.|

## Root cause

The simulated slowdown was caused by sustained CPU consumption from a controlled test workload.

The test demonstrated that excessive CPU utilization can make the workstation slow and reduce user responsiveness.

No persistent hardware failure or runaway production process was identified during the investigation.

## Fix

The controlled CPU workload was stopped and the workstation was returned to its normal operating state.

No permanent system configuration changes were required.

The recovery snapshot was restored after the controlled experiment.

## Verification

After the workload was stopped:

- The temporary CPU load was no longer present.
    
- The workstation returned toward its normal responsiveness.
    
- No persistent runaway process was identified.
    
- The original clean workstation state was restored using the recovery snapshot.
    

## KB article to link

**Planned S1-9 Knowledge Base article:**

`KB — Windows: Troubleshooting a Slow Workstation`

The KB article should cover:

- Checking CPU, memory, disk, and network utilization
    
- Identifying high-resource processes
    
- Reviewing Startup apps
    
- Checking Resource Monitor
    
- Safely ending a runaway process
    
- Disabling unnecessary startup applications
    
- Rebooting and verifying performance
    
- When to escalate a persistent performance issue
    

## Time taken / what I learned

**Time taken:** Approximately 15–20 minutes.

### What I learned

- A slow workstation should be investigated using measurable resource utilization rather than assumptions.
    
- Task Manager provides a useful first-level view of CPU and memory consumption.
    
- Resource Monitor can provide additional detail when Task Manager is insufficient.
    
- A controlled workload can demonstrate the relationship between CPU utilization and system responsiveness.
    
- Temporary test conditions should be removed after troubleshooting.
    
- Snapshots make performance experiments reversible.
    

## Outcome

**CASE-09 completed successfully.**

The slow-workstation condition was safely simulated, investigated, and resolved without permanent configuration changes.

This case was originally completed as **Scenario 2 / GLPI Ticket #6** during S1-6 and is therefore not being repeated as a new technical exercise during S1-8.