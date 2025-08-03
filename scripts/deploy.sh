#!/bin/bash

# Complete Production Deployment Script
set -e

COMPOSE_FILE="docker-compose.prod.yml"
MIGRATION_TAG=${MIGRATION_TAG:-latest}
SERVER_TAG=${SERVER_TAG:-latest}
SKIP_MIGRATIONS=${SKIP_MIGRATIONS:-false}

usage() {
    echo "Usage: $0 [server-only|migrations-only|full]"
    echo ""
    echo "Environment variables:"
    echo "  MIGRATION_TAG   - Migration image tag (default: latest)"
    echo "  SERVER_TAG      - Server image tag (default: latest)"
    echo "  SKIP_MIGRATIONS - Skip migrations in full deployment (default: false)"
    echo ""
    echo "Examples:"
    echo "  $0 server-only                    # Update server only"
    echo "  $0 migrations-only                # Run migrations only"
    echo "  $0 full                          # Run migrations then update server"
    echo "  SKIP_MIGRATIONS=true $0 full     # Update server without migrations"
    exit 1
}

deploy_server() {
    echo "🚀 Deploying server (tag: $SERVER_TAG)..."
    
    # Pull new image
    docker pull ghcr.io/christopherzinger/gadmapi:$SERVER_TAG
    
    # Rolling update
    docker-compose -f $COMPOSE_FILE up -d --no-deps gadm-api
    
    # Health check
    echo "⏳ Waiting for server health check..."
    sleep 15
    
    # Verify
    for i in {1..5}; do
        if curl -f http://localhost:8080/health > /dev/null 2>&1; then
            echo "✅ Server deployment successful!"
            return 0
        fi
        echo "🔄 Retry $i/5..."
        sleep 10
    done
    
    echo "❌ Server health check failed!"
    docker-compose -f $COMPOSE_FILE logs --tail=30 gadm-api
    return 1
}

deploy_migrations() {
    echo "🔄 Running migrations (tag: $MIGRATION_TAG)..."
    
    # Pull migration image
    docker pull ghcr.io/christopherzinger/gadm-migrations:$MIGRATION_TAG
    
    # Ensure database is up
    docker-compose -f $COMPOSE_FILE up -d gadm-db
    sleep 5
    
    # Run migrations
    if docker-compose -f $COMPOSE_FILE run --rm gadm-migrations up; then
        echo "✅ Migrations completed successfully!"
        return 0
    else
        echo "❌ Migrations failed!"
        docker-compose -f $COMPOSE_FILE logs gadm-migrations
        return 1
    fi
}

case "${1:-}" in
    "server-only")
        echo "📦 Server-only deployment"
        deploy_server
        ;;
    "migrations-only")
        echo "🔄 Migrations-only deployment"
        deploy_migrations
        ;;
    "full")
        echo "🚀 Full deployment (migrations + server)"
        
        if [ "$SKIP_MIGRATIONS" != "true" ]; then
            if ! deploy_migrations; then
                echo "❌ Migration failed - aborting server deployment"
                exit 1
            fi
        else
            echo "⏭️ Skipping migrations"
        fi
        
        if ! deploy_server; then
            echo "❌ Server deployment failed"
            exit 1
        fi
        
        echo "🎉 Full deployment completed successfully!"
        ;;
    *)
        usage
        ;;
esac