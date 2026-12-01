# NorthStar ServiceDesk — Add Assets

**Project:** NorthStar IT Lab  
**Milestone:** S1-5 — Add Assets  
**Date:** 2026-11-06  
**Status:** COMPLETE  
**Platform:** GLPI 12.0.1  
**Server:** SD01  
**Entity:** NorthStar Logistics

---

## 1. Objective

The objective of S1-5 was to build a realistic asset inventory in GLPI representing a small company's IT environment.

The milestone required:

- 15 fake assets
    
- Laptops, monitors, printers and phones
    
- Serial numbers
    
- Assigned users
    
- Locations
    
- CL01 linked as an asset
    
- Verification that assets can have associated tickets
    

The GLPI inventory was configured manually through the web interface rather than by directly modifying the database.

---

## 2. Asset Inventory

The 15-asset inventory was created using the following distribution:

|Asset Type|Quantity|
|---|---|
|Laptops|6|
|Monitors|3|
|Printers|3|
|Phones|3|
|**Total**|**15**|

All assets were configured with:

- Asset name
    
- Status
    
- Location
    
- Type
    
- Manufacturer
    
- Model
    
- Serial number
    
- Inventory number
    
- Assigned user
    
- Comments where appropriate
    

Asset status used:

**In use**

---

## 3. Reference Data Created

Before creating the assets, the required GLPI reference data was configured.

### Locations

- IT Department
    
- HR Department
    
- Finance Department
    
- Sales Department
    
- Operations Department
    

### Status

- In use
    

### Computer Type

- Laptop
    

### Monitor Type

- Standard Monitor
    

### Printer Type

- Office Printer
    

### Phone Type

- Company Phone
    

### Manufacturers

- Lenovo
    
- Dell
    
- HP
    
- Canon
    
- Samsung
    

### Models

**Computer**

- ThinkPad E14 Gen 4
    
- Latitude 5420
    

**Monitor**

- Dell P2422H
    

**Printer**

- Canon imageCLASS LBP6230dw
    

**Phone**

- Samsung Galaxy A54
    

This reference-data approach keeps the CMDB structured instead of entering inconsistent free-text values for every asset.

---

## 4. Created Assets

### Laptops

|Asset|Location|Manufacturer|Model|Serial|Inventory|
|---|---|---|---|---|---|
|NS-LT-001|IT Department|Lenovo|ThinkPad E14 Gen 4|NSLAP001-CL01|NS-INV-001|
|NS-LT-002|HR Department|Lenovo|ThinkPad E14 Gen 4|NSLAP002-HR|NS-INV-002|
|NS-LT-003|Finance Department|Dell|Latitude 5420|NSLAP003-FIN|NS-INV-003|
|NS-LT-004|Sales Department|Dell|Latitude 5420|NSLAP004-SALES|NS-INV-004|
|NS-LT-005|Operations Department|Lenovo|ThinkPad E14 Gen 4|NSLAP005-OPS|NS-INV-005|
|NS-LT-006|HR Department|Lenovo|ThinkPad E14 Gen 4|NSLAP006-HR|NS-INV-006|

### Monitors

|Asset|Location|Manufacturer|Model|Serial|Inventory|
|---|---|---|---|---|---|
|NS-MON-001|IT Department|Dell|Dell P2422H|NSMON001-IT|NS-INV-007|
|NS-MON-002|HR Department|Dell|Dell P2422H|NSMON002-HR|NS-INV-008|
|NS-MON-003|Finance Department|Dell|Dell P2422H|NSMON003-FIN|NS-INV-009|

### Printers

|Asset|Location|Manufacturer|Model|Serial|Inventory|
|---|---|---|---|---|---|
|NS-PRN-001|Finance Department|Canon|Canon imageCLASS LBP6230dw|NSPRΝ001-FIN|NS-INV-010|
|NS-PRN-002|HR Department|Canon|Canon imageCLASS LBP6230dw|NSPRΝ002-HR|NS-INV-011|
|NS-PRN-003|Sales Department|Canon|Canon imageCLASS LBP6230dw|NSPRΝ003-SALES|NS-INV-012|

### Phones

|Asset|Location|Manufacturer|Model|Serial|Inventory|
|---|---|---|---|---|---|
|NS-PHN-001|Sales Department|Samsung|Samsung Galaxy A54|NSPHN001-SALES|NS-INV-013|
|NS-PHN-002|HR Department|Samsung|Samsung Galaxy A54|NSPHN002-HR|NS-INV-014|
|NS-PHN-003|Operations Department|Samsung|Samsung Galaxy A54|NSPHN003-OPS|NS-INV-015|

> **Note:** The serial-number values above are simulated identifiers created specifically for the NorthStar Logistics lab.

---

## 5. CL01 Asset

The existing Windows 11 lab workstation **CL01** was represented in GLPI as:

**Asset:** `NS-LT-001`

Final configuration:

- Status: In use
    
- Location: IT Department
    
- Type: Laptop
    
- Manufacturer: Lenovo
    
- Model: ThinkPad E14 Gen 4
    
- Serial: `NSLAP001-CL01`
    
- Inventory number: `NS-INV-001`
    
- User: Rohan Mehta
    
- Comment: `Simulated workstation representing CL01 in the NorthStar IT Lab.`
    

The asset was initially created before all reference data was available. During final verification, the missing Type, Manufacturer and Model fields were corrected.

---

## 6. Inventory Verification

The GLPI asset lists were checked after creation.

### Computers

Confirmed:

- NS-LT-001
    
- NS-LT-002
    
- NS-LT-003
    
- NS-LT-004
    
- NS-LT-005
    
- NS-LT-006
    

**6/6 laptops present.**

### Monitors

Confirmed:

- NS-MON-001
    
- NS-MON-002
    
- NS-MON-003
    

**3/3 monitors present.**

### Printers

Confirmed:

- NS-PRN-001
    
- NS-PRN-002
    
- NS-PRN-003
    

**3/3 printers present.**

### Phones

Confirmed:

- NS-PHN-001
    
- NS-PHN-002
    
- NS-PHN-003
    

**3/3 phones present.**

### Final inventory count

**15/15 assets created and verified.**

---

## 7. Asset → Ticket Relationship Verification

The `NS-LT-001` computer record was opened and its:

**Tickets**

section was checked.

GLPI displayed:

**No results found**

This is expected because no ticket has yet been associated with the asset.

The important result is that the computer record exposes a dedicated **Tickets** relationship section, confirming that tickets can be associated with the asset.

The actual linked-ticket verification will be completed during **S1-6 Ticket Practice**, when a realistic CL01-related ticket is created and associated with `NS-LT-001`.

This avoids creating an artificial ticket solely for milestone verification.

---

## 8. Optional GLPI Inventory Agent

The GUIDE marks the GLPI inventory agent as optional.

It was **not installed** during S1-5.

The manual inventory is sufficient for this milestone and keeps the lab focused on learning:

- Asset management
    
- CMDB concepts
    
- Ownership
    
- Location tracking
    
- Serial/inventory identification
    
- Asset-ticket relationships
    

---

## 9. Skills Practiced

S1-5 provided practical experience with:

- IT asset inventory
    
- CMDB fundamentals
    
- Asset lifecycle data
    
- Hardware classification
    
- Manufacturer/model normalization
    
- Serial-number tracking
    
- Inventory-number tracking
    
- User-to-asset assignment
    
- Location-based asset organization
    
- Asset-to-ticket relationships
    
- GLPI administration
    

---

## 10. Portfolio Evidence

Evidence captured during S1-5 includes:

1. GLPI computer inventory showing all 6 laptops.
    
2. GLPI monitor inventory showing all 3 monitors.
    
3. GLPI printer inventory showing all 3 printers.
    
4. GLPI phone inventory showing all 3 phones.
    
5. `NS-LT-001` asset record showing its final CL01 configuration.
    
6. `NS-LT-001 → Tickets` showing the asset-ticket relationship section.
    

These demonstrate that the asset inventory was actually configured in GLPI rather than being documentation-only.

---

## 11. Lessons Learned

### 1. Reference data should be created before assets

Creating manufacturers, types and models first prevents incomplete asset records and reduces inconsistent data entry.

### 2. Asset data should be standardized

Using predefined values such as `Laptop`, `Lenovo`, and `ThinkPad E14 Gen 4` is preferable to entering slightly different free-text variations for every asset.

### 3. Asset management and ticket management are connected

A service desk should not treat tickets and hardware as completely separate records. Linking a ticket to the affected asset provides technicians with useful context for troubleshooting and historical analysis.

### 4. Empty ticket history does not mean the relationship is broken

`NS-LT-001` currently has no linked tickets because no relevant ticket has been created yet. The presence of the Tickets section confirms that the relationship is available.

---

## 12. S1-5 Completion Checklist

- Create 15 fake assets
    
- Create 6 laptops
    
- Create 3 monitors
    
- Create 3 printers
    
- Create 3 phones
    
- Add serial numbers
    
- Assign users
    
- Assign locations
    
- Link CL01 as `NS-LT-001`
    
- Correct CL01 asset Type/Manufacturer/Model
    
- Verify all 15 assets
    
- Verify asset Tickets relationship
    
- Verify an actual linked ticket — deferred to S1-6
    
- Install GLPI inventory agent — optional, not required
    

---

# Status

## S1-5 — ADD ASSETS: COMPLETE

**15/15 assets created and verified.**

The only deferred verification is confirming an actual ticket appearing under an asset. This will be performed naturally during S1-6 when ticket practice begins.

**Next milestone:** S1-6 — Ticket Practice, 20 Tickets.