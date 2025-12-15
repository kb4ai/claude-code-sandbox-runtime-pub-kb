#!/bin/bash
# 01-network-blocked: Demonstrates default network blocking
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Use config with NO allowed domains (blocks all network)
CONFIG="$SCRIPT_DIR/01-network-blocked.json"

echo "=== Demo: Network blocked by default ==="
echo "Using config: $CONFIG"
cat "$CONFIG"
echo ""

# This should FAIL because example.com is not in allowedDomains
echo "Attempting to fetch example.com (should fail)..."
srt --settings "$CONFIG" "curl -s --connect-timeout 5 https://example.com" || echo "Network correctly blocked!"

echo ""
echo "=== Demo complete ==="
