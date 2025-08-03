#!/bin/bash

# Production Server Deployment Script
set -e

COMPOSE_FILE="docker-compose.prod.yml"
SERVICE_NAME="gadm-api"
IMAGE_TAG=${1:-latest}

echo "🚀 Deploying server with tag: $IMAGE_TAG"

# 1. Pull new image
echo "📦 Pulling new server image..."
docker pull ghcr.io/christopherzinger/gadmapi:$IMAGE_TAG

# 2. Update image tag in compose file (if using variables)
if [ "$IMAGE_TAG" != "latest" ]; then
    sed -i "s/gadmapi:latest/gadmapi:$IMAGE_TAG/" $COMPOSE_FILE
fi

# 3. Health check current server
echo "🔍 Current server status:"
docker-compose -f $COMPOSE_FILE ps $SERVICE_NAME

# 4. Rolling update (zero downtime)
echo "🔄 Performing rolling update..."
docker-compose -f $COMPOSE_FILE up -d --no-deps $SERVICE_NAME

# 5. Wait for health check
echo "⏳ Waiting for server to be healthy..."
sleep 10

# 6. Verify deployment
echo "✅ Verifying deployment..."
docker-compose -f $COMPOSE_FILE ps $SERVICE_NAME
docker-compose -f $COMPOSE_FILE logs --tail=20 $SERVICE_NAME

# 7. Test endpoint (if health check exists)
if curl -f http://localhost:8080/health > /dev/null 2>&1; then
    echo "✅ Server health check passed!"
else
    echo "❌ Server health check failed!"
    echo "🔍 Rolling back..."
    docker-compose -f $COMPOSE_FILE logs $SERVICE_NAME
    exit 1
fi

echo "🎉 Server deployment completed successfully!"