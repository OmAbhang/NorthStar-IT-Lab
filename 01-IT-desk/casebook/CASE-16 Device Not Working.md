
- **Date:** 2026-11-10
    
- **GLPI ticket number:** Not yet assigned
    
- **Environment:** CL01 — Windows 11 lab workstation
    

## How to create the problem

Created snapshot `S1-8-CASE-16-before-device-fault` before making changes.

On CL01, logged in as `NORTHSTAR\Administrator` and used Device Manager to disable the **HID-compliant mouse**.

The network adapter and keyboard were intentionally not modified because similar network/device faults had already been practiced earlier.

## Symptom (user's words)

> My mouse isn't working.

## Impact / urgency / priority

**Impact:** Low  
**Urgency:** Medium  
**Priority:** P3

## Tools to use

- Windows Device Manager
    
- `pnputil /enum-devices /class Mouse`
    
- Driver information/properties
    
- Device enable/disable workflow
    

No driver update, rollback, or uninstall was required.

## Diagnosis steps

|Step|Command or action|What it told me|
|---|---|---|
|1|Device Manager → Keyboards → Standard PS/2 Keyboard|Keyboard was working normally; no need to modify it.|
|2|Device Manager → Mice and other pointing devices|Identified `HID-compliant mouse` as a suitable device for the exercise.|
|3|`pnputil /enum-devices /class Mouse` before fault injection|Confirmed the mouse was originally **Started** and using `msmouse.inf`.|
|4|Device Manager → HID-compliant mouse → Disable device|Reproduced the device-not-working condition safely.|
|5|`pnputil /enum-devices /class Mouse` after disabling|Confirmed `HID-compliant mouse` status changed to **Disabled**.|
|6|Device Manager → HID-compliant mouse → Enable device|Re-enabled the device without changing its driver.|
|7|`pnputil /enum-devices /class Mouse` after remediation|Confirmed `HID-compliant mouse` returned to **Started** status.|

## Root cause

The HID-compliant mouse had been **disabled in Windows Device Manager**.

The driver itself was not identified as faulty. The device was intentionally disabled as part of the lab fault-injection exercise.

## Fix

In Device Manager, right-clicked **HID-compliant mouse** and selected **Enable device**.

No driver installation, rollback, or uninstall was necessary.

## Verification

Final `pnputil /enum-devices /class Mouse` output showed:

```
Device Description:         HID-compliant mouse
Status:                     Started
Driver Name:                msmouse.inf
```

The Microsoft PS/2 Mouse also remained in the **Started** state.

The disabled-device indicator disappeared from Device Manager and the device returned to its previous state.

**Result: PASS**

## KB article to link

**KB-DEVICE-001 — Windows Device Not Working: Device Manager Diagnosis and Recovery**

## Time taken / what I learned

Approximately 15–20 minutes.

Key lessons:

- Check Device Manager before changing drivers.
    
- A device marked **Disabled** is different from a device with a failed driver.
    
- `pnputil` can provide read-only device-status evidence.
    
- Do not uninstall or replace a driver when simply re-enabling the device resolves the problem.
    
- Always create a snapshot before deliberately introducing a fault in a lab environment.