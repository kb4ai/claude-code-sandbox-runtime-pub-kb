#!/bin/bash
# 02-network-allowed: Demonstrates network access control with success AND failure
set -x  # Show all commands executed

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/02-network-allowed.json"

echo "=== Demo: Network access control ==="
echo ""
echo "Config allows ONLY example.com - all other domains blocked"
echo ""

echo "Using config:"
cat "$CONFIG"
echo ""

# ============================================================
# Test 1: Allowed domain (should SUCCEED)
# ============================================================
echo "Test 1: Fetching example.com (ALLOWED - should succeed)..."
RESULT=$(srt --settings "$CONFIG" "curl -s --connect-timeout 10 -w '%{http_code}' -o /dev/null https://example.com" 2>&1)
if [[ "$RESULT" == "200" ]]; then
    echo "SUCCESS: Got HTTP 200 from example.com"
    srt --settings "$CONFIG" "curl -s --connect-timeout 10 https://example.com" | head -3
else
    echo "Result: $RESULT"
fi
echo ""

# ============================================================
# Test 2: Non-allowed domain (should FAIL)
# ============================================================
echo "Test 2: Fetching httpbin.org (NOT allowed - should fail)..."
srt --settings "$CONFIG" "curl -s --connect-timeout 5 https://httpbin.org/get" 2>&1 || echo "BLOCKED (expected): Network access denied"
echo ""

echo "=== Demo complete ==="
echo ""
echo "KEY LESSON: Only domains in allowedDomains can be reached."
echo "            All other network access is blocked by default."
