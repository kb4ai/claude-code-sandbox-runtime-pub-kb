#!/bin/bash
# 05-mandatory-deny: Demonstrates auto-protected files
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/05-mandatory-deny.json"

echo "=== Demo: Mandatory deny paths (auto-protected) ==="
echo "Using config: $CONFIG"
cat "$CONFIG"
echo ""
echo "Note: Even though '.' is in allowWrite, .bashrc is auto-protected"
echo ""

# This should FAIL even though current dir is writable
echo "Attempting to write to .bashrc (should fail)..."
srt --settings "$CONFIG" "echo '# malicious' >> ~/.bashrc 2>&1" || echo "Write to .bashrc correctly blocked!"

echo ""

# Show that normal writes work
echo "Normal write to /tmp (should succeed)..."
srt --settings "$CONFIG" "echo 'normal write' > /tmp/srt-demo-test && cat /tmp/srt-demo-test && rm /tmp/srt-demo-test"

echo ""
echo "=== Demo complete ==="
