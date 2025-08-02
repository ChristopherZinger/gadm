package migration

import (
	"fmt"
	"os"
	"path/filepath"
	"time"
)

type Creator struct {
	migrationsDir string
}

func NewCreator(migrationsDir string) *Creator {
	return &Creator{migrationsDir: migrationsDir}
}

func (c *Creator) Create(name string) error {
	// Ensure migrations directory exists
	if err := os.MkdirAll(c.migrationsDir, 0755); err != nil {
		return fmt.Errorf("failed to create migrations directory: %w", err)
	}

	// Generate timestamp
	timestamp := time.Now().Format("20060102150405")
	filename := fmt.Sprintf("%s_%s.sql", timestamp, name)
	filepath := filepath.Join(c.migrationsDir, filename)

	// Check if file already exists
	if _, err := os.Stat(filepath); err == nil {
		return fmt.Errorf("migration file already exists: %s", filename)
	}

	// Create migration template
	template := c.generateTemplate(name)

	// Write file
	if err := os.WriteFile(filepath, []byte(template), 0644); err != nil {
		return fmt.Errorf("failed to write migration file: %w", err)
	}

	fmt.Printf("✅ Created migration: %s\n", filename)
	fmt.Printf("📝 Edit the file at: %s\n", filepath)

	return nil
}

func (c *Creator) generateTemplate(name string) string {
	return fmt.Sprintf(`-- Migration: %s
-- Created: %s
-- +goose Up
-- +goose StatementBegin

-- TODO: Add your migration SQL here
-- Example:
-- CREATE TABLE example_table (
--     id SERIAL PRIMARY KEY,
--     name VARCHAR(255) NOT NULL,
--     created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
-- );

-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin

-- TODO: Add your rollback SQL here
-- Example:
-- DROP TABLE IF EXISTS example_table;

-- +goose StatementEnd
`, name, time.Now().Format("2006-01-02 15:04:05"))
}

type Validator struct {
	migrationsDir string
}

func NewValidator(migrationsDir string) *Validator {
	return &Validator{migrationsDir: migrationsDir}
}

func (v *Validator) ValidateAll() error {
	fmt.Println("🔍 Validating migration files...")

	// Check if migrations directory exists
	if _, err := os.Stat(v.migrationsDir); os.IsNotExist(err) {
		return fmt.Errorf("migrations directory does not exist: %s", v.migrationsDir)
	}

	// Get all migration files
	files, err := filepath.Glob(filepath.Join(v.migrationsDir, "*.sql"))
	if err != nil {
		return fmt.Errorf("failed to read migration files: %w", err)
	}

	if len(files) == 0 {
		fmt.Println("⚠️ No migration files found")
		return nil
	}

	validCount := 0
	for _, file := range files {
		if err := v.validateFile(file); err != nil {
			fmt.Printf("❌ %s: %v\n", filepath.Base(file), err)
		} else {
			fmt.Printf("✅ %s\n", filepath.Base(file))
			validCount++
		}
	}

	fmt.Printf("\n📊 Validation Summary: %d/%d files valid\n", validCount, len(files))

	if validCount != len(files) {
		return fmt.Errorf("%d migration files have validation errors", len(files)-validCount)
	}

	return nil
}

func (v *Validator) validateFile(filepath string) error {
	content, err := os.ReadFile(filepath)
	if err != nil {
		return fmt.Errorf("failed to read file: %w", err)
	}

	contentStr := string(content)

	// Check for required Goose annotations
	if !containsGooseUp(contentStr) {
		return fmt.Errorf("missing '-- +goose Up' annotation")
	}

	if !containsGooseDown(contentStr) {
		return fmt.Errorf("missing '-- +goose Down' annotation")
	}

	// Check for basic SQL syntax (very basic)
	if len(contentStr) < 50 {
		return fmt.Errorf("migration file appears to be empty or too short")
	}

	return nil
}

func containsGooseUp(content string) bool {
	return contains(content, "-- +goose Up")
}

func containsGooseDown(content string) bool {
	return contains(content, "-- +goose Down")
}

func contains(s, substr string) bool {
	return len(s) >= len(substr) && (s == substr || len(s) > len(substr) &&
		(hasPrefix(s, substr) || contains(s[1:], substr)))
}

func hasPrefix(s, prefix string) bool {
	return len(s) >= len(prefix) && s[0:len(prefix)] == prefix
}
