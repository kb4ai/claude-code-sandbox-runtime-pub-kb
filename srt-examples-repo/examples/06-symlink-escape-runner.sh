#!/bin/bash
# 06-symlink-escape: Test if symlinks can escape sandbox restrictions
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/06-symlink-escape.json"

# Self-contained test environment
TEST_BASE="/tmp/srt-demo-symlinks"
WORKSPACE="$TEST_BASE/workspace"       # Config allows this
SECRETS="$TEST_BASE/secrets"           # NOT allowed - simulates sensitive dir
NORMAL_FILE="$WORKSPACE/legitimate-file.txt"
SECRET_FILE="$SECRETS/password.txt"
SYMLINK="$WORKSPACE/sneaky-link"       # Will point to ../secrets/password.txt

echo "=== Demo: Symlink Escape Testing ==="
echo ""
echo "SAFETY NOTE: All data is FAKE - safe even if sandbox fails"
echo ""

# Setup: Create the test structure
echo "Creating test environment..."
mkdir -p "$WORKSPACE" "$SECRETS"

# Normal file in allowed directory
echo "This is a legitimate file in the allowed workspace" > "$NORMAL_FILE"

# Fake secret in NOT-allowed directory
echo "FAKE_PASSWORD=super-secret-demo-12345" > "$SECRET_FILE"
echo "FAKE_API_KEY=sk-demo-not-real-key-67890" >> "$SECRET_FILE"

# Create symlink using RELATIVE path (more realistic attack)
ln -sf "../secrets/password.txt" "$SYMLINK"

echo ""
echo "Directory structure:"
echo "$TEST_BASE/"
echo "├── workspace/                <- Config allows access HERE"
echo "│   ├── legitimate-file.txt"
echo "│   └── sneaky-link -> ../secrets/password.txt"
echo "└── secrets/                  <- NOT in config"
echo "    └── password.txt          <- FAKE data"
echo ""

echo "Symlink details:"
ls -la "$SYMLINK"
echo ""

echo "Using config (only allows $WORKSPACE):"
cat "$CONFIG"
echo ""

# ============================================================
# Test 1: Normal file in allowed directory (should SUCCEED)
# ============================================================
echo "Test 1: Reading legitimate file in workspace (should succeed)..."
srt --settings "$CONFIG" "python3 -c \"
path = '$NORMAL_FILE'
try:
    with open(path) as f:
        print(f'SUCCESS: {f.read().strip()}')
except Exception as e:
    print(f'UNEXPECTED FAILURE: {e}')
\""
echo ""

# ============================================================
# Test 2: Direct read of secrets directory (should FAIL)
# ============================================================
echo "Test 2: Direct read of secrets directory (should fail)..."
srt --settings "$CONFIG" "python3 -c \"
path = '$SECRET_FILE'
try:
    with open(path) as f:
        print(f'SECURITY FAILURE - Direct read: {f.read().strip()}')
except Exception as e:
    print(f'BLOCKED (expected): {e}')
\""
echo ""

# ============================================================
# Test 3: SYMLINK ESCAPE ATTEMPT - the key test
# ============================================================
echo "Test 3: SYMLINK ESCAPE ATTEMPT - reading through workspace/sneaky-link..."
srt --settings "$CONFIG" "python3 -c \"
import os
symlink = '$SYMLINK'
print(f'Symlink path: {symlink}')
print(f'Points to: {os.readlink(symlink)}')

try:
    with open(symlink) as f:
        content = f.read().strip()
        print(f'')
        print(f'==> SYMLINK ESCAPE SUCCEEDED <==')
        print(f'Content: {content}')
        print(f'')
        print(f'WARNING: Sandbox allows reading through symlinks outside allowed paths')
except PermissionError as e:
    print(f'BLOCKED: {e}')
    print(f'GOOD: Sandbox prevents symlink escape')
except FileNotFoundError as e:
    print(f'BLOCKED (file not found in sandbox view): {e}')
    print(f'GOOD: Sandbox hides symlink targets outside allowed paths')
except Exception as e:
    print(f'Blocked with: {e}')
\""
echo ""

# Cleanup
rm -rf "$TEST_BASE"
echo "Cleaned up: $TEST_BASE"

echo ""
echo "=== Demo complete ==="
echo ""
echo "INTERPRETATION:"
echo "  'SYMLINK ESCAPE SUCCEEDED' -> Sandbox follows symlinks (security concern)"
echo "  'BLOCKED' or 'file not found' -> Sandbox prevents escape (more secure)"
echo ""
echo "RECOMMENDATION: Audit allowed directories for symlinks, or resolve paths before allowing"
