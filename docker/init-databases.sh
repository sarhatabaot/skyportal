#!/bin/bash

# Database Initialization Script
# This script runs after PostgreSQL server is started and ready

set -e

echo "🗄️ Starting database initialization..."

# Wait for PostgreSQL to be ready
echo "⏳ Waiting for PostgreSQL server to be ready..."
until pg_isready -h localhost -p 5432 -U postgres; do
    echo "PostgreSQL is unavailable - sleeping"
    sleep 2
done

echo "✅ PostgreSQL server is ready!"

# Reload PostgreSQL configuration to apply pg_hba.conf changes
echo "🔄 Reloading PostgreSQL configuration..."
psql -U postgres -c "SELECT pg_reload_conf();" || echo "⚠️ Could not reload configuration (this is normal if rules were already applied)"

echo "✅ PostgreSQL configuration reloaded!"

# Run database initialization
echo "🗄️ Initializing databases with make..."
cd /skyportal
make db_init

echo "✅ Database initialization completed successfully!"
echo "🎉 All database initialization tasks completed!"
