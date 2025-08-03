#!/bin/bash

# Safe GADM geopackage import script with chunked processing
# Usage: ./scripts/import-gadm-safe.sh <geopackage-file> [target-table]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check arguments
if [ "$#" -lt 1 ]; then
    print_error "Usage: $0 <geopackage-file> [target-table]"
    print_error "Example: $0 gadm_410-levels.gpkg adm_0"
    exit 1
fi

GEOPACKAGE="$1"
TARGET_TABLE="${2:-auto}"

# Check if file exists
if [ ! -f "$GEOPACKAGE" ]; then
    print_error "File not found: $GEOPACKAGE"
    exit 1
fi

# Database connection details
DB_HOST="localhost"
DB_PORT="5432"
DB_NAME="gadm"
DB_USER="admin"
DB_SCHEMA="gadm"
DB_PASSWORD="MM2EHqjtYXSzTNkGhXMd"

print_status "Starting safe GADM import process..."
print_status "Source file: $GEOPACKAGE"

# Check if required tools are available
print_status "Checking required tools..."
if ! command -v ogrinfo >/dev/null 2>&1; then
    print_error "ogrinfo not found. Please install GDAL/OGR tools:"
    print_error "  Ubuntu/Debian: sudo apt-get install gdal-bin"
    print_error "  CentOS/RHEL: sudo yum install gdal"
    exit 1
fi

if ! command -v ogr2ogr >/dev/null 2>&1; then
    print_error "ogr2ogr not found. Please install GDAL/OGR tools."
    exit 1
fi

print_success "GDAL tools found: $(ogrinfo --version)"

# Test if file is accessible and get info
print_status "Testing geopackage file access..."
if ! ls -la "$GEOPACKAGE"; then
    print_error "Cannot access file: $GEOPACKAGE"
    exit 1
fi

print_status "Getting geopackage info..."
if ! ogrinfo "$GEOPACKAGE" >/tmp/ogr_output 2>&1; then
    print_error "ogrinfo failed. Error details:"
    cat /tmp/ogr_output
    exit 1
fi

# List available layers
print_status "Available layers in geopackage:"
if ! cat /tmp/ogr_output | grep -E "^[0-9]+:" | head -10; then
    print_warning "No layers found in expected format. Full ogrinfo output:"
    cat /tmp/ogr_output
    print_error "Failed to parse layers from ogrinfo output"
    exit 1
fi

# If no specific table specified, ask user to choose
if [ "$TARGET_TABLE" = "auto" ]; then
    echo ""
    read -p "Enter the layer name to import (e.g., ADM_0): " TARGET_TABLE
fi

print_status "Target table: $TARGET_TABLE"

# Check layer exists
if ! cat /tmp/ogr_output | grep -qE "^[0-9]+: $TARGET_TABLE "; then
    print_error "Layer '$TARGET_TABLE' not found in geopackage"
    print_status "Available layers are:"
    cat /tmp/ogr_output | grep -E "^[0-9]+:" | sed 's/^[0-9]*: /  - /' | sed 's/ (.*//'
    exit 1
fi

# Get feature count
FEATURE_COUNT=$(ogrinfo -al -so "$GEOPACKAGE" "$TARGET_TABLE" | grep "Feature Count:" | awk '{print $3}')
print_status "Features to import: $FEATURE_COUNT"

# Determine chunk size based on feature count (extreme for 1GB VM)
if [ "$FEATURE_COUNT" -gt 20 ]; then
    CHUNK_SIZE=3
    print_warning "Large dataset detected. Using extreme micro-chunks for 1GB VM (chunk size: $CHUNK_SIZE)"
elif [ "$FEATURE_COUNT" -gt 10 ]; then
    CHUNK_SIZE=5
    print_warning "Medium dataset detected. Using micro chunks (chunk size: $CHUNK_SIZE)"
else
    CHUNK_SIZE=$FEATURE_COUNT
fi

# PostgreSQL connection string
PG_CONNECTION="PG:host=$DB_HOST port=$DB_PORT dbname=$DB_NAME user=$DB_USER password=$DB_PASSWORD active_schema=$DB_SCHEMA"

# Import function
import_chunk() {
    local skip=$1
    local limit=$2
    local current_chunk=$3
    local total_chunks=$4
    
    print_status "Importing chunk $current_chunk/$total_chunks (features $skip to $((skip + limit - 1)))"
    
    # Capture detailed error output
    local error_log="/tmp/ogr2ogr_error_$current_chunk.log"
    
    if ogr2ogr \
        -f PostgreSQL "$PG_CONNECTION" \
        "$GEOPACKAGE" \
        -sql "SELECT * FROM $TARGET_TABLE LIMIT $limit OFFSET $skip" \
        -nln "${TARGET_TABLE,,}" \
        -lco SCHEMA="$DB_SCHEMA" \
        $([ $current_chunk -eq 1 ] && echo "-overwrite" || echo "-append") \
        -unsetFid \
        -skipfailures \
        -simplify 0.001 \
        --config PG_USE_COPY NO \
        --config OGR2OGR_USE_ARROW_API NO \
        --config GDAL_CACHEMAX 32 \
        --config OGR_PG_CURSOR_PAGE 25 \
        2>"$error_log"; then
        
        # Success - clean up error log
        rm -f "$error_log"
        return 0
    else
        # Failure - show detailed error
        print_error "ogr2ogr failed for chunk $current_chunk. Error details:"
        if [ -f "$error_log" ] && [ -s "$error_log" ]; then
            cat "$error_log"
        else
            print_error "No error details captured"
        fi
        
        # Test basic database connection
        print_status "Testing database connection..."
        if command -v psql >/dev/null 2>&1; then
            if psql "$PG_CONNECTION" -c "SELECT version();" 2>/dev/null | head -1; then
                print_success "Database connection works"
            else
                print_error "Database connection failed"
                print_error "Check: host=$DB_HOST, user=$DB_USER, database=$DB_NAME"
            fi
        else
            print_warning "psql not available for connection test"
        fi
        
        return 1
    fi
}

# Calculate total chunks
TOTAL_CHUNKS=$(( (FEATURE_COUNT + CHUNK_SIZE - 1) / CHUNK_SIZE ))

print_status "Import plan: $TOTAL_CHUNKS chunks of $CHUNK_SIZE features each"

# Perform chunked import
for ((chunk=1; chunk<=TOTAL_CHUNKS; chunk++)); do
    skip=$(( (chunk - 1) * CHUNK_SIZE ))
    limit=$CHUNK_SIZE
    
    # Adjust limit for last chunk
    if [ $chunk -eq $TOTAL_CHUNKS ]; then
        limit=$(( FEATURE_COUNT - skip ))
    fi
    
    if ! import_chunk $skip $limit $chunk $TOTAL_CHUNKS; then
        print_error "Failed to import chunk $chunk"
        exit 1
    fi
    
    # Extra long pause between chunks for 1GB VM to allow memory recovery
    sleep 15
    
    # Show memory status every 10 chunks
    if [ $((chunk % 10)) -eq 0 ]; then
        print_status "Memory check - completed $chunk/$TOTAL_CHUNKS chunks"
        free -h 2>/dev/null || true
    fi
done

print_success "Import completed successfully!"
print_status "Imported $FEATURE_COUNT features into table: $DB_SCHEMA.${TARGET_TABLE,,}"

# Show table info
print_status "Verifying import..."
IMPORTED_COUNT=$(psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -t -c "SELECT COUNT(*) FROM $DB_SCHEMA.${TARGET_TABLE,,};" 2>/dev/null || echo "unknown")
print_success "Verification: $IMPORTED_COUNT rows in database"

print_status "Import process completed!"