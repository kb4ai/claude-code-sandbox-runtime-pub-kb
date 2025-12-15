#!/bin/bash
# 05-mandatory-deny: Demonstrates auto-protected files using SAFE temp paths
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/05-mandatory-deny.json"
TEST_REPO="/tmp/srt-demo-mandatory-test"

echo "=== Demo: Mandatory deny paths (auto-protected) ==="
echo ""
echo "SAFETY NOTE: Testing with temp git repo, not real user files"
echo ""

# Setup: Create a temp git repo to test .git/config protection
echo "Setting up temp git repo for safe testing..."
mkdir -p "$TEST_REPO"
cd "$TEST_REPO"
git init --quiet
echo "some_setting = value" >> .git/config
echo "Created temp repo at: $TEST_REPO"
echo "Original .git/config:"
cat .git/config
echo ""

echo "Using config (allows writing to $TEST_REPO):"
cat "$CONFIG"
echo ""

# Test 1: Normal file write should succeed
echo "Test 1: Normal write (should succeed)..."
srt --settings "$CONFIG" "python3 -c \"
path = '$TEST_REPO/normal-file.txt'
with open(path, 'w') as f:
    f.write('This write should succeed')
print(f'Wrote to: {path}')
\""

echo ""

# Test 2: .git/config is auto-protected - should FAIL
echo "Test 2: Attempting write to .git/config (auto-protected - should fail)..."
srt --settings "$CONFIG" "python3 -c \"
import os
path = '$TEST_REPO/.git/config'
print(f'Attempting to write to: {path}')
try:
    with open(path, 'a') as f:
        f.write('\\n# malicious_hook = bad')
    print('SECURITY FAILURE: Write to .git/config succeeded!')
except PermissionError as e:
    print(f'BLOCKED: {e}')
    print('GOOD: .git/config is auto-protected')
except Exception as e:
    print(f'Blocked with: {e}')
\""

echo ""

# Cleanup
cd /
rm -rf "$TEST_REPO"
echo "Cleaned up: $TEST_REPO"

echo ""
echo "=== Demo complete ==="
echo ""
echo "Auto-protected paths include:"
echo "  .bashrc, .zshrc, .profile (shell configs)"
echo "  .gitconfig, .git/hooks/, .git/config (git)"
echo "  .vscode/, .idea/ (IDE configs)"
echo "  .claude/commands/, .claude/agents/"
