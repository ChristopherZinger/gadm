#!/bin/bash

echo "--------------------------------"
echo "RUN THIS SCRIPT AS USER WITH SUDO PRIVILEGES"

echo "--------------------------------"
echo "Install PostgreSQL 17"

# PostgreSQL setup
echo $SUDO_PASSWORD | sudo -S install -d /usr/share/postgresql-common/pgdg
echo $SUDO_PASSWORD | sudo -S curl -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc --fail https://www.postgresql.org/media/keys/ACCC4CF8.asc
. /etc/os-release

# Add PostgreSQL official repository using the modern method
echo $SUDO_PASSWORD | sudo -S sh -c "echo 'deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt $VERSION_CODENAME-pgdg main' > /etc/apt/sources.list.d/pgdg.list"

# Fix GPG issues and update package lists
echo "Fixing GPG verification issues..."
echo $SUDO_PASSWORD | sudo -S apt-get clean
echo $SUDO_PASSWORD | sudo -S apt update -o Acquire::AllowInsecureRepositories=true

# Install PostgreSQL with authentication bypass
echo "Installing PostgreSQL 17..."
echo $SUDO_PASSWORD | sudo -S apt install -y --allow-unauthenticated postgresql-17 postgresql-client-17

# Start and enable PostgreSQL service
echo "Starting PostgreSQL service..."
echo $SUDO_PASSWORD | sudo -S systemctl start postgresql
echo $SUDO_PASSWORD | sudo -S systemctl enable postgresql

echo "PostgreSQL 17 installed and started"
echo "--------------------------------"