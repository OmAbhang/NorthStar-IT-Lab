# GLPI Backup and Recovery

**Project:** NorthStar IT Lab  
**Project Area:** `01-IT-desk`  
**Milestone:** S1-7 — Backup  
**Date:** 2026-11-08  
**System:** SD01 — Ubuntu Server 26.04.1 LTS  
**Application:** GLPI 12.0.1  
**Database:** MariaDB 11.8.6

---

## 1. Objective

Create a recoverable backup of the NorthStar ServiceDesk GLPI deployment before continuing with the remaining Sprint 1 work.

The backup includes:

1. A VirtualBox VM snapshot for rapid rollback.
    
2. A complete MariaDB dump of the GLPI database.
    
3. A compressed archive of the GLPI application files.
    

The backup was also verified to ensure that the generated files were readable and structurally valid.

---

## 2. Recovery Point

Before creating the backup, a VirtualBox snapshot was created for the SD01 VM.

**Snapshot:**

```
S1-7-before-backup
```

This provides a VM-level recovery point for the current GLPI environment.

The snapshot was not used as a replacement for the application/database backup. Both recovery methods were retained.

---

## 3. GLPI Database Backup

### 3.1 Verify database

**Account:** `server` on SD01

The GLPI database was verified with:

```
sudo mariadb -e "SHOW DATABASES LIKE 'glpi';"
```

Result:

```
Database (glpi)
glpi
```

This confirmed that the expected `glpi` database exists.

---

### 3.2 Create backup directory

**Account:** `server` on SD01

```
sudo mkdir -p /var/backups/glpi
```

Backup directory:

```
/var/backups/glpi/
```

---

### 3.3 Create database dump

The initial attempt used shell redirection:

```
sudo mariadb-dump glpi > /var/backups/glpi/glpi-db.sql
```

This returned:

```
-bash: /var/backups/glpi/glpi-db.sql: Permission denied
```

The reason was that the shell performed the `>` redirection as the normal `server` user even though `mariadb-dump` was executed with `sudo`.

The dump was therefore created using:

```
sudo mariadb-dump glpi | sudo tee /var/backups/glpi/glpi-db.sql > /dev/null
```

Resulting file:

```
/var/backups/glpi/glpi-db.sql
```

Size:

```
1.9M
```

---

## 4. Database Backup Verification

### 4.1 Verify dump header

**Account:** `server` on SD01

```
sudo head -n 10 /var/backups/glpi/glpi-db.sql
```

The output identified the file as a MariaDB dump for the GLPI database:

```
-- MariaDB dump 10.19-11.8.6-MariaDB
-- Host: localhost    Database: glpi
-- Server version 11.8.6-MariaDB-5ubuntu0.1
```

This confirmed that the file contains MariaDB dump data for the expected database.

---

### 4.2 Count table definitions

```
sudo grep -c '^CREATE TABLE' /var/backups/glpi/glpi-db.sql
```

Result:

```
447
```

The dump therefore contains **447 table definitions**.

---

### 4.3 Verify live GLPI database

The live database was also checked:

```
sudo mariadb -e "SHOW TABLES FROM glpi;" | head
```

Example output:

```
Tables_in_glpi
glpi_agents
glpi_agenttypes
glpi_alerts
glpi_apiclients
glpi_applianceenvironments
glpi_appliances
glpi_appliances_items
glpi_appliances_items_relations
glpi_appliancetypes
```

This confirmed that the live GLPI database remained readable.

---

## 5. GLPI Application Files Backup

The GLPI application directory was archived using:

```
sudo tar -czf /var/backups/glpi/glpi-files.tar.gz /var/www/glpi
```

Backup file:

```
/var/backups/glpi/glpi-files.tar.gz
```

Size:

```
116M
```

This archive contains the GLPI application files under:

```
/var/www/glpi
```

---

## 6. Application Archive Verification

The archive was tested with:

```
sudo tar -tzf /var/backups/glpi/glpi-files.tar.gz >/dev/null && echo "GLPI files archive: OK"
```

Result:

```
GLPI files archive: OK
```

The archive was therefore successfully readable by `tar`.

---

## 7. Final Backup Contents

Final backup directory:

```
/var/backups/glpi/
```

Contents:

```
glpi-db.sql
glpi-files.tar.gz
```

Final verification:

```
-rw-r--r-- 1 root root 1.9M glpi-db.sql
-rw-r--r-- 1 root root 116M glpi-files.tar.gz
```

Total backup size:

```
Approximately 118 MB
```

---

## 8. Backup Strategy

The NorthStar ServiceDesk currently has two recovery layers.

### Layer 1 — VirtualBox snapshot

```
S1-7-before-backup
```

Purpose:

- Rapid VM rollback.
    
- Recovery from configuration mistakes.
    
- Recovery from major application/system changes.
    

### Layer 2 — Application/database backup

```
/var/backups/glpi/glpi-db.sql
/var/backups/glpi/glpi-files.tar.gz
```

Purpose:

- Database recovery.
    
- GLPI application-file recovery.
    
- Migration/redeployment support.
    
- Recovery independent of the VirtualBox VM snapshot.
    

---

## 9. Important Backup Limitation

The backup was **created and verified**, but a complete restoration test was not performed during S1-7.

The following were verified:

- Database dump exists.
    
- Database dump contains GLPI table definitions.
    
- Live GLPI database is readable.
    
- Application archive exists.
    
- Application archive passes `tar` integrity/listing verification.
    
- VM snapshot exists.
    

A future restore test should be performed in an isolated environment before treating the backup as a fully tested disaster-recovery procedure.

---

## 10. Evidence

### VM Recovery

```
VirtualBox Snapshot:
S1-7-before-backup
```

### Database

```
/var/backups/glpi/glpi-db.sql
Size: 1.9M
Table definitions: 447
```

### Application

```
/var/backups/glpi/glpi-files.tar.gz
Size: 116M
Archive verification: OK
```

---

## 11. Outcome

**S1-7 — Backup: COMPLETE**

A recoverable backup set was successfully created for the NorthStar ServiceDesk GLPI deployment.

The environment now has:

- VM-level rollback capability.
    
- GLPI database backup.
    
- GLPI application-file backup.
    
- Verified backup artifacts.
    

No GLPI configuration or production-like service configuration was intentionally changed during the backup process.