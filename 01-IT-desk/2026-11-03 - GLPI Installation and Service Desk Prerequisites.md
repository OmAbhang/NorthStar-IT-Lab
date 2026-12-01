# GLPI Installation and Service Desk Prerequisites

**Project:** NorthStar IT Lab  
**Lab VM:** SD01  
**VM OS:** Ubuntu Server 26.04.1 LTS  
**Date:** 2026-11-03  
**Milestones:** S1-2, S1-3  
**Status:** Complete

---

## 1. Objective

Install and prepare GLPI on the SD01 Ubuntu Server VM as the service-desk platform for the NorthStar IT Lab.

The work included:

- Apache web server
    
- MariaDB database server
    
- PHP runtime and required extensions
    
- GLPI database and database user
    
- GLPI 12.0.1 installation
    
- Apache virtual host configuration
    
- PHP session security configuration
    
- GLPI automatic-actions cron
    
- Default-account security cleanup
    
- VM snapshot for rollback
    

---

# S1-2 — GLPI Prerequisites

## 2. Prerequisite Installation

The project script used:

```
01-support/scripts/install-glpi-prereqs.sh
```

The script was copied from Windows to SD01 using:

```
scp -P 2221 01-support\scripts\install-glpi-prereqs.sh server@127.0.0.1:~
```

Before execution, the script was read completely to understand what it would install and configure.

It was then executed on SD01:

```
sudo bash install-glpi-prereqs.sh
```

---

## 3. Installed Components

The script installed:

- Apache2
    
- MariaDB Server
    
- PHP
    
- `libapache2-mod-php`
    
- `php-cli`
    
- `php-mysql`
    
- `php-curl`
    
- `php-gd`
    
- `php-intl`
    
- `php-xml`
    
- `php-mbstring`
    
- `php-zip`
    
- `php-bz2`
    
- `php-ldap`
    
- `php-apcu`
    
- `php-xmlrpc`
    

The script also checked the required PHP extensions.

### PHP version

```
PHP 8.5.4
```

### MariaDB version

```
MariaDB 11.8.6
```

---

## 4. GLPI Database

The installation script created:

- Database: `glpi`
    
- Database user: `glpi`
    

A private database password was configured during installation.

The password is intentionally **not documented here**.

Verification:

```
sudo mysql -e "SHOW DATABASES;"
```

The `glpi` database was visible in the database list.

---

## 5. Service Verification

Apache and MariaDB were checked with:

```
sudo systemctl status apache2 mariadb
```

Both services were active.

PHP was checked with:

```
php -v
```

---

# S1-3 — GLPI Installation

## 6. GLPI Version

Installed GLPI version:

```
GLPI 12.0.1
```

The release archive was downloaded to `/tmp`:

```
cd /tmp
wget https://github.com/glpi-project/glpi/releases/download/12.0.1/glpi-12.0.1.tgz
```

The downloaded archive was approximately 109 MB.

---

## 7. Extract GLPI

The archive was extracted into `/var/www`:

```
sudo tar -xzf /tmp/glpi-12.0.1.tgz -C /var/www/
```

This created:

```
/var/www/glpi
```

Ownership was changed to the Apache service account:

```
sudo chown -R www-data:www-data /var/www/glpi
```

Verified with:

```
ls -ld /var/www/glpi
```

Result:

```
www-data www-data
```

### Why this matters

Apache/PHP runs under the `www-data` account. GLPI therefore needs appropriate ownership and permissions for files it must access or modify.

---

# 8. Apache Virtual Host

The project configuration file:

```
01-support/scripts/glpi-apache.conf
```

was copied to SD01 and installed as:

```
/etc/apache2/sites-available/glpi.conf
```

The configuration uses:

```
<VirtualHost *:80>
    ServerName sd01.northstar.lab
    DocumentRoot /var/www/glpi/public

    <Directory /var/www/glpi/public>
        Require all granted
        RewriteEngine On

        RewriteCond %{REQUEST_FILENAME} !-f
        RewriteRule ^(.*)$ index.php [QSA,L]
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/glpi-error.log
    CustomLog ${APACHE_LOG_DIR}/glpi-access.log combined
</VirtualHost>
```

### Apache configuration commands

```
sudo cp ~/glpi-apache.conf /etc/apache2/sites-available/glpi.conf

sudo a2enmod rewrite
sudo a2dissite 000-default
sudo a2ensite glpi
sudo systemctl reload apache2
```

Configuration syntax was tested with:

```
sudo apache2ctl configtest
```

Result:

```
Syntax OK
```

Apache displayed an FQDN warning:

```
AH00558: apache2: Could not reliably determine the server's fully qualified domain name
```

This was a warning and did not prevent Apache from running.

---

# 9. PHP Session Cookie Security

The system was running PHP 8.5 rather than the PHP 8.3 path originally shown in the GUIDE.

PHP versions were checked with:

```
ls /etc/php/
```

Result:

```
8.5
```

The Apache PHP configuration file was therefore:

```
/etc/php/8.5/apache2/php.ini
```

The following setting was initially empty:

```
session.cookie_httponly =
```

It was changed to:

```
session.cookie_httponly = On
```

Apache was then reloaded:

```
sudo systemctl reload apache2
```

The setting was verified through the HTTP response.

---

# 10. HTTP Port Forwarding

The host Windows machine accesses GLPI through:

```
http://127.0.0.1:8080
```

VirtualBox NAT Network forwarding was configured as:

```
HTTP-SD01
TCP
127.0.0.1:8080
→
192.168.50.20:80
```

Existing SSH forwarding remains:

```
SSH-SD01
TCP
127.0.0.1:2221
→
192.168.50.20:22
```

Final access path:

```
Windows
127.0.0.1:8080
        ↓
VirtualBox lab-net
        ↓
SD01
192.168.50.20:80
        ↓
Apache
        ↓
GLPI
```

---

# 11. GLPI Web Installation

GLPI was opened from the Windows host:

```
http://127.0.0.1:8080
```

The web installer was completed.

### Database configuration

SQL server:

```
localhost
```

SQL user:

```
glpi
```

Database:

```
glpi
```

The database connection was successful and GLPI created its database structure and default data.

The installer also initialized:

- Default data
    
- Default forms
    
- Default rules
    
- Security keys
    
- Configuration defaults
    

Telemetry/usage statistics were **disabled**.

No organization/reference information was configured.

The commercial GLPI Network subscription was skipped.

---

# 12. PHP `bcmath` Requirement

During the GLPI requirement check, one required extension was missing:

```
bcmath
```

It was installed separately:

```
sudo apt install php8.5-bcmath -y
```

After installation, the GLPI requirement check passed.

---

# 13. DNS / VM Incident During Installation

While attempting to install `php8.5-bcmath`, the VM temporarily lost DNS resolution.

The error included:

```
Temporary failure resolving 'security.ubuntu.com'
```

At the same time, the VM produced kernel watchdog messages including:

```
watchdog: BUG: soft lockup
```

The VM became unresponsive.

### Troubleshooting

After restarting SD01:

```
ping -c 4 1.1.1.1
```

succeeded, confirming Internet connectivity.

However:

```
ping -c 4 security.ubuntu.com
```

initially failed because DNS resolution was unavailable.

The host Windows machine was subsequently restarted.

After the host restart:

```
ping -c 4 security.ubuntu.com
```

succeeded.

`apt update` then completed successfully and the missing `bcmath` package was installed.

### Lesson

The incident appeared to be a transient VM/host networking or DNS problem rather than a GLPI configuration problem.

No permanent system configuration changes were made to work around it.

---

# 14. GLPI Default Account Security

A fresh GLPI installation provides default accounts with well-known credentials.

The administrator account:

```
glpi
```

was secured by changing its default password.

The password was tested by logging out and successfully logging back in.

The following unused default accounts were disabled:

|Account|Status|
|---|---|
|`glpi`|Active|
|`post-only`|Disabled|
|`tech`|Disabled|
|`normal`|Disabled|
|`glpi-system`|Active|

The `glpi-system` account was left active as a system/support account.

Passwords and credentials are intentionally not documented.

---

# 15. Installer Directory Review

The GLPI installation directory contained:

```
/var/www/glpi/install/
```

with:

```
empty_data.php
install.php
migrations/
mysql/
update.php
```

The contents were inspected before taking any destructive action.

`install.php` was **not manually deleted** because the correct GLPI 12 post-install handling was not established from the installed application's source alone.

No unnecessary files were removed.

---

# 16. GLPI Automatic Actions Cron

The project cron configuration:

```
01-support/scripts/glpi-cron
```

was copied to SD01:

```
scp -P 2221 "C:\Users\Om Abhang\Desktop\Obsidian Vault\northstar-it-lab\northstar-it-lab\01-support\scripts\glpi-cron" server@127.0.0.1:~
```

The file contained:

```
* * * * * www-data /usr/bin/php /var/www/glpi/front/cron.php &>/dev/null
```

It was installed as:

```
sudo cp ~/glpi-cron /etc/cron.d/glpi
```

Permissions were verified:

```
-rw-r--r-- 1 root root
```

The cron service was checked:

```
sudo systemctl status cron --no-pager
```

Result:

```
Active: active (running)
```

Most importantly, the system log confirmed that GLPI's cron actually executed:

```
CRON: (www-data) CMD (/usr/bin/php /var/www/glpi/front/cron.php &>/dev/null)
```

This confirms the automatic-actions job is operational.

---

# 17. Final Snapshot

After completing the GLPI installation and security configuration, SD01 was cleanly shut down:

```
sudo shutdown -h now
```

A VirtualBox snapshot was then created:

```
glpi-clean
```

Snapshot UUID:

```
64f7b363-b19c-4af4-a955-f503d627e974
```

The snapshot was also verified through VirtualBox Manager.

---

# 18. Final S1-3 State

## Configuration

|Component|Final State|
|---|---|
|VM|SD01|
|OS|Ubuntu Server 26.04.1 LTS|
|CPU|2 vCPU|
|RAM|2 GB|
|Disk|30 GB|
|IP|192.168.50.20|
|Apache|Installed / configured|
|MariaDB|11.8.6|
|PHP|8.5.4|
|GLPI|12.0.1|
|GLPI DB|`glpi`|
|HTTP access|`127.0.0.1:8080`|
|GLPI cron|Working|
|Admin default password|Changed|
|Unused default accounts|Disabled|
|Snapshot|`glpi-clean`|

---

# 19. Milestone Checklist

### S1-2 — GLPI Prerequisites

- Apache installed
    
- MariaDB installed
    
- PHP installed
    
- Required PHP extensions installed
    
- `bcmath` installed after requirement check
    
- GLPI database created
    
- GLPI database user created
    
- Services verified
    

### S1-3 — Install GLPI

- GLPI 12.0.1 downloaded
    
- GLPI extracted
    
- File ownership configured
    
- Apache virtual host configured
    
- Rewrite module enabled
    
- PHP session cookie security configured
    
- HTTP port forwarding configured
    
- Web installer completed
    
- Database connected
    
- Telemetry disabled
    
- Admin password changed
    
- Default unused accounts disabled
    
- GLPI automatic-actions cron installed
    
- Cron execution verified
    
- `glpi-clean` snapshot created
    

**Milestone status: COMPLETE**

---

# 20. Next Milestone

**S1-4 — Configure the Service Desk**

The `glpi-clean` snapshot should be treated as the rollback point before beginning service-desk configuration.