package migration

import (
	"context"
	"database/sql"
	"fmt"
	"os"
	"path/filepath"

	"github.com/pressly/goose/v3"
)

type Migrator struct {
	db            *sql.DB
	migrationsDir string
}

func New(db *sql.DB, migrationsDir string) *Migrator {
	return &Migrator{
		db:            db,
		migrationsDir: migrationsDir,
	}
}

func (m *Migrator) Up(ctx context.Context, targetVersion int64) error {
	fmt.Printf("🚀 Applying migrations from %s\n", m.migrationsDir)

	if err := goose.SetDialect("postgres"); err != nil {
		return fmt.Errorf("failed to set dialect: %w", err)
	}

	if targetVersion == 0 {
		err := goose.Up(m.db, m.migrationsDir)
		if err != nil {
			return fmt.Errorf("migration up failed: %w", err)
		}
		fmt.Println("✅ All migrations applied successfully")
	} else {
		err := goose.UpTo(m.db, m.migrationsDir, targetVersion)
		if err != nil {
			return fmt.Errorf("migration up to %d failed: %w", targetVersion, err)
		}
		fmt.Printf("✅ Migrations applied up to version %d\n", targetVersion)
	}

	return nil
}

func (m *Migrator) Down(ctx context.Context, steps int) error {
	fmt.Printf("⬇️ Rolling back %d migration(s)\n", steps)

	if err := goose.SetDialect("postgres"); err != nil {
		return fmt.Errorf("failed to set dialect: %w", err)
	}

	for i := 0; i < steps; i++ {
		if err := goose.Down(m.db, m.migrationsDir); err != nil {
			return fmt.Errorf("migration down failed at step %d: %w", i+1, err)
		}
	}

	fmt.Printf("✅ Successfully rolled back %d migration(s)\n", steps)
	return nil
}

func (m *Migrator) Status(ctx context.Context) error {
	fmt.Println("📊 Migration Status")
	fmt.Println("==================")

	if err := goose.SetDialect("postgres"); err != nil {
		return fmt.Errorf("failed to set dialect: %w", err)
	}

	version, err := goose.GetDBVersion(m.db)
	if err != nil {
		return fmt.Errorf("failed to get current version: %w", err)
	}

	fmt.Printf("Current database version: %d\n", version)

	if err := goose.Status(m.db, m.migrationsDir); err != nil {
		return fmt.Errorf("failed to get status: %w", err)
	}

	return nil
}

func (m *Migrator) Reset(ctx context.Context) error {
	fmt.Println("🗑️ Resetting database (this will drop all data)")

	if err := goose.SetDialect("postgres"); err != nil {
		return fmt.Errorf("failed to set dialect: %w", err)
	}

	if err := goose.Reset(m.db, m.migrationsDir); err != nil {
		return fmt.Errorf("database reset failed: %w", err)
	}

	fmt.Println("✅ Database reset completed")
	return nil
}

func (m *Migrator) Validate() error {
	// Check if migrations directory exists
	if _, err := os.Stat(m.migrationsDir); os.IsNotExist(err) {
		return fmt.Errorf("migrations directory does not exist: %s", m.migrationsDir)
	}

	// Get all migration files
	files, err := filepath.Glob(filepath.Join(m.migrationsDir, "*.sql"))
	if err != nil {
		return fmt.Errorf("failed to read migration files: %w", err)
	}

	if len(files) == 0 {
		return fmt.Errorf("no migration files found in %s", m.migrationsDir)
	}

	fmt.Printf("✅ Found %d migration file(s)\n", len(files))
	for _, file := range files {
		fmt.Printf("  - %s\n", filepath.Base(file))
	}

	return nil
}
