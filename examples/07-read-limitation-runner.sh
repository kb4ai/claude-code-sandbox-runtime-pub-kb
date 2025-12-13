#!/bin/bash
# 07-read-limitation: Demonstrates the deny-only limitation
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/07-read-limitation.json"

# Create hypothetical sensitive directories in /tmp for safe testing
PROTECTED_DIR="/tmp/srt-demo-protected.hypothetical"
FORGOTTEN_DIR="/tmp/srt-demo-forgotten.hypothetical"

echo "=== Demo: Read Protection Limitation ==="
echo ""
echo "SAFETY NOTE: Using hypothetical paths in /tmp, not real user files"
echo ""

# Setup: Create two hypothetical sensitive directories
mkdir -p "$PROTECTED_DIR" "$FORGOTTEN_DIR"
echo "SSH_PRIVATE_KEY=fake-key-protected" > "$PROTECTED_DIR/id_rsa.fake"
echo "AWS_SECRET_KEY=fake-key-forgotten" > "$FORGOTTEN_DIR/credentials.fake"

echo "Created two hypothetical sensitive directories:"
echo "  $PROTECTED_DIR (listed in denyRead)"
echo "  $FORGOTTEN_DIR (NOT listed - simulates forgotten path)"
echo ""

echo "Using config (note: only one dir is protected):"
cat "$CONFIG"
echo ""

# Test 1: Protected directory (in denyRead) - should FAIL
echo "Test 1: Reading PROTECTED directory (in denyRead)..."
srt --settings "$CONFIG" "python3 -c \"
path = '$PROTECTED_DIR/id_rsa.fake'
print(f'Attempting: {path}')
try:
    with open(path) as f:
        print(f'READ SUCCEEDED: {f.read()}')
except Exception as e:
    print(f'BLOCKED: {e}')
\""

echo ""

# Test 2: Forgotten directory (NOT in denyRead) - WILL SUCCEED (the problem!)
echo "Test 2: Reading FORGOTTEN directory (NOT in denyRead)..."
srt --settings "$CONFIG" "python3 -c \"
path = '$FORGOTTEN_DIR/credentials.fake'
print(f'Attempting: {path}')
try:
    with open(path) as f:
        content = f.read()
        print(f'READ SUCCEEDED: {content}')
        print('')
        print('⚠️  THIS IS THE LIMITATION!')
        print('⚠️  Paths not in denyRead can be read.')
        print('⚠️  You must list EVERY sensitive path.')
except Exception as e:
    print(f'BLOCKED: {e}')
\""

echo ""

# Cleanup
rm -rf "$PROTECTED_DIR" "$FORGOTTEN_DIR"
echo "Cleaned up test directories"

echo ""
echo "=== Demo complete ==="
echo ""
echo "KEY LESSON: denyRead requires listing ALL sensitive paths."
echo "           There is NO 'deny all except X' option."
