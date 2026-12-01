#!/usr/bin/env bash
# install-glpi-prereqs.sh
# Installs Apache, PHP and MariaDB on Ubuntu Server 24.04 and creates an empty 'glpi' database.
# Run on SD01 with: sudo bash install-glpi-prereqs.sh
# READ THIS SCRIPT BEFORE RUNNING IT. Check GLPI's official docs for the PHP extensions your GLPI version needs.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo bash $0" >&2
  exit 1
fi

echo "[1/4] Updating package lists..."
apt-get update -y

echo "[2/4] Installing Apache, PHP and MariaDB..."
DEBIAN_FRONTEND=noninteractive apt-get install -y \
  apache2 mariadb-server \
  php libapache2-mod-php php-cli php-mysql php-curl php-gd php-intl php-xml \
  php-mbstring php-zip php-bz2 php-ldap php-apcu php-xmlrpc

echo "[3/4] Checking PHP extensions GLPI usually needs..."
missing=0
for ext in curl gd intl mysqli mbstring zip bz2 xml SimpleXML ldap apcu; do
  if php -m | grep -qix "$ext"; then
    echo "  ok      $ext"
  else
    echo "  MISSING $ext   (check the official GLPI docs; install the matching php package)"
    missing=1
  fi
done
php -v | head -n 1

echo "[4/4] Creating the glpi database and user..."
read -r -s -p "Choose a database password for user 'glpi' (no quotes or backslashes): " DBPASS
echo
if [[ -z "$DBPASS" || "$DBPASS" == *"'"* || "$DBPASS" == *'"'* || "$DBPASS" == *'\'* ]]; then
  echo "Password empty or contains a quote/backslash. Run the script again." >&2
  exit 1
fi
mysql <<SQL
CREATE DATABASE IF NOT EXISTS glpi CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'glpi'@'localhost' IDENTIFIED BY '${DBPASS}';
GRANT ALL PRIVILEGES ON glpi.* TO 'glpi'@'localhost';
FLUSH PRIVILEGES;
SQL
unset DBPASS

echo "Database glpi created."
if [[ $missing -eq 1 ]]; then
  echo "WARNING: some PHP extensions are missing. Fix them before running the GLPI web installer."
fi
systemctl enable --now apache2 mariadb
echo "Done. Next: download GLPI (see GUIDE.md milestone S1-3)."
