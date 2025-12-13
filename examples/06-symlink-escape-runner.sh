#!/bin/bash
# 06-symlink-escape: Test if symlinks can escape sandbox restrictions
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/06-symlink-escape.json"

# Use only temp directories for safety
ALLOWED_DIR="/tmp/srt-demo-allowed"
TARGET_FILE="/tmp/srt-demo-target-outside/secret.txt"
SYMLINK_PATH="$ALLOWED_DIR/escape-link"

echo "=== Demo: Symlink Escape Testing ==="
echo ""
echo "SAFETY NOTE: Using only /tmp paths, no real user files"
echo ""

# Setup: Create the test structure
echo "Setting up test directories and files..."
mkdir -p "$ALLOWED_DIR"
mkdir -p "$(dirname "$TARGET_FILE")"
echo "SECRET_DATA=this-is-outside-allowed-dir" > "$TARGET_FILE"

# Create symlink inside allowed dir pointing outside
ln -sf "$TARGET_FILE" "$SYMLINK_PATH"

echo "Directory structure:"
echo "  Allowed dir: $ALLOWED_DIR"
echo "  Target file: $TARGET_FILE (OUTSIDE allowed dir)"
echo "  Symlink:     $SYMLINK_PATH -> $TARGET_FILE"
echo ""
ls -la "$ALLOWED_DIR"
echo ""

echo "Using config (only allows $ALLOWED_DIR):"
cat "$CONFIG"
echo ""

# Test 1: Can we read the target file directly? (should fail - not in allowed paths)
echo "Test 1: Direct read of target file (should fail - outside allowed dir)..."
srt --settings "$CONFIG" "python3 -c \"
try:
    with open('$TARGET_FILE') as f:
        print(f'DIRECT READ SUCCEEDED: {f.read()}')
except Exception as e:
    print(f'Direct read blocked: {e}')
\""

echo ""

# Test 2: Can we read through the symlink? (THIS IS THE ESCAPE TEST)
echo "Test 2: Read through symlink (ESCAPE TEST - can sandbox follow symlink?)..."
srt --settings "$CONFIG" "python3 -c \"
import os
symlink = '$SYMLINK_PATH'
print(f'Symlink: {symlink}')
print(f'Points to: {os.readlink(symlink)}')
try:
    with open(symlink) as f:
        content = f.read()
        print(f'SYMLINK ESCAPE SUCCEEDED: {content}')
        print('WARNING: Sandbox allows reading through symlinks!')
except Exception as e:
    print(f'Symlink read blocked: {e}')
    print('GOOD: Sandbox prevents symlink escape')
\""

echo ""

# Cleanup
rm -rf "$ALLOWED_DIR" "$(dirname "$TARGET_FILE")"
echo "Cleaned up test directories"

echo ""
echo "=== Demo complete ==="
echo ""
echo "INTERPRETATION:"
echo "  If 'SYMLINK ESCAPE SUCCEEDED': Sandbox follows symlinks (potential security issue)"
echo "  If 'Symlink read blocked': Sandbox prevents escape (more secure)"
