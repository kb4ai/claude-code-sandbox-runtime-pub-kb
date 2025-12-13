#!/bin/bash
# 03-filesystem-write: Demonstrates write permissions
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/03-filesystem-write.json"
TESTFILE="/tmp/srt-demo-test-$$"

echo "=== Demo: Filesystem write permissions ==="
echo "Using config: $CONFIG"
cat "$CONFIG"
echo ""

# This should SUCCEED - /tmp is in allowWrite
echo "Writing to /tmp (should succeed)..."
srt --settings "$CONFIG" "echo 'Hello from sandbox' > $TESTFILE && cat $TESTFILE"

# Cleanup
rm -f "$TESTFILE"

echo ""
echo "=== Demo complete ==="
