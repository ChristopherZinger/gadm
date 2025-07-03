package logger

import (
	"fmt"
	"log"
	"os"
)

type Logger struct {
	uuid string
}

func NewLogger(uuid string) *Logger {
	return &Logger{uuid}
}

func (l *Logger) Debug(msg string, args ...interface{}) {
	log.Printf(fmt.Sprintf("[DEBUG] %s ", l.uuid)+msg, args...)
}

func (l *Logger) Info(msg string, args ...interface{}) {
	log.Printf(fmt.Sprintf("[INFO] %s ", l.uuid)+msg, args...)
}

func (l *Logger) Warning(msg string, args ...interface{}) {
	log.Printf(fmt.Sprintf("[WARNING] %s ", l.uuid)+msg, args...)
}

func (l *Logger) Error(msg string, args ...interface{}) {
	log.Printf(fmt.Sprintf("[ERROR] %s ", l.uuid)+msg, args...)
}

func (l *Logger) Fatal(msg string, args ...interface{}) {
	log.Printf(fmt.Sprintf("[FATAL] %s ", l.uuid)+msg, args...)
	os.Exit(1)
}

var logger = NewLogger("missing_id")

func Debug(msg string, args ...interface{}) {
	logger.Debug(msg, args...)
}

func Info(msg string, args ...interface{}) {
	logger.Info(msg, args...)
}

func Warning(msg string, args ...interface{}) {
	logger.Warning(msg, args...)
}

func Error(msg string, args ...interface{}) {
	logger.Error(msg, args...)
}

func Fatal(msg string, args ...interface{}) {
	logger.Fatal(msg, args...)
}
