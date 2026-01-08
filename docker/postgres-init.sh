#!/bin/bash

# PostgreSQL Initialization Script
# This script configures pg_hba.conf to allow TCP/IP connections

set -e

echo "🔧 Configuring PostgreSQL pg_hba.conf..."

# Find pg_hba.conf location
PG_HBA_CONF="/var/lib/postgresql/data/pgdata/pg_hba.conf"

if [ ! -f "$PG_HBA_CONF" ]; then
    echo "⚠️ pg_hba.conf not found at expected location, trying alternative..."
    # Try to find it in standard locations
    PG_HBA_CONF=$(find /var/lib/postgresql -name "pg_hba.conf" 2>/dev/null | head -1)
fi

if [ -n "$PG_HBA_CONF" ]; then
    echo "📍 Using pg_hba.conf: $PG_HBA_CONF"
    
    # Backup the original pg_hba.conf
    cp "$PG_HBA_CONF" "$PG_HBA_CONF.backup" 2>/dev/null || true
    echo "💾 Created backup of pg_hba.conf"
    
    # Add the required rules to pg_hba.conf
    echo "🔧 Adding pg_hba.conf rules..."
    
    # Create temporary file with new rules
    cat > /tmp/pg_hba_additions << 'EOF'

# SkyPortal TCP/IP connection rules
host skyportal skyportal 127.0.0.1/32 trust
host skyportal_test skyportal 127.0.0.1/32 trust
host all postgres 127.0.0.1/32 trust
EOF
    
    # Append the new rules to pg_hba.conf
    cat /tmp/pg_hba_additions >> "$PG_HBA_CONF"
    
    echo "✅ Added TCP/IP connection rules to pg_hba.conf"
else
    echo "⚠️ Could not locate pg_hba.conf, skipping configuration"
fi

echo "🎉 PostgreSQL pg_hba.conf initialization completed!"

# Note: Database initialization with make will be handled after server starts
echo "📝 Note: Database creation will be handled separately after PostgreSQL server starts"
