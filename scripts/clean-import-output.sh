#!/bin/bash

GEOPACKAGE_PATH="/tmp/boot_gadm/gadm_410-levels.gpkg"
LV="adm_0"

# Function to import GADM data with offset
import_gadm_chunk() {
    local offset=${1:-0}           # Default offset is 0
    local limit=${2:-10}           # Default limit is 10
    
    # Determine write mode based on offset
    local write_flags=""
    local lco_options=""
    
    if [ "$offset" -eq 0 ]; then
        echo "Importing chunk: OFFSET=$offset, LIMIT=$limit, MODE=overwrite (first chunk)"
        write_flags="-overwrite"
        lco_options="-lco FID=fid -lco SCHEMA=gadm"
    else
        echo "Importing chunk: OFFSET=$offset, LIMIT=$limit, MODE=append"
        write_flags="-update -append"
        lco_options=""  # No layer creation options for append
    fi
    
    ogr2ogr \
        -f PostgreSQL \
        PG:"dbname=gadm user=admin password=MM2EHqjtYXSzTNkGhXMd host=0.0.0.0 port=5432" \
        "$GEOPACKAGE_PATH" \
        -sql "SELECT * FROM $LV LIMIT $limit OFFSET $offset;" \
        -nln "$LV" \
        $write_flags \
        -progress \
        -skipfailures \
        -unsetFid \
        $lco_options \
        --config PG_USE_COPY NO \
        --config OGR2OGR_USE_ARROW_API NO \
        --config GDAL_CACHEMAX 32 \
        --config OGR_PG_CURSOR_PAGE 25
}

# Function to get total feature count from geopackage
get_feature_count() {
    local layer_name="$1"
    
    echo "Getting feature count for layer '$layer_name' in geopackage..." >&2
    
    # Use ogrinfo to get feature count
    local count=$(ogrinfo -so "$GEOPACKAGE_PATH" "$layer_name" | grep "Feature Count:" | awk '{print $3}')
    
    if [ -z "$count" ] || [ "$count" = "(null)" ]; then
        echo "Error: Could not determine feature count for layer '$layer_name'" >&2
        return 1
    fi
    
    echo "Found $count features in layer '$layer_name'" >&2
    echo "$count"
}

# Function to import all features in chunks
import_all_chunks() {
    local layer_name="$LV"
    local limit=10
    
    echo "Starting chunked import for all features..."
    
    # Get total feature count
    local count=$(get_feature_count "$layer_name")
    if [ $? -ne 0 ] || [ -z "$count" ]; then
        echo "Failed to get feature count. Exiting."
        return 1
    fi
    
    # Calculate number of chunks needed
    local total_chunks=$(( (count + limit - 1) / limit ))  # Ceiling division
    echo "Total features: $count"
    echo "Chunk size: $limit"
    echo "Total chunks needed: $total_chunks"
    
    # Loop through all chunks
    for (( i=0; i<total_chunks; i++ )); do
        local offset=$((i * limit))
        local chunk_num=$((i + 1))
        
        echo ""
        echo "=== Processing chunk $chunk_num/$total_chunks ==="
        echo "Offset: $offset, Limit: $limit"
        
        # Import chunk
        import_gadm_chunk "$offset" "$limit"
        
        if [ $? -ne 0 ]; then
            echo "Error: Failed to import chunk $chunk_num. Stopping."
            return 1
        fi
        
        echo "Chunk $chunk_num/$total_chunks completed successfully"
        
        # Pause between chunks to avoid overwhelming the system
        if [ $i -lt $((total_chunks - 1)) ]; then
            echo "Pausing 3 seconds before next chunk..."
            sleep 3
        fi
    done
    
    echo ""
    echo "=== Import Complete ==="
    echo "Successfully imported all $count features in $total_chunks chunks"
}

# Run the import (uncomment to execute)
import_all_chunks

