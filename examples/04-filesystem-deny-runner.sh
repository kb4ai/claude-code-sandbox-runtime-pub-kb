#!/bin/bash
# 04-filesystem-deny: Demonstrates read protection
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/04-filesystem-deny.json"

echo "=== Demo: Filesystem read protection ==="
echo "Using config: $CONFIG"
cat "$CONFIG"
echo ""

# This should SUCCEED - /etc is not in denyRead
echo "Reading /etc/hostname (should succeed)..."
srt --settings "$CONFIG" "cat /etc/hostname"

echo ""

# This should FAIL - ~/.ssh is in denyRead
echo "Attempting to read ~/.ssh (should fail)..."
srt --settings "$CONFIG" "ls -la ~/.ssh 2>&1" || echo "Read correctly blocked!"

echo ""
echo "=== Demo complete ==="
