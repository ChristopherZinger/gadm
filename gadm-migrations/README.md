# 🚀 GADM Migration Service

A dedicated Go service for managing database migrations with advanced features and enterprise-grade tooling.

## 🏗️ Architecture

This is a **standalone Go project** responsible for:

- ✅ Creating new migrations
- ✅ Running migrations (up/down)
- ✅ Validating migration files
- ✅ Managing database schema versions
- ✅ Providing CLI and Docker interfaces

## 🛠️ Features

### **CLI Commands**

```bash
# Apply all pending migrations
gadm-migrate up

# Apply migrations up to specific version
gadm-migrate up --target 20241201120000

# Rollback last migration
gadm-migrate down

# Rollback multiple migrations
gadm-migrate down --steps 3

# Show current status
gadm-migrate status

# Create new migration
gadm-migrate create add_user_table

# Validate all migration files
gadm-migrate validate

# Reset database (DANGEROUS)
gadm-migrate reset --confirm
```

### **Environment Variables**

```bash
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=secret
DB_NAME=gadm
DB_SSL_MODE=disable

# Or use connection URL
DATABASE_URL=postgres://user:pass@host:port/db?sslmode=disable
```

## 🐳 **Docker Usage**

### **Build Image**

```bash
docker build -t gadm-migrations .
```

### **Run Migrations**

```bash
# Run all pending migrations
docker run --rm \
  -e DATABASE_URL="postgres://user:pass@host:5432/gadm" \
  gadm-migrations up

# Create new migration
docker run --rm \
  -v $(pwd)/migrations:/app/migrations \
  gadm-migrations create add_feature_table

# Check status
docker run --rm \
  -e DATABASE_URL="postgres://user:pass@host:5432/gadm" \
  gadm-migrations status
```

### **Docker Compose Integration**

```yaml
services:
  gadm-migrations:
    build: ../gadm-migrations
    environment:
      - DATABASE_URL=postgres://user:pass@db:5432/gadm
    depends_on:
      - db
    command: ["up"]
    restart: "no" # Run once
```

## 📁 **Project Structure**

```
gadm-migrations/
├── cmd/
│   └── migrate/           # CLI application
│       └── main.go
├── internal/
│   ├── migration/         # Core migration logic
│   │   ├── migrator.go    # Main migration engine
│   │   └── creator.go     # Migration creation & validation
│   └── database/          # Database connection management
│       └── connection.go
├── migrations/            # SQL migration files
├── Dockerfile             # Container build
├── go.mod                 # Go dependencies
└── README.md             # This file
```

## 📝 **Creating Migrations**

### **Using CLI**

```bash
# Create new migration file
gadm-migrate create add_user_table

# This creates: 20241201120000_add_user_table.sql
```

### **Migration File Format**

```sql
-- Migration: add_user_table
-- Created: 2024-12-01 12:00:00
-- +goose Up
-- +goose StatementBegin

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);

-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin

DROP TABLE IF EXISTS users;

-- +goose StatementEnd
```

## 🔧 **Development Workflow**

### **Local Development**

```bash
# 1. Clone the repo
git clone https://github.com/christopherzinger/gadm-migrations
cd gadm-migrations

# 2. Install dependencies
go mod download

# 3. Build CLI
go build -o gadm-migrate ./cmd/migrate

# 4. Set environment variables
export DATABASE_URL="postgres://localhost:5432/gadm_dev"

# 5. Run migrations
./gadm-migrate up
```

### **Creating New Features**

```bash
# 1. Create migration for new feature
./gadm-migrate create add_feature_x

# 2. Edit migration file
vim migrations/20241201120000_add_feature_x.sql

# 3. Validate migration
./gadm-migrate validate

# 4. Test migration
./gadm-migrate up

# 5. Test rollback
./gadm-migrate down --steps 1
```

## 🚀 **Deployment**

### **CI/CD Pipeline**

```yaml
# Example GitHub Actions
name: Deploy Migrations
on:
  push:
    branches: [main]
    paths: ["gadm-migrations/**"]

jobs:
  migrate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Build migration image
        run: |
          cd gadm-migrations
          docker build -t gadm-migrations .

      - name: Run migrations
        run: |
          docker run --rm \
            -e DATABASE_URL="${{ secrets.DATABASE_URL }}" \
            gadm-migrations up
```

## ✅ **Benefits of Separate Migration Service**

### **🏗️ Architecture**

- **✅ Separation of concerns** - Schema vs. application logic
- **✅ Independent versioning** - Migrate tool evolves separately
- **✅ Reusable** - Multiple services can use same migration tool
- **✅ Specialized features** - Migration-specific validation & rollbacks

### **👥 Team Benefits**

- **✅ Clear ownership** - Platform team owns migrations
- **✅ Independent development** - No coordination overhead
- **✅ Better security** - Different permissions than application

### **🚀 Operations**

- **✅ Independent deployment** - Deploy migrations without app
- **✅ Better rollback strategy** - Granular schema rollbacks
- **✅ Audit trail** - Clear migration history
- **✅ Environment parity** - Same tool for dev/staging/prod

## 🔍 **Troubleshooting**

### **Common Issues**

```bash
# Connection refused
# → Check DATABASE_URL and ensure database is running

# Permission denied
# → Ensure database user has CREATE/ALTER permissions

# Migration already applied
# → Check status with: gadm-migrate status

# Invalid SQL syntax
# → Validate with: gadm-migrate validate
```

## 📚 **Related Projects**

- **gadm-api** - Main API service that uses this database
- **gadm-infrastructure** - Deployment and infrastructure code
