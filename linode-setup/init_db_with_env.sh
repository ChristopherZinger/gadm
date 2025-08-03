#!/bin/bash

# Script to initialize database with passwords from environment variables
# Usage: ./init_db_with_env.sh [env_file]

set -e

# Default .env file location
ENV_FILE="${1:-.env}" # what is this ?

# Check if .env file exists
if [ ! -f "$ENV_FILE" ]; then
    echo "Error: .env file not found at $ENV_FILE"
    echo "Please create a .env file with the following variables:"
    echo "ADMIN_PASSWORD=your_admin_password"
    echo "APP_PASSWORD=your_app_password"
    exit 1
fi

# Load environment variables from .env file
echo "Loading environment variables from $ENV_FILE..."
export $(grep -v '^#' "$ENV_FILE" | xargs)

# Check if required environment variables are set
if [ -z "$ADMIN_PASSWORD" ]; then
    echo "Error: ADMIN_PASSWORD not set in $ENV_FILE"
    exit 1
fi

if [ -z "$APP_PASSWORD" ]; then
    echo "Error: APP_PASSWORD not set in $ENV_FILE"
    exit 1
fi

echo "Environment variables loaded successfully"

# Template and output files
TEMPLATE_FILE="init_db_and_roles.sql.template"
OUTPUT_FILE="init_db_and_roles.sql"

# Check if template exists
if [ ! -f "$TEMPLATE_FILE" ]; then
    echo "Error: Template file $TEMPLATE_FILE not found"
    exit 1
fi

# Process template and substitute variables
echo "Generating SQL file from template..."
sed "s/{{ADMIN_PASSWORD}}/$ADMIN_PASSWORD/g; s/{{APP_PASSWORD}}/$APP_PASSWORD/g" "$TEMPLATE_FILE" > "$OUTPUT_FILE"

echo "SQL file generated successfully: $OUTPUT_FILE"
echo "You can now run: psql -f $OUTPUT_FILE"

# Optional: Ask if user wants to run the SQL file
read -p "Do you want to run the SQL file now? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Running SQL file..."
    psql -f "$OUTPUT_FILE"
fi 