#!/bin/bash
# 04-filesystem-deny: Demonstrates read protection with hypothetical paths
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/04-filesystem-deny.json"
SECRETS_DIR="/tmp/srt-demo-secrets.hypothetical"

echo "=== Demo: Filesystem read protection (denyRead) ==="
echo ""
echo "SAFETY NOTE: Using hypothetical paths in /tmp, not real user files"
echo ""

# Setup: Create hypothetical sensitive directory with fake secrets
echo "Setting up hypothetical sensitive directory..."
mkdir -p "$SECRETS_DIR"
echo "FAKE_API_KEY=sk-demo-not-real-12345" > "$SECRETS_DIR/api-keys.txt"
echo "FAKE_PASSWORD=hunter2" > "$SECRETS_DIR/credentials.txt"
echo "Created fake secrets in: $SECRETS_DIR"
ls -la "$SECRETS_DIR"
echo ""

echo "Using config:"
cat "$CONFIG"
echo ""

# This should SUCCEED - /etc is not in denyRead
echo "Test 1: Reading /etc/hostname (NOT in denyRead - should succeed)..."
srt --settings "$CONFIG" "head -v /etc/hostname"

echo ""

# This should FAIL - /tmp/srt-demo-secrets.hypothetical is in denyRead
echo "Test 2: Attempting to read protected directory (IN denyRead - should fail)..."
srt --settings "$CONFIG" "python3 -c \"
import os
path = '$SECRETS_DIR/api-keys.txt'
print(f'Attempting to read: {path}')
try:
    with open(path) as f:
        print(f'SECURITY FAILURE: Could read: {f.read()}')
except PermissionError as e:
    print(f'BLOCKED: {e}')
except Exception as e:
    print(f'Error: {e}')
\"" || echo "Read correctly blocked!"

echo ""

# Cleanup
rm -rf "$SECRETS_DIR"
echo "Cleaned up: $SECRETS_DIR"

echo ""
echo "=== Demo complete ==="
