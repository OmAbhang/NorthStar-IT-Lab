- **Date:** 2026-11-10
    
- **GLPI ticket number:** Not yet assigned
    
- **Environment:** CL01
    
- **Snapshot:** `S1-8-CASE-19-before-browser-fault`
    
- **Result:** **BLOCKED — prerequisite DNS/network failure**
    

## Symptom

> “My browser isn't working properly.”

## Impact / Urgency / Priority

- **Impact:** Low
    
- **Urgency:** Medium
    
- **Priority:** P3
    

## Intended Fault

The planned safe reproduction was to introduce a harmless browser-side fault, such as:

- Installing a legitimate browser extension
    
- Changing the homepage
    
- Creating a controlled cache/settings issue
    

The fault was **not introduced** because the browser was already unable to reach required network resources.

## Diagnosis

|Step|Command / Action|What it showed|
|---|---|---|
|1|Restored/created snapshot before exercise|Preserved CL01 state|
|2|Opened Microsoft Edge|Edge displayed `DNS_PROBE_FINISHED_BAD_CONFIG`|
|3|Attempted to access Microsoft Edge resources|Browser could not proceed normally|
|4|`nslookup microsoftedge.microsoft.com`|DNS server `192.168.50.10` gave no response|
|5|Reviewed existing CL01 network state|CL01 had an existing network/DNS problem|

### DNS evidence

```
Server:  UnKnown
Address: 192.168.50.10

*** UnKnown can't find microsoftedge.microsoft.com:
No response from server
```

## Root Cause

The browser fault could not be isolated because **CL01 already had a DNS/network failure before the planned browser fault was introduced**.

The failure was therefore treated as a prerequisite infrastructure problem rather than a browser problem.

## Fix

No browser remediation was performed.

No extension, homepage, cache, or browser configuration was deliberately modified.

The exercise was stopped to avoid contaminating the evidence.

## Verification

The browser-side fault could not be reproduced or verified because the prerequisite network/DNS condition prevented a controlled test.

**Result: BLOCKED.**

## KB Article

**KB-PENDING — Windows Browser Troubleshooting**

A finalized KB article will be created after the case is successfully reproduced on the replacement CL01.

## Time Taken / What I Learned

The exercise demonstrated an important troubleshooting principle:

> **Do not assume that an application is the root cause simply because the user reports an application problem.**

Before modifying the browser, verify the underlying network and DNS path.

The case was intentionally left blocked rather than claiming an unverified browser diagnosis.