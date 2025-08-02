package main

import (
	"context"
	"fmt"
	"log"

	"gadm-migrations/internal/database"
	"gadm-migrations/internal/migration"

	"github.com/spf13/cobra"
)

var (
	dbURL         string
	migrationsDir string
)

func main() {
	var rootCmd = &cobra.Command{
		Use:   "gadm-migrate",
		Short: "GADM Database Migration Tool",
		Long:  "A comprehensive database migration tool for GADM services",
	}

	// Global flags
	rootCmd.PersistentFlags().StringVar(&dbURL, "db-url", "", "Database connection URL")
	rootCmd.PersistentFlags().StringVar(&migrationsDir, "migrations-dir", "./migrations", "Migrations directory")

	// Commands
	rootCmd.AddCommand(upCmd())
	rootCmd.AddCommand(downCmd())
	rootCmd.AddCommand(statusCmd())
	rootCmd.AddCommand(createCmd())
	rootCmd.AddCommand(validateCmd())
	rootCmd.AddCommand(resetCmd())

	if err := rootCmd.Execute(); err != nil {
		log.Fatal(err)
	}
}

func upCmd() *cobra.Command {
	var targetVersion int64
	cmd := &cobra.Command{
		Use:   "up",
		Short: "Apply all pending migrations",
		RunE: func(cmd *cobra.Command, args []string) error {
			db, err := database.Connect(dbURL)
			if err != nil {
				return fmt.Errorf("database connection failed: %w", err)
			}
			defer db.Close()

			migrator := migration.New(db, migrationsDir)
			return migrator.Up(context.Background(), targetVersion)
		},
	}
	cmd.Flags().Int64Var(&targetVersion, "target", 0, "Target version (0 for latest)")
	return cmd
}

func downCmd() *cobra.Command {
	var steps int
	cmd := &cobra.Command{
		Use:   "down",
		Short: "Rollback migrations",
		RunE: func(cmd *cobra.Command, args []string) error {
			db, err := database.Connect(dbURL)
			if err != nil {
				return fmt.Errorf("database connection failed: %w", err)
			}
			defer db.Close()

			migrator := migration.New(db, migrationsDir)
			return migrator.Down(context.Background(), steps)
		},
	}
	cmd.Flags().IntVar(&steps, "steps", 1, "Number of migrations to rollback")
	return cmd
}

func statusCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "status",
		Short: "Show migration status",
		RunE: func(cmd *cobra.Command, args []string) error {
			db, err := database.Connect(dbURL)
			if err != nil {
				return fmt.Errorf("database connection failed: %w", err)
			}
			defer db.Close()

			migrator := migration.New(db, migrationsDir)
			return migrator.Status(context.Background())
		},
	}
}

func createCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "create [name]",
		Short: "Create a new migration",
		Args:  cobra.ExactArgs(1),
		RunE: func(cmd *cobra.Command, args []string) error {
			creator := migration.NewCreator(migrationsDir)
			return creator.Create(args[0])
		},
	}
}

func validateCmd() *cobra.Command {
	return &cobra.Command{
		Use:   "validate",
		Short: "Validate migration files",
		RunE: func(cmd *cobra.Command, args []string) error {
			validator := migration.NewValidator(migrationsDir)
			return validator.ValidateAll()
		},
	}
}

func resetCmd() *cobra.Command {
	var confirm bool
	cmd := &cobra.Command{
		Use:   "reset",
		Short: "Reset database (DANGEROUS)",
		RunE: func(cmd *cobra.Command, args []string) error {
			if !confirm {
				fmt.Println("This will drop all data. Use --confirm to proceed.")
				return nil
			}

			db, err := database.Connect(dbURL)
			if err != nil {
				return fmt.Errorf("database connection failed: %w", err)
			}
			defer db.Close()

			migrator := migration.New(db, migrationsDir)
			return migrator.Reset(context.Background())
		},
	}
	cmd.Flags().BoolVar(&confirm, "confirm", false, "Confirm database reset")
	return cmd
}
