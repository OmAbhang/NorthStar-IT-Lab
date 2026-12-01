## 1. Overview

Today we completed **W4 — OUs, Groups and 25 Users** in the NorthStar IT Lab.

**VM:** DC01  
**OS:** Windows Server 2025  
**Account:** `NORTHSTAR\Administrator`

### Objectives

Today we:

- Created the NorthStar OU hierarchy
    
- Created department-based user OUs
    
- Created computer OUs
    
- Created Global Security Groups
    
- Created Domain Local Security Groups
    
- Created 25 Active Directory users
    
- Assigned Department and Job Title attributes
    
- Added users to department Global Groups
    
- Created the IT administrative group membership
    
- Implemented AGDLP group nesting
    
- Verified all group memberships
    

---

# 2. Load the Active Directory PowerShell Module

### Exact command used

```
Import-Module ActiveDirectory
```

### Why

Loads the Active Directory PowerShell module so that AD cmdlets such as `New-ADUser`, `New-ADGroup`, `New-ADOrganizationalUnit`, and `Get-ADGroupMember` can be used.

---

# 3. Prepare Domain Distinguished Names

### Exact commands used

```
$domainDN = (Get-ADDomain).DistinguishedName
```

```
$rootDN = "OU=NorthStar,$domainDN"
```

### Why

`$domainDN` stores the Distinguished Name of the current AD domain.

`$rootDN` builds the Distinguished Name that will be used for the new `NorthStar` root OU.

For this lab:

```
DC=northstar,DC=lab
```

therefore:

```
OU=NorthStar,DC=northstar,DC=lab
```

---

# 4. Create the NorthStar OU Structure

## 4.1 Create the Root OU

### Exact command used

```
New-ADOrganizationalUnit -Name "NorthStar" -Path $domainDN -ProtectedFromAccidentalDeletion $true
```

### Why

Creates the main `NorthStar` OU directly under the domain.

`-ProtectedFromAccidentalDeletion $true` protects the OU from accidental deletion.

---

## 4.2 Create Main Child OUs

### Exact command used

```
foreach ($ou in "Users","Computers","Groups","Service Accounts","Disabled Users") {
    New-ADOrganizationalUnit -Name $ou -Path $rootDN -ProtectedFromAccidentalDeletion $true
}
```

### Why

Creates the five main organizational containers under `NorthStar` in one loop:

```
Users
Computers
Groups
Service Accounts
Disabled Users
```

Using a loop avoids manually running five separate commands.

---

## 4.3 Create Department OUs

### Exact command used

```
foreach ($department in "HR","Finance","IT","Sales","Operations") {
    New-ADOrganizationalUnit -Name $department -Path "OU=Users,$rootDN" -ProtectedFromAccidentalDeletion $true
}
```

### Why

Creates department-specific OUs underneath:

```
NorthStar
└── Users
    ├── HR
    ├── Finance
    ├── IT
    ├── Sales
    └── Operations
```

This gives us a clean structure for organizing users by department.

---

## 4.4 Create Computer OUs

### Exact command used

```
foreach ($computerOU in "Workstations","Servers") {
    New-ADOrganizationalUnit -Name $computerOU -Path "OU=Computers,$rootDN" -ProtectedFromAccidentalDeletion $true
}
```

### Why

Separates workstation computers from servers:

```
NorthStar
└── Computers
    ├── Workstations
    └── Servers
```

This will be useful later for Group Policy and Windows administration.

---

# 5. Verify the OU Structure

### Exact command used

```
Get-ADOrganizationalUnit -Filter * |
    Select-Object Name, DistinguishedName |
    Sort-Object DistinguishedName
```

### Why

Retrieves all OUs, displays their names and Distinguished Names, and sorts them for easier verification.

The output confirmed:

```
NorthStar
├── Users
│   ├── HR
│   ├── Finance
│   ├── IT
│   ├── Sales
│   └── Operations
├── Computers
│   ├── Workstations
│   └── Servers
├── Groups
├── Service Accounts
└── Disabled Users
```

The verification output is recorded in the command log.

---

# 6. Create Global Security Groups

### Exact commands used

```
New-ADGroup -Name "GG-HR" -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

```
New-ADGroup -Name "GG-Finance" -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

```
New-ADGroup -Name "GG-IT" -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

```
New-ADGroup -Name "GG-Sales" -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

```
New-ADGroup -Name "GG-Operations" -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

```
New-ADGroup -Name "GG-IT-Admins" -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

### Why

These groups represent department or administrative membership.

```
GG-HR
GG-Finance
GG-IT
GG-Sales
GG-Operations
GG-IT-Admins
```

The `GG-` naming convention means **Global Group**.

`-GroupScope Global` makes them Global groups.

`-GroupCategory Security` makes them Security groups, allowing them to be used for access control.

The commands are recorded exactly in today's log.

---

# 7. Create Domain Local Security Groups

### Exact commands used

```
New-ADGroup -Name "DL-Share-HR-RW" -GroupScope DomainLocal -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

```
New-ADGroup -Name "DL-Share-Finance-RW" -GroupScope DomainLocal -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

```
New-ADGroup -Name "DL-Share-IT-RW" -GroupScope DomainLocal -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

```
New-ADGroup -Name "DL-Share-Sales-RW" -GroupScope DomainLocal -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

```
New-ADGroup -Name "DL-Share-Operations-RW" -GroupScope DomainLocal -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

```
New-ADGroup -Name "DL-Share-Public-R" -GroupScope DomainLocal -GroupCategory Security -Path "OU=Groups,OU=NorthStar,DC=northstar,DC=lab"
```

### Why

These groups represent the **resource-permission side** of the AGDLP design.

Naming:

```
DL-Share-HR-RW
```

means:

- `DL` = Domain Local
    
- `Share` = intended resource/share
    
- `HR` = HR resource
    
- `RW` = Read/Write
    

`DL-Share-Public-R` represents the intended public read-access group.

**Important:** Actual SMB and NTFS permissions are not configured yet. That is W5.

The exact commands are recorded in the source log.

---

# 8. Define the 25 Users

### Exact command used

```
$users = @(
    @{First="Aarav";Last="Mehta";Sam="amehta";Dept="HR";Title="HR Manager"}
    @{First="Priya";Last="Nair";Sam="pnair";Dept="HR";Title="HR Executive"}
    @{First="Rohan";Last="Iyer";Sam="riyer";Dept="HR";Title="Recruiter"}
    @{First="Sneha";Last="Kulkarni";Sam="skulkarni";Dept="HR";Title="HR Assistant"}

    @{First="Vikram";Last="Shah";Sam="vshah";Dept="Finance";Title="Finance Manager"}
    @{First="Anita";Last="Desai";Sam="adesai";Dept="Finance";Title="Accountant"}
    @{First="Karan";Last="Malhotra";Sam="kmalhotra";Dept="Finance";Title="Accounts Payable Clerk"}
    @{First="Meera";Last="Reddy";Sam="mreddy";Dept="Finance";Title="Payroll Specialist"}
    @{First="Deepak";Last="Joshi";Sam="djoshi";Dept="Finance";Title="Financial Analyst"}

    @{First="Neha";Last="Gupta";Sam="ngupta";Dept="IT";Title="IT Manager"}
    @{First="Arjun";Last="Rao";Sam="arao";Dept="IT";Title="Systems Administrator"}
    @{First="Isha";Last="Bose";Sam="ibose";Dept="IT";Title="Service Desk Analyst"}
    @{First="Manoj";Last="Pillai";Sam="mpillai";Dept="IT";Title="Network Technician"}

    @{First="Farah";Last="Khan";Sam="fkhan";Dept="Sales";Title="Sales Manager"}
    @{First="Rahul";Last="Verma";Sam="rverma";Dept="Sales";Title="Account Executive"}
    @{First="Tanvi";Last="Chopra";Sam="tchopra";Dept="Sales";Title="Account Executive"}
    @{First="Suresh";Last="Menon";Sam="smenon";Dept="Sales";Title="Sales Coordinator"}
    @{First="Divya";Last="Sethi";Sam="dsethi";Dept="Sales";Title="Business Development"}

    @{First="Imran";Last="Qureshi";Sam="iqureshi";Dept="Operations";Title="Operations Manager"}
    @{First="Kavya";Last="Hegde";Sam="khegde";Dept="Operations";Title="Logistics Coordinator"}
    @{First="Nikhil";Last="Patil";Sam="npatil";Dept="Operations";Title="Warehouse Supervisor"}
    @{First="Ritu";Last="Agarwal";Sam="ragarwal";Dept="Operations";Title="Dispatcher"}
    @{First="Sameer";Last="Dutta";Sam="sdutta";Dept="Operations";Title="Fleet Coordinator"}
    @{First="Pooja";Last="Bhatt";Sam="pbhatt";Dept="Operations";Title="Inventory Clerk"}
    @{First="Zubin";Last="Fernandes";Sam="zfernandes";Dept="Operations";Title="Customs Clerk"}
)
```

### Why

Instead of manually entering 25 users one by one, we created a PowerShell array containing the required information for every user.

Each user record contains:

```
First
Last
Sam
Dept
Title
```

This data was then used by the creation loop.

The complete user definition is recorded in today's command log.

---

# 9. Prepare User Creation

### Exact commands used

```
$domainDN = (Get-ADDomain).DistinguishedName
```

```
$rootDN = "OU=NorthStar,$domainDN"
```

```
$password = Read-Host "Enter temporary password" -AsSecureString
```

### Why

The first two commands prepare the domain and `NorthStar` OU paths.

The third command securely asks for one temporary password without displaying it in plain text.

That password was then supplied to the user-creation process.

**The actual password is intentionally not documented.**

---

# 10. Create All 25 Users

### Exact command used

```
foreach ($u in $users) {
    $ou = "OU=$($u.Dept),OU=Users,$rootDN"

    New-ADUser `
        -Name "$($u.First) $($u.Last)" `
        -GivenName $u.First `
        -Surname $u.Last `
        -SamAccountName $u.Sam `
        -UserPrincipalName "$($u.Sam)@northstar.lab" `
        -Title $u.Title `
        -Department $u.Dept `
        -Path $ou `
        -AccountPassword $password `
        -Enabled $true
}
```

### Why

This loop creates all 25 AD users automatically.

For every user:

```
First + Last
       ↓
Full Name
```

```
Sam
 ↓
SAM Account Name
```

```
Sam@northstar.lab
       ↓
User Principal Name
```

```
Dept
 ↓
Correct department OU
```

The command also enables each account and applies the temporary password.

The exact creation command is recorded in the source log.

---

# 11. Verify the 25 Users

### Exact command used

```
Get-ADUser -Filter * -SearchBase "OU=Users,OU=NorthStar,DC=northstar,DC=lab" |
    Select-Object Name, SamAccountName, Department, Title, DistinguishedName |
    Sort-Object Department, Name
```

### Why

This verifies that the users were created under the `NorthStar\Users` hierarchy and displays:

- Name
    
- SAM account name
    
- Department
    
- Job Title
    
- Distinguished Name
    

The initial verification showed that the users were in the correct department OUs, but the `Department` and `Title` properties displayed blank.

---

# 12. Correct Department and Job Title Attributes

### Exact command used

```
foreach ($u in $users) {
    Set-ADUser -Identity $u.Sam `
        -Department $u.Dept `
        -Title $u.Title
}
```

### Why

The initial user creation placed the users in the correct OUs, but verification showed the Department and Title attributes were blank.

`Set-ADUser` was therefore used to explicitly set those attributes for all 25 users.

---

# 13. Verify Department and Job Title

### Exact command used

```
Get-ADUser -Filter * -SearchBase "OU=Users,OU=NorthStar,DC=northstar,DC=lab" -Properties Department,Title |
    Select-Object Name, SamAccountName, Department, Title |
    Sort-Object Department, Name
```

### Why

This verifies that the Department and Title attributes are now correctly populated.

The final output showed all 25 users with the expected department and job title values.

---

# 14. Add HR Users to GG-HR

### Exact command used

```
Add-ADGroupMember -Identity "GG-HR" -Members "amehta","pnair","riyer","skulkarni"
```

### Verification

```
Get-ADGroupMember "GG-HR" |
    Select-Object Name, SamAccountName, ObjectClass
```

### Why

Adds the four HR users to the HR Global Security Group and then verifies the membership.

The output confirmed all four HR users.

---

# 15. Add Finance Users to GG-Finance

### Exact command used

```
Add-ADGroupMember -Identity "GG-Finance" -Members "vshah","adesai","kmalhotra","mreddy","djoshi"
```

### Verification

```
Get-ADGroupMember "GG-Finance" |
    Select-Object Name, SamAccountName, ObjectClass
```

### Why

Adds all Finance users to the Finance Global Security Group and verifies the membership.

---

# 16. Add IT Users to GG-IT

### Exact command used

```
Add-ADGroupMember -Identity "GG-IT" -Members "ngupta","arao","ibose","mpillai"
```

### Verification

```
Get-ADGroupMember "GG-IT" |
    Select-Object Name, SamAccountName, ObjectClass
```

### Why

Adds the IT department users to the IT Global Security Group.

---

# 17. Add Sales Users to GG-Sales

### Exact command used

```
Add-ADGroupMember -Identity "GG-Sales" -Members "fkhan","rverma","tchopra","smenon","dsethi"
```

### Verification

```
Get-ADGroupMember "GG-Sales" |
    Select-Object Name, SamAccountName, ObjectClass
```

### Why

Adds all Sales users to the Sales Global Security Group.

---

# 18. Add Operations Users to GG-Operations

### Exact command used

```
Add-ADGroupMember -Identity "GG-Operations" -Members "iqureshi","khegde","npatil","ragarwal","sdutta","pbhatt","zfernandes"
```

### Verification

```
Get-ADGroupMember "GG-Operations" |
    Select-Object Name, SamAccountName, ObjectClass
```

### Why

Adds all Operations users to the Operations Global Security Group.

---

# 19. Add IT Users to GG-IT-Admins

### Exact command used

```
Add-ADGroupMember -Identity "GG-IT-Admins" -Members "ngupta","arao","ibose","mpillai"
```

### Verification

```
Get-ADGroupMember "GG-IT-Admins" |
    Select-Object Name, SamAccountName, ObjectClass
```

### Why

Creates the IT administrative membership group containing the four IT users.

This group can later be used for appropriate administrative access.

**No workstation/server administrator permissions have been assigned by this command alone.**

---

# 20. AGDLP — Global Groups → Domain Local Groups

The next step was to implement the AGDLP structure.

AGDLP:

```
Accounts
   ↓
Global Groups
   ↓
Domain Local Groups
   ↓
Permissions
```

---

## 20.1 HR

### Exact command

```
Add-ADGroupMember -Identity "DL-Share-HR-RW" -Members "GG-HR"
```

### Verification

```
Get-ADGroupMember "DL-Share-HR-RW" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-HR
```

---

## 20.2 Finance

### Exact command

```
Add-ADGroupMember -Identity "DL-Share-Finance-RW" -Members "GG-Finance"
```

### Verification

```
Get-ADGroupMember "DL-Share-Finance-RW" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-Finance
```

---

## 20.3 IT

### Exact command

```
Add-ADGroupMember -Identity "DL-Share-IT-RW" -Members "GG-IT"
```

### Verification

```
Get-ADGroupMember "DL-Share-IT-RW" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-IT
```

---

## 20.4 Sales

### Exact command

```
Add-ADGroupMember -Identity "DL-Share-Sales-RW" -Members "GG-Sales"
```

### Verification

```
Get-ADGroupMember "DL-Share-Sales-RW" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-Sales
```

---

## 20.5 Operations

### Exact command

```
Add-ADGroupMember -Identity "DL-Share-Operations-RW" -Members "GG-Operations"
```

### Verification

```
Get-ADGroupMember "DL-Share-Operations-RW" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-Operations
```

---

# 21. Public Read Group

### Exact command

```
Add-ADGroupMember -Identity "DL-Share-Public-R" -Members "GG-HR","GG-Finance","GG-IT","GG-Sales","GG-Operations"
```

### Verification

```
Get-ADGroupMember "DL-Share-Public-R" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-Operations
GG-Sales
GG-IT
GG-Finance
GG-HR
```

### Why

This places all five department Global Groups inside the Public Read Domain Local Group.

Therefore:

```
GG-HR
GG-Finance
GG-IT
GG-Sales
GG-Operations
        ↓
DL-Share-Public-R
```

---

# 22. Final AGDLP Verification

We performed another complete verification of all Domain Local groups.

### HR

```
Get-ADGroupMember "DL-Share-HR-RW" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-HR
```

### Finance

```
Get-ADGroupMember "DL-Share-Finance-RW" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-Finance
```

### IT

```
Get-ADGroupMember "DL-Share-IT-RW" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-IT
```

### Sales

```
Get-ADGroupMember "DL-Share-Sales-RW" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-Sales
```

### Operations

```
Get-ADGroupMember "DL-Share-Operations-RW" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-Operations
```

### Public

```
Get-ADGroupMember "DL-Share-Public-R" |
    Select-Object Name, SamAccountName
```

Result:

```
GG-Operations
GG-Sales
GG-IT
GG-Finance
GG-HR
```

The complete final verification is present in the command log.

---

# 23. Final AD Design

## OU Structure

```
NorthStar
├── Users
│   ├── HR
│   ├── Finance
│   ├── IT
│   ├── Sales
│   └── Operations
│
├── Computers
│   ├── Workstations
│   └── Servers
│
├── Groups
├── Service Accounts
└── Disabled Users
```

## Global Groups

```
GG-HR
GG-Finance
GG-IT
GG-Sales
GG-Operations
GG-IT-Admins
```

## Domain Local Groups

```
DL-Share-HR-RW
DL-Share-Finance-RW
DL-Share-IT-RW
DL-Share-Sales-RW
DL-Share-Operations-RW
DL-Share-Public-R
```

---

# 24. Final AGDLP Model

```
Users
  ↓
Global Security Groups
  ↓
Domain Local Security Groups
  ↓
Resource Permissions
```

Current relationships:

```
HR Users
   ↓
GG-HR
   ↓
DL-Share-HR-RW
```

```
Finance Users
   ↓
GG-Finance
   ↓
DL-Share-Finance-RW
```

```
IT Users
   ↓
GG-IT
   ↓
DL-Share-IT-RW
```

```
Sales Users
   ↓
GG-Sales
   ↓
DL-Share-Sales-RW
```

```
Operations Users
   ↓
GG-Operations
   ↓
DL-Share-Operations-RW
```

Public:

```
GG-HR ───────────────┐
GG-Finance ──────────┤
GG-IT ───────────────┤
GG-Sales ────────────┤
GG-Operations ───────┘
          ↓
DL-Share-Public-R
```

---

# 25. Important PowerShell Commands Learned Today

|Command|Purpose|
|---|---|
|`Import-Module ActiveDirectory`|Loads AD PowerShell cmdlets|
|`Get-ADDomain`|Retrieves domain information|
|`New-ADOrganizationalUnit`|Creates OUs|
|`New-ADGroup`|Creates AD groups|
|`New-ADUser`|Creates AD users|
|`Set-ADUser`|Modifies AD user attributes|
|`Get-ADUser`|Retrieves AD users|
|`Add-ADGroupMember`|Adds users/groups to groups|
|`Get-ADGroupMember`|Verifies group membership|
|`Select-Object`|Selects properties for display|
|`Sort-Object`|Sorts output|
|`foreach`|Repeats an operation for each object|

---

# 26. What We Learned From the Commands

Today's work demonstrated an important Windows administration pattern:

```
Define
  ↓
Create
  ↓
Configure
  ↓
Verify
  ↓
Correct if necessary
  ↓
Verify again
```

For example, with the 25 users:

```
Define users
    ↓
New-ADUser
    ↓
Verify with Get-ADUser
    ↓
Department/Title issue discovered
    ↓
Set-ADUser
    ↓
Verify again
```

This is an important practical administration habit: **don't assume a command produced the desired state — verify the resulting state.**

---

# 27. W4 Final Result

Today we completed:

- NorthStar root OU
    
- User OUs
    
- Department OUs
    
- Computer OUs
    
- Groups OU
    
- Service Accounts OU
    
- Disabled Users OU
    
- 6 Global Security Groups
    
- 6 Domain Local Security Groups
    
- 25 AD user accounts
    
- Department attributes
    
- Job Title attributes
    
- Department group membership
    
- IT administrative group membership
    
- AGDLP group nesting
    
- Final membership verification
    

**W4 — OUs, Groups and 25 Users: COMPLETE**

---

# 28. Important Boundary Before W5

The `DL-Share-*` groups have been created and populated, but **actual file-share and NTFS permissions have not yet been configured**.

For example:

```
DL-Share-HR-RW
```

currently represents the intended HR Read/Write permission group.

The actual:

```
SMB Share Permissions
+
NTFS Permissions
```

will be configured in:

**W5 — File Shares + AGDLP Permissions**

---

# 29. Module 2 Progress

```
W1 — Build DC01
✓

W2 — Create the Domain
✓

W3 — DHCP + Join CL01
✓

W4 — OUs, Groups and 25 Users
✓

W5 — File Shares + AGDLP Permissions
→ Next
```

**NorthStar IT Lab W4 is complete and verified.**