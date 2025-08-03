#!/bin/bash

# Script to build and push all GADM images to GitHub Container Registry
# Usage: ./scripts/push-images.sh

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# GitHub Container Registry settings
REGISTRY="ghcr.io"
USERNAME="christopherzinger"

# Image definitions
IMAGES=(
    "gadmapi:gadm-api"
    "gadmdb:gadm-db" 
    "gadmmigrationservice:gadm-migrations"
)

# Check if docker is running
if ! docker info > /dev/null 2>&1; then
    print_error "Docker is not running. Please start Docker and try again."
    exit 1
fi

print_status "Starting GADM images build and push process..."

# Check if user is logged in to ghcr.io
print_status "Checking GitHub Container Registry authentication..."
if ! docker info 2>/dev/null | grep -q "$REGISTRY"; then
    print_warning "Please log in to GitHub Container Registry:"
    echo "docker login $REGISTRY -u $USERNAME"
    echo "Use your GitHub Personal Access Token as password"
    exit 1
fi

# Build and push each image
for image_def in "${IMAGES[@]}"; do
    IFS=':' read -r image_name build_context <<< "$image_def"
    full_image_name="$REGISTRY/$USERNAME/$image_name:latest"
    
    print_status "Building $image_name from $build_context..."
    
    # Build the image
    if docker build --platform linux/amd64 -t "$full_image_name" "./$build_context"; then
        print_success "Successfully built $full_image_name"
    else
        print_error "Failed to build $image_name"
        exit 1
    fi
    
    print_status "Pushing $full_image_name..."
    
    # Push the image
    if docker push "$full_image_name"; then
        print_success "Successfully pushed $full_image_name"
    else
        print_error "Failed to push $image_name"
        exit 1
    fi
    
    echo ""
done

print_success "All GADM images have been successfully built and pushed!"

# Show final image list
print_status "Pushed images:"
for image_def in "${IMAGES[@]}"; do
    IFS=':' read -r image_name build_context <<< "$image_def"
    echo "  - $REGISTRY/$USERNAME/$image_name:latest"
done

print_status "Images are now available at: https://github.com/$USERNAME?tab=packages"