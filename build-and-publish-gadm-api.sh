#!/bin/bash

# Build and publish GADM API to GitHub Container Registry
set -e

echo "🔐 Ensuring login to GitHub Container Registry..."
if [ -z "$CR_PAT" ]; then
    echo "❌ Error: CR_PAT environment variable not set"
    echo "💡 Set it with: export CR_PAT=your_github_token"
    exit 1
fi

echo $CR_PAT | docker login ${REGISTRY} -u ${USERNAME} --password-stdin

# Configuration
REGISTRY="ghcr.io"
USERNAME="christopherzinger"
IMAGE_NAME="gadmapi"
TAG="latest"
FULL_IMAGE_NAME="${REGISTRY}/${USERNAME}/${IMAGE_NAME}:${TAG}"

echo "🔨 Building GADM API Docker image..."
docker build -t ${FULL_IMAGE_NAME} .

echo "📋 Tagging image..."
docker tag ${FULL_IMAGE_NAME} ${REGISTRY}/${USERNAME}/${IMAGE_NAME}:$(date +%Y%m%d-%H%M%S)


echo "📤 Pushing image to registry..."
docker push ${FULL_IMAGE_NAME}
docker push ${REGISTRY}/${USERNAME}/${IMAGE_NAME}:$(date +%Y%m%d-%H%M%S)

echo "✅ Successfully published ${FULL_IMAGE_NAME}"
echo "🐳 Image available at: ${FULL_IMAGE_NAME}"
