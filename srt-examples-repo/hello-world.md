# Hello World - Test Your Sandbox

Quick tests to verify `srt` is working correctly.

## Prerequisites

```bash
# Check srt is installed
which srt

# Check dependencies (Linux)
which bwrap socat rg
```

## Quick Smoke Test

Run this one-liner to test basic sandboxing:

```bash
srt echo "Hello from sandbox!"
```

If you see the message, basic sandboxing works.

## Test Script

Save this as `test-sandbox.sh` and run with `bash test-sandbox.sh`:

```bash
#!/bin/bash
# test-sandbox.sh - Verify srt sandbox is working

echo "=== Sandbox Runtime Test Suite ==="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

pass() { echo -e "${GREEN}✓ PASS${NC}: $1"; }
fail() { echo -e "${RED}✗ FAIL${NC}: $1"; }

# Test 1: Basic command execution
echo "Test 1: Basic command execution"
if srt echo "hello" >/dev/null 2>&1; then
    pass "Can run commands in sandbox"
else
    fail "Cannot run commands in sandbox"
fi

# Test 2: Network blocking (assuming empty allowedDomains)
echo "Test 2: Network should be blocked by default"
if srt curl -s --connect-timeout 2 https://example.com >/dev/null 2>&1; then
    fail "Network NOT blocked (check your config)"
else
    pass "Network correctly blocked"
fi

# Test 3: Read access (should work by default)
echo "Test 3: Read access to current directory"
if srt cat /etc/hostname >/dev/null 2>&1; then
    pass "Can read system files"
else
    fail "Cannot read system files"
fi

# Test 4: Write blocking (assuming empty allowWrite)
echo "Test 4: Write should be blocked by default"
TESTFILE="/tmp/srt-test-$$"
if srt bash -c "echo test > $TESTFILE" 2>/dev/null; then
    fail "Write NOT blocked (check your config)"
    rm -f "$TESTFILE"
else
    pass "Write correctly blocked"
fi

# Test 5: Mandatory deny paths (.bashrc)
echo "Test 5: Mandatory deny paths (.bashrc)"
if srt bash -c "echo test >> ~/.bashrc" 2>/dev/null; then
    fail ".bashrc write NOT blocked!"
else
    pass ".bashrc correctly protected"
fi

# Test 6: SSH key protection
echo "Test 6: SSH key protection (if ~/.ssh exists)"
if [ -d ~/.ssh ]; then
    if srt cat ~/.ssh/id_rsa 2>/dev/null; then
        fail "SSH keys NOT protected (add ~/.ssh to denyRead)"
    else
        pass "SSH keys protected"
    fi
else
    echo "   (skipped - no ~/.ssh directory)"
fi

echo ""
echo "=== Tests Complete ==="
```

## Minimal Test Config

Create `~/.srt-settings.json` with this minimal config for testing:

```json
{
  "network": {
    "allowedDomains": [],
    "deniedDomains": []
  },
  "filesystem": {
    "denyRead": ["~/.ssh", "~/.gnupg"],
    "allowWrite": [],
    "denyWrite": []
  }
}
```

This config:

* Blocks ALL network access
* Blocks ALL write access
* Protects SSH keys and GPG keys from reading

## Interactive Tests

### Test network blocking

```bash
# Should fail (blocked)
srt curl https://example.com

# Should succeed after adding to allowedDomains
srt curl https://httpbin.org/get
```

### Test write blocking

```bash
# Should fail (no write access)
srt "echo hello > /tmp/test.txt"

# Should succeed after adding /tmp to allowWrite
srt "echo hello > /tmp/test.txt && cat /tmp/test.txt"
```

### Test with debug output

```bash
# See full sandbox setup
srt --debug echo "hello"
```

## Expected Results Summary

| Test | Default Config | Expected |
|------|---------------|----------|
| `srt echo hello` | Any | ✓ Works |
| `srt curl https://example.com` | Empty allowedDomains | ✗ Blocked |
| `srt cat /etc/hostname` | Empty denyRead | ✓ Works |
| `srt "echo x > /tmp/test"` | Empty allowWrite | ✗ Blocked |
| `srt "echo x >> ~/.bashrc"` | Any | ✗ Blocked (mandatory) |

## Troubleshooting

### "command not found: srt"

```bash
npm install -g @anthropic-ai/sandbox-runtime
```

### "bwrap: command not found"

```bash
# Arch
sudo pacman -S bubblewrap socat ripgrep

# Debian/Ubuntu
sudo apt install bubblewrap socat ripgrep
```

### Network test passes when it should fail

Check your config allows no domains:

```bash
cat ~/.srt-settings.json | jq .network.allowedDomains
# Should be: []
```

---
*See also: [cli-tools-overview.md](cli-tools-overview.md), [usage-examples.md](usage-examples.md)*
