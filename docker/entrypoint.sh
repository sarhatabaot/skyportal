#!/bin/bash

# SkyPortal Docker Entrypoint Script
# This script initializes the database and starts the application

echo "🚀 Starting SkyPortal container..."

# Activate the Python virtual environment
echo "🐍 Activating Python virtual environment..."
source /skyportal_env/bin/activate

# Start the application in the background
echo "🎯 Starting SkyPortal application..."
make run &

# Store the PID of the background process
APP_PID=$!
echo "📝 Application started with PID: $APP_PID"

# Wait a bit for the application to initialize
echo "⏳ Waiting for application to initialize..."
sleep 10

# Check if the application is still running
if kill -0 $APP_PID 2>/dev/null; then
    echo "✅ Application is running successfully!"
else
    echo "❌ Application failed to start!"
    exit 1
fi

# Run make log to show the application logs
echo "📜 Starting log monitoring..."
echo "========================================="
echo "SkyPortal Application Logs"
echo "========================================="
make log

# Handle container shutdown gracefully
echo "🛑 Container is stopping..."
kill -TERM $APP_PID 2>/dev/null
wait $APP_PID 2>/dev/null

echo "✅ Container stopped gracefully"
