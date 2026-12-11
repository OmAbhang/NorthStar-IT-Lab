**Date:** 2026-12-01
**Module:** Linux Administration
**Host:** LNX01 (`192.168.50.21`)
**OS:** Ubuntu Server 26.04.1 LTS

## Objective

Practice Linux users, groups, ownership, permissions, setgid, sticky-bit directories, ACLs, password aging, and restricted sudo access.

---

## 1. Groups

Created the following groups:

- `devs`

- `ops`

- `web`


Verification:

```
devs:x:1001:
ops:x:1002:
web:x:1003:
```

---

## 2. Users

Created two local users:

- `alice` — member of `ops`

- `bob` — member of `devs`


Verification:

```
id alice
uid=1001(alice) gid=1004(alice) groups=1004(alice),1002(ops)

id bob
uid=1002(bob) gid=1005(bob) groups=1005(bob),1001(devs)
```

Passwords were configured locally and are not documented.

---

## 3. Shared Directory — Setgid

Created `/srv/shared` with group ownership `ops` and permissions `2770`.

```
drwxrws--- 2 root ops 4096 Dec 11 17:16 /srv/shared
```

The `s` in the group permission position confirms the **setgid bit**.

This causes new files created inside the directory to inherit the directory's group (`ops`).

### Verification

`bob`, who is not a member of `ops`, was denied when attempting to create a file:

```
touch: setting times of '/srv/shared/bob-test': Permission denied
```

`alice`, who is a member of `ops`, successfully created a file.

The resulting file was:

```
-rw-r--r-- 1 alice ops 0 Dec 11 12:05 alice-test
```

This verified group inheritance from the setgid directory.

**Evidence:**

- `L2-Shared-Bob-Denied.png`

- `L2-Shared-Alice-Group-Inheritance.png`


The test file was removed after verification.

---

## 4. Dropbox — Sticky Bit

Created `/srv/dropbox` with permissions `1777`.

```
drwxrwxrwt 2 root root 4096 Dec 11 17:17 /srv/dropbox
```

The trailing `t` confirms the **sticky bit**.

This permits users to create files in the shared directory while restricting deletion/renaming of files to the file owner, directory owner, or root.

---

## 5. ACL — Restricted Directory

The `acl` package was installed and `/srv/restricted` was created.

An ACL entry granting `alice` full access was applied:

```
user:alice:rwx
```

Verification:

```
# file: srv/restricted
# owner: root
# group: root
user::rwx
user:alice:rwx
group::r-x
mask::rwx
other::r-x
```

This demonstrates an ACL granting a specific user permissions independently of the normal owner/group entries.

**Evidence:** `L2-ACL-Restricted-Directory.png`

### Network note

LNX01 normally operates only on the isolated `VMnet10` lab network and has no default gateway.

Because the `acl` package was not already installed, a temporary second VMware NAT adapter was used only to obtain the package. After installation and verification, the NAT adapter was removed.

The final routing state returned to:

```
192.168.50.0/24 dev ens33 proto kernel scope link src 192.168.50.21
```

The isolated NorthStar network design was therefore preserved.

---

## 6. Password Aging

Password aging was configured for `alice`:

```
Minimum number of days between password change : 1
Maximum number of days between password change : 90
Number of days of warning before password expires : 7
```

Verification was performed with:

```
sudo chage -l alice
```

The account's password expiration was calculated as March 11, 2027 based on the December 11, 2026 password change date.

---

## 7. Restricted Sudo Rule

A dedicated sudoers drop-in was created using `visudo`:

```
/etc/sudoers.d/ops-nginx
```

The rule grants members of `ops` permission to run only:

```
/usr/bin/systemctl restart nginx
/usr/bin/systemctl status nginx
/usr/sbin/nginx -t
```

The exact policy:

```
%ops ALL=(root) /usr/bin/systemctl restart nginx, /usr/bin/systemctl status nginx, /usr/sbin/nginx -t
```

The configuration was validated with:

```
sudo visudo -cf /etc/sudoers.d/ops-nginx
```

Result:

```
/etc/sudoers.d/ops-nginx: parsed OK
```

The effective privileges for `alice` were then verified:

```
User alice may run the following commands on lnx01:
    (root) /usr/bin/systemctl restart nginx, /usr/bin/systemctl status nginx, /usr/sbin/nginx -t
```

**Evidence:**

- `L2-Sudoers-Validation.png`

- `L2-Sudoers-Alice-Privileges.png`


Nginx was not yet installed during L2, so actual execution of the permitted Nginx commands was not claimed as an L2 result. Nginx service testing will occur during the later Nginx module.

---

## 8. Final Permission Verification

Final directory permissions were checked:

```
drwxrwxrwt  2 root root 4096 Dec 11  2026 /srv/dropbox
drwxrwxr-x+ 2 root root 4096 Dec 11 11:53 /srv/restricted
drwxrws---  2 root ops  4096 Dec 11 12:04 /srv/shared
```

The `+` on `/srv/restricted` indicates extended ACL information is present.

---

## Evidence

## ACL — Restricted Directory

![[evidence/L2/L2-ACL-Restricted-Directory.png]]

### Sudoers Validation

![[evidence/L2/L2-Sudoers-Validation.png]]

### Alice — Effective Sudo Privileges

![[evidence/L2/L2-Sudoers-Alice-Privileges.png]]

### Shared Directory — Bob Denied

![[evidence/L2/L2-Shared-Bob-Denied.png]]

### Shared Directory — Alice Group Inheritance

![[evidence/L2/L2-Shared-Alice-Group-Inheritance.png]]

## Result

**L2 — Users, Groups & Permissions: COMPLETE**

Verified:

- Linux groups and supplementary group membership

- Local user creation

- Group-based directory access

- Setgid directory behavior

- Sticky-bit directory permissions

- POSIX ACLs

- Password aging policy

- Restricted sudo access using `visudo`

- Effective permission behavior

- Restoration of LNX01 to the isolated NorthStar network after temporary package access
