# CASE-10: App will not install or uninstall

- **Date:** 2026-11-09
    
- **GLPI ticket number:** #11
    
- **Original scenario:** Scenario 7
    
- **Environment:** CL01
    
- **Technical account:** `NORTHSTAR\Administrator`
    
- **Recovery snapshot:** `S1-8-CASE-10-before-7zip-uninstall`
    

## How to create the problem

The original Scenario 7 ticket involved a request to install 7-Zip.

The installation had already been successfully completed during S1-6:

```
winget install --id 7zip.7zip --exact
```

For S1-8, the missing uninstall/reinstall lifecycle was tested.

The installed application was first confirmed:

```
winget list --id 7zip.7zip
```

Result:

```
7-Zip 26.06 (x64 edition)  7zip.7zip  26.06.00.0  winget
```

A recovery snapshot was then created before uninstalling the application.

## Symptom (user's words)

> I need 7-Zip installed.

The original ticket was a software installation request. During the S1-8 technical reproduction, the additional failure condition was a WinGet download failure during reinstallation.

## Impact / urgency / priority

- **Impact:** Low
    
- **Urgency:** Low
    
- **Suggested priority:** P4
    
- **GLPI calculated priority:** Low
    
- **GLPI ticket:** #11
    
- **Type:** Request
    
- **Category:** Software
    
- **Assigned technician:** `tech-l1`
    

## Tools used

- WinGet
    
- Windows Settings → Apps → Installed apps
    
- PowerShell
    
- VirtualBox snapshot/recovery
    

## Diagnosis steps

|Step|Command or action|What it told me|
|---|---|---|
|1|`winget list --id 7zip.7zip`|Confirmed that 7-Zip 26.06 was installed before the test.|
|2|Created snapshot `S1-8-CASE-10-before-7zip-uninstall`|Provided a recovery point before changing installed software.|
|3|`winget uninstall --id 7zip.7zip --exact`|7-Zip was successfully found and uninstalled.|
|4|`winget list --id 7zip.7zip`|Returned `No installed package found matching input criteria`, confirming removal.|
|5|Settings → Apps → Installed apps → searched for 7-Zip|Confirmed that 7-Zip was completely absent from the installed applications list.|
|6|`winget install --id 7zip.7zip --exact`|Reinstallation failed with `0x80072ee7`, indicating that the server name/address could not be resolved.|
|7|`winget install --id 7zip.7zip --exact --source winget`|WinGet found 7-Zip 26.06 from the working source, but the GitHub download failed with `InternetOpenUrl() failed` and `0x80072ee7`.|
|8|Restored the VirtualBox snapshot|Returned CL01 to the known-good state with 7-Zip installed.|

## Important failure evidence

Initial reinstall attempt:

```
An unexpected error occurred while executing the command:
WinHttpSendRequest: 12007: The server name or address could not be resolved

0x80072ee7 : unknown error
```

Explicit `winget` source attempt:

```
Found 7-Zip [7zip.7zip] Version 26.06

Downloading https://github.com/ip7z/7zip/releases/download/26.06/7z2606-x64.msi

An unexpected error occurred while executing the command:
InternetOpenUrl() failed.
0x80072ee7 : unknown error
```

## Root cause

The uninstall operation itself was healthy.

The reinstallation failure was caused by a **name-resolution/connectivity problem when WinGet attempted to download the 7-Zip installer from GitHub**.

WinGet was able to identify the package metadata from the `winget` source, but the actual installer download could not be completed.

The error code observed was:

```
0x80072ee7
```

This indicates that the requested server name/address could not be resolved.

No permanent DNS or network configuration changes were made during this case.

## Fix

For the successful uninstall:

```
winget uninstall --id 7zip.7zip --exact
```

successfully removed 7-Zip.

For recovery after the controlled reinstall failure, the VirtualBox snapshot:

```
S1-8-CASE-10-before-7zip-uninstall
```

was restored.

This returned CL01 to its known-good state with 7-Zip installed.

## Verification

After uninstall:

```
No installed package found matching input criteria.
```

Windows Settings → Apps → Installed apps also confirmed that **7-Zip was completely removed**.

The reinstall was intentionally not forced after the download failure. Instead, the recovery snapshot was restored.

This verified that the lab could safely return to its pre-test state.

## KB article to link

**Planned S1-9 Knowledge Base article:**

`KB — Windows: Troubleshooting Application Install and Uninstall Failures`

The KB article should cover:

- Checking whether an application is already installed
    
- Using `winget list`
    
- Installing applications with WinGet
    
- Uninstalling applications with WinGet
    
- Checking Windows Installed Apps
    
- Understanding WinGet source errors
    
- Distinguishing package discovery failures from installer-download failures
    
- Interpreting `0x80072ee7`
    
- Checking network/DNS connectivity when downloads fail
    
- When to retry with an explicit WinGet source
    
- When to escalate instead of modifying system networking unnecessarily
    

## Time taken / what I learned

**Time taken:** Approximately 20–25 minutes.

### What I learned

- Always verify the current application state before modifying software.
    
- A snapshot provides a safe recovery point before uninstalling or changing installed software.
    
- WinGet can successfully identify package metadata while the actual installer download still fails.
    
- `0x80072ee7` is useful evidence of a name-resolution/server-address problem.
    
- Specifying `--source winget` can isolate source-selection issues, but it cannot fix an underlying inability to reach the download location.
    
- Windows Installed Apps provides a second way to verify that an application has been removed.
    
- When a controlled lab experiment produces enough evidence, it is better to document the failure than to perform unrelated network changes.
    
- Snapshot restoration is an effective way to return the workstation to a known-good state after a controlled software test.
    

## Outcome

**CASE-10 completed successfully.**

The application lifecycle was tested safely:

**Installed → Uninstalled → Verified removed → Reinstallation failure reproduced → Snapshot restored**

The uninstall operation succeeded, the reinstall failure was captured with exact error evidence, and the workstation was returned to its known-good state without permanent configuration changes.