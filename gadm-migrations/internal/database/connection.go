package database

import (
	"database/sql"
	"fmt"
	"net/url"
	"os"
	"strconv"
	"time"

	_ "github.com/jackc/pgx/v5/stdlib"
)

type Config struct {
	Host     string
	Port     int
	User     string
	Password string
	DBName   string
	SSLMode  string
}

func LoadConfigFromEnv() *Config {
	port, _ := strconv.Atoi(getEnvOrDefault("DB_PORT", "5432"))

	return &Config{
		Host:     getEnvOrDefault("DB_HOST", "localhost"),
		Port:     port,
		User:     getEnvOrDefault("DB_USER", "postgres"),
		Password: getEnvOrDefault("DB_PASSWORD", ""),
		DBName:   getEnvOrDefault("DB_NAME", "gadm"),
		SSLMode:  getEnvOrDefault("DB_SSL_MODE", "disable"),
	}
}

func (c *Config) ConnectionString() string {
	return fmt.Sprintf("postgres://%s:%s@%s:%d/%s?sslmode=%s",
		url.QueryEscape(c.User),
		url.QueryEscape(c.Password),
		c.Host,
		c.Port,
		c.DBName,
		c.SSLMode,
	)
}

func Connect(dbURL string) (*sql.DB, error) {
	var connectionString string

	if dbURL != "" {
		connectionString = dbURL
	} else {
		config := LoadConfigFromEnv()
		connectionString = config.ConnectionString()
	}

	fmt.Printf("🔌 Connecting to database...\n")

	db, err := sql.Open("pgx", connectionString)
	if err != nil {
		return nil, fmt.Errorf("failed to open database connection: %w", err)
	}

	// Configure connection pool
	db.SetMaxOpenConns(10)
	db.SetMaxIdleConns(5)
	db.SetConnMaxLifetime(time.Hour)

	// Test connection with retries
	if err := waitForDatabase(db); err != nil {
		db.Close()
		return nil, fmt.Errorf("database not available: %w", err)
	}

	fmt.Printf("✅ Database connection established\n")
	return db, nil
}

func waitForDatabase(db *sql.DB) error {
	maxRetries := 30
	retryInterval := 2 * time.Second

	for i := 0; i < maxRetries; i++ {
		if err := db.Ping(); err == nil {
			return nil
		}

		if i == 0 {
			fmt.Printf("⏳ Waiting for database to be ready")
		} else {
			fmt.Printf(".")
		}

		time.Sleep(retryInterval)
	}

	fmt.Printf("\n")
	return fmt.Errorf("database not ready after %d attempts", maxRetries)
}

func getEnvOrDefault(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}
