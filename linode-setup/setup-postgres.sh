#!/bin/bash

echo "--------------------------------"
echo "RUN THIS SCRIPT AS USER WITH SUDO PRIVILEGES"

echo "--------------------------------"
echo "Install PostgreSQL 17"

# Get the directory where the script is located
echo "SCRIPT_DIR: $SCRIPT_DIR"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -f "$SCRIPT_DIR/.env" ]; then
    export $(grep -v '^#' "$SCRIPT_DIR/.env" | xargs)
else
    echo ".env file not found in $SCRIPT_DIR. Exiting."
    exit 1
fi

# PostgreSQL setup
echo "apt-get update"
echo $SUDO_PASSWORD | sudo -S apt-get update

echo $SUDO_PASSWORD | sudo sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list'
curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | sudo gpg --dearmor -o /etc/apt/trusted.gpg.d/postgresql.gpg
 echo $SUDO_PASSWORD | sudo apt update

echo "install postgres 17"
echo $SUDO_PASSWORD | sudo -S apt install -y postgresql-17 postgresql-contrib-17

echo "install postgis 3"
echo $SUDO_PASSWORD | sudo -S apt install -y postgresql-17-postgis-3

# Start and enable PostgreSQL service
echo "Starting PostgreSQL service..."
echo $SUDO_PASSWORD | sudo -S systemctl start postgresql
echo $SUDO_PASSWORD | sudo -S systemctl enable postgresql


echo "create gadm database"
echo $SUDO_PASSWORD | sudo -S -u postgres psql -c "CREATE DATABASE gadm;"
echo "execute init_gadm_db.sql"
echo $SUDO_PASSWORD | sudo -S -u postgres psql -d gadm -f /tmp/boot_gadm/init_gadm_db.sql

echo "PostgreSQL 17 installed and started"
echo "--------------------------------"