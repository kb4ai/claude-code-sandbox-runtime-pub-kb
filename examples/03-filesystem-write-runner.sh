#!/bin/bash
# 03-filesystem-write: Demonstrates write permissions
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/03-filesystem-write.json"
TESTFILE="/tmp/srt-demo-write-test-$$"

echo "=== Demo: Filesystem write permissions ==="
echo "Using config: $CONFIG"
cat "$CONFIG"
echo ""

# Using Python to CLEARLY write from inside sandbox (not shell redirect)
# This makes it unambiguous that the write happens inside the sandbox
echo "Writing to $TESTFILE using Python inside sandbox..."
srt --settings "$CONFIG" "python3 -c \"
import datetime
with open('$TESTFILE', 'w') as f:
    f.write('Hello from sandbox!\\n')
    f.write('Written at: ' + str(datetime.datetime.now()) + '\\n')
    f.write('This file was created by Python running INSIDE the sandbox.\\n')
print('File written successfully inside sandbox')
\""

echo ""
echo "Verifying file contents (using head -v to show path):"
head -v "$TESTFILE"

# Cleanup
rm -f "$TESTFILE"
echo ""
echo "Cleaned up: $TESTFILE"

echo ""
echo "=== Demo complete ==="
