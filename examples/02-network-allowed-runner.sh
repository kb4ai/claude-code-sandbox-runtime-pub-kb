#!/bin/bash
# 02-network-allowed: Demonstrates allowing specific domains
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Use config with example.com allowed
CONFIG="$SCRIPT_DIR/02-network-allowed.json"

echo "=== Demo: Network allowed for specific domains ==="
echo "Using config: $CONFIG"
cat "$CONFIG"
echo ""

# This should SUCCEED because example.com is in allowedDomains
echo "Fetching example.com (should succeed)..."
srt --settings "$CONFIG" "curl -s --connect-timeout 10 https://example.com" | head -5

echo ""
echo "=== Demo complete ==="
