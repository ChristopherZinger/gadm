#!/bin/bash

# Script to execute SQL files from command line
# Usage: ./execute-sql.sh <sql_file> [database_name]

set -e

SQL_FILE="${1}"
DATABASE="${2:-gadm}"

if [ -z "$SQL_FILE" ]; then
    echo "Usage: $0 <sql_file> [database_name]"
    echo "Example: $0 /tmp/boot_gadm/init_gadm_db.sql gadm"
    exit 1
fi

if [ ! -f "$SQL_FILE" ]; then
    echo "Error: SQL file '$SQL_FILE' not found"
    exit 1
fi

echo "Executing SQL file: $SQL_FILE"
echo "Database: $DATABASE"

# Check if we're using Docker or direct connection
if docker ps | grep -q gadm-db; then
    echo "Using Docker connection..."
    docker cp "$SQL_FILE" gadm-db:/tmp/sql_script.sql
    docker exec -it gadm-db psql -U chris -d "$DATABASE" -f /tmp/sql_script.sql
else
    echo "Using direct PostgreSQL connection..."
    psql -U admin -d "$DATABASE" -f "$SQL_FILE"
fi

echo "SQL execution completed!" 