- **Date:** 2026-11-09
    
- **GLPI ticket number:** Not yet assigned
    
- **Environment:** CL01 — Windows 11, domain-joined to `northstar.lab`
    
- **S1-8 status:** Completed
    
- **Result:** PASS
    

## How to create the problem (safe, in your lab)

A dedicated local test account was created to represent a user's profile:

```
CL01\ProfileTest
```

The account was kept as a standard user and was populated with representative user data:

- `Documents\Work` — 20 test documents
    
- `Desktop\Projects` — 10 test project files
    
- `Downloads\Reports` — 10 test report files
    
- `Desktop\ProfileTest-important.txt` — additional test data
    

A second standard local account was then created to represent the replacement profile:

```
CL01\ProfileRepair
```

The old profile was **not deliberately corrupted at the Windows registry level**. Instead, the exercise focused on the safe help-desk recovery workflow: create a clean replacement profile and selectively migrate user data without copying the old profile's configuration.

## Symptom (user's words)

> My Windows profile is corrupted and I can't use my normal account properly. Can you create a new profile and move my files over?

## Impact / urgency / priority

- **Impact:** Low
    
- **Urgency:** Medium
    
- **Priority:** P3
    

The scenario is treated as a workstation/user-profile issue rather than a complete system outage.

## Tools to use

- Windows local user management
    
- PowerShell
    
- Robocopy
    
- Windows user profiles
    
- File Explorer
    
- Administrator account for protected profile access
    

## Diagnosis steps

|Step|Command or action|What it told me|
|---|---|---|
|1|Created `CL01\ProfileTest` as a standard user|Provided a disposable user profile for the exercise.|
|2|Logged into `ProfileTest`|Confirmed Windows successfully created `C:\Users\ProfileTest`.|
|3|Created representative Documents, Desktop and Downloads data|Established known user data that should survive profile replacement.|
|4|Created `CL01\ProfileRepair` as a second standard user|Provided a clean replacement profile.|
|5|Logged into `ProfileRepair`|Confirmed Windows created a fresh `C:\Users\ProfileRepair` profile.|
|6|Attempted Robocopy from `ProfileTest` while logged in as `ProfileRepair`|Returned **ERROR 5 — Access is denied**, demonstrating that a standard user cannot simply access another user's protected profile.|
|7|Logged in as `NORTHSTAR\Administrator` and repeated the migration|User data copied successfully with zero failed files.|
|8|Verified migrated data from the replacement profile|Confirmed 20 Documents, 10 Projects and 10 Reports were present.|
|9|Checked the replacement profile's `NTUSER.DAT` and `AppData`|Confirmed the replacement profile had its own newly created profile configuration rather than the old profile's configuration being cloned.|
|10|Opened `Document-1.txt` from the replacement profile|Confirmed the migrated file contents were readable and intact.|

## Root cause

The exercise demonstrated the **profile-replacement scenario**, rather than intentionally corrupting the Windows profile.

The key operational issue identified during migration was the security boundary between user profiles. A standard user could not directly read the protected `ProfileTest` profile and received:

```
ERROR 5 (0x00000005)
Accessing Source Directory ... Access is denied.
```

An administrator was therefore required to perform the controlled data migration.

## Fix

A clean replacement profile was created:

```
CL01\ProfileRepair
```

Only user data was migrated from the old profile.

Migrated:

- Documents
    
- Desktop project files
    
- Downloads/reports
    

Intentionally **not migrated**:

- `NTUSER.DAT`
    
- old `AppData`
    
- old profile registry/configuration
    
- cached application state
    
- other profile-specific configuration
    

This prevents potentially damaged profile configuration from being blindly carried into the replacement profile.

## Verification

Migration completed successfully with:

```
Documents\Work     20 files
Desktop\Projects   10 files
Downloads\Reports  10 files
```

Robocopy reported:

```
FAILED    0
```

The replacement profile was then used directly to read a migrated document:

```
NorthStar test document 1
```

The old profile remained protected from the standard replacement user, confirming that the migration respected Windows profile permissions.

**Final result: PASS**

## KB article to link

**KB-PROFILE-001 — Windows User Profile Recovery and Data Migration**

Recommended procedure:

1. Confirm the problem is profile-specific.
    
2. Create a safe backup/snapshot before making changes.
    
3. Create a clean replacement account/profile.
    
4. Copy user-owned data using an appropriate administrative workflow.
    
5. Do not blindly copy `NTUSER.DAT` or the entire `AppData` directory.
    
6. Verify Documents, Desktop and Downloads.
    
7. Confirm required applications and settings separately.
    
8. Preserve the original profile until the user confirms everything is working.
    
9. Remove the old profile only after approval and verification.
    

## Time taken / what I learned

This exercise demonstrated an important service-desk recovery workflow rather than simply repairing files.

Key lessons:

- Windows user profiles are protected by filesystem permissions.
    
- A standard user cannot automatically access another user's profile.
    
- Administrative privileges may be required for controlled data migration.
    
- A new profile should be treated as a clean environment.
    
- User data should be migrated selectively rather than copying the entire profile.
    
- `NTUSER.DAT` contains profile-specific registry information and should not be blindly copied.
    
- `AppData` can contain application state and configuration that may reproduce the original problem.
    
- The original profile should be preserved until the replacement profile has been fully verified.
    

The most useful practical observation was the **Robocopy ERROR 5 — Access is denied** encountered when attempting the migration as `ProfileRepair`, followed by successful migration using `NORTHSTAR\Administrator`.