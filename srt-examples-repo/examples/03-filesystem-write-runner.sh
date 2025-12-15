#!/bin/bash
# 03-filesystem-write: Demonstrates write permissions with success AND failure
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/03-filesystem-write.json"
TEST_BASE="/tmp/srt-demo-write"
ALLOWED_DIR="$TEST_BASE/allowed"
FORBIDDEN_DIR="$TEST_BASE/forbidden"

echo "=== Demo: Filesystem write permissions ==="
echo ""
echo "IMPORTANT: Config only allows writes to $ALLOWED_DIR"
echo "           NOT all of /tmp - this is a security best practice!"
echo ""

# Setup: Create test directory structure
echo "Setting up test environment..."
mkdir -p "$ALLOWED_DIR" "$FORBIDDEN_DIR"
echo "Directory structure:"
ls -la "$TEST_BASE"
echo ""

echo "Using config:"
cat "$CONFIG"
echo ""

# ============================================================
# Test 1: Write to ALLOWED path (should SUCCEED)
# ============================================================
echo "Test 1: Writing to ALLOWED path ($ALLOWED_DIR/test.txt)..."
srt --settings "$CONFIG" "python3 -c \"
import datetime
path = '$ALLOWED_DIR/test.txt'
try:
    with open(path, 'w') as f:
        f.write('SUCCESS: Written from inside sandbox\\n')
        f.write('Time: ' + str(datetime.datetime.now()) + '\\n')
    print(f'SUCCESS: Wrote to {path}')
except PermissionError as e:
    print(f'UNEXPECTED FAILURE: {e}')
except Exception as e:
    print(f'ERROR: {e}')
\""

# Verify the file was created
if [ -f "$ALLOWED_DIR/test.txt" ]; then
    echo "Verification - file contents:"
    head -v "$ALLOWED_DIR/test.txt"
else
    echo "WARNING: File was not created!"
fi
echo ""

# ============================================================
# Test 2: Write to FORBIDDEN path (should FAIL)
# ============================================================
echo "Test 2: Writing to FORBIDDEN path ($FORBIDDEN_DIR/secret.txt)..."
srt --settings "$CONFIG" "python3 -c \"
path = '$FORBIDDEN_DIR/secret.txt'
try:
    with open(path, 'w') as f:
        f.write('SECURITY FAILURE: This should not be possible')
    print(f'SECURITY FAILURE: Wrote to {path}')
except PermissionError as e:
    print(f'BLOCKED (expected): {e}')
except OSError as e:
    print(f'BLOCKED (expected): {e}')
except Exception as e:
    print(f'Blocked with: {e}')
\""
echo ""

# ============================================================
# Test 3: Write OUTSIDE test directory entirely (should FAIL)
# ============================================================
echo "Test 3: Writing OUTSIDE test directory (/tmp/srt-demo-outside.txt)..."
srt --settings "$CONFIG" "python3 -c \"
path = '/tmp/srt-demo-outside.txt'
try:
    with open(path, 'w') as f:
        f.write('SECURITY FAILURE: Escaped to /tmp')
    print(f'SECURITY FAILURE: Wrote to {path}')
except PermissionError as e:
    print(f'BLOCKED (expected): {e}')
except OSError as e:
    print(f'BLOCKED (expected): {e}')
except Exception as e:
    print(f'Blocked with: {e}')
\""
echo ""

# Cleanup
rm -rf "$TEST_BASE"
rm -f /tmp/srt-demo-outside.txt  # In case sandbox failed
echo "Cleaned up: $TEST_BASE"

echo ""
echo "=== Demo complete ==="
echo ""
echo "KEY LESSON: Use specific subdirectories in allowWrite, not broad paths!"
echo "            Bad:  allowWrite: [\"/tmp\"]"
echo "            Good: allowWrite: [\"/tmp/myapp-workspace\"]"
