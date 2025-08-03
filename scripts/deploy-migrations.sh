#!/bin/bash

# Production Migration Deployment Script
set -e

COMPOSE_FILE="docker-compose.prod.yml"
MIGRATION_TAG=${1:-latest}
DEPLOY_SERVER=${2:-false}

echo "🔄 Running database migrations with tag: $MIGRATION_TAG"

# 1. Pull new migration image
echo "📦 Pulling migration image..."
docker pull ghcr.io/christopherzinger/gadm-migrations:$MIGRATION_TAG

# 2. Ensure database is running
echo "🔍 Checking database status..."
docker-compose -f $COMPOSE_FILE up -d gadm-db

# 3. Wait for database to be ready
echo "⏳ Waiting for database..."
sleep 5

# 4. Run migrations (one-shot)
echo "🚀 Running migrations..."
docker-compose -f $COMPOSE_FILE run --rm gadm-migrations up

# Check migration exit code
if [ $? -eq 0 ]; then
    echo "✅ Migrations completed successfully!"
    
    # 5. Optionally deploy server after successful migrations
    if [ "$DEPLOY_SERVER" = "true" ]; then
        echo "🚀 Deploying server after successful migrations..."
        docker-compose -f $COMPOSE_FILE up -d --no-deps gadm-api
        
        # Wait and verify server
        sleep 10
        if curl -f http://localhost:8080/health > /dev/null 2>&1; then
            echo "✅ Server deployment successful!"
        else
            echo "⚠️ Server deployment may have issues - check logs"
            docker-compose -f $COMPOSE_FILE logs --tail=20 gadm-api
        fi
    fi
else
    echo "❌ Migration failed!"
    echo "🔍 Migration logs:"
    docker-compose -f $COMPOSE_FILE logs gadm-migrations
    exit 1
fi

echo "🎉 Migration deployment completed!"