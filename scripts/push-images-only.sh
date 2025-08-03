#!/bin/bash

# Script to push existing GADM images to GitHub Container Registry
# Usage: ./scripts/push-images-only.sh

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }

# Registry settings
REGISTRY="ghcr.io"
USERNAME="christopherzinger"

# Images to push
IMAGES=(
    "gadmapi"
    "gadmdb"
    "gadmmigrationservice"
)

print_status "Pushing existing GADM images to GitHub Container Registry..."

for image_name in "${IMAGES[@]}"; do
    full_image_name="$REGISTRY/$USERNAME/$image_name:latest"
    print_status "Pushing $full_image_name..."
    
    if docker push "$full_image_name"; then
        print_success "Pushed $full_image_name"
    else
        echo "Failed to push $image_name - make sure it's built first!"
        exit 1
    fi
done

print_success "All images pushed successfully!"