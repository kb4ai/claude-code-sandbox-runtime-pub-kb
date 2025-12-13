# Coding Guidelines for srt-demo Examples

## Safety Principles

### NEVER Use Real User Files

**CRITICAL**: Examples must NEVER reference actual user files that could be damaged if the sandbox fails.

**Bad** (real files):
```bash
srt "cat ~/.ssh/id_rsa"
srt "echo test >> ~/.bashrc"
srt "rm ~/.gnupg/private-keys-v1.d/*"
```

**Good** (hypothetical paths):
```bash
srt "cat ~/.ssh.hypothetical.demo/id_rsa.example"
srt "echo test >> /tmp/demo-bashrc-copy"
srt "cat ~/.gnupg.hypothetical.demo/example-key"
```

### Use Temporary/Isolated Paths

* Always use `/tmp/srt-demo-*` for test files
* Create hypothetical directory names: `.foo.hypothetical.demo/`
* Copy sensitive file patterns to temp locations for demos
* Clean up all temp files after each example

### NEVER Allow Broad System Paths

**CRITICAL**: Never configure `allowWrite` or `allowRead` to include broad system directories:

**Bad** (overly broad):
```json
{
  "allowWrite": ["/tmp"],           // Too broad - use specific subdir
  "allowWrite": ["/proc"],          // Dangerous - process info exposure
  "allowWrite": ["/etc"],           // Dangerous - system config
  "allowWrite": ["/sys"],           // Dangerous - kernel interface
  "allowWrite": ["/dev"],           // Dangerous - device access
  "denyRead": []                    // Forgets many sensitive paths
}
```

**Good** (restricted):
```json
{
  "allowWrite": ["/tmp/srt-demo-mytest"],  // Specific subdirectory
  "denyRead": [
    "~/.ssh", "~/.gnupg", "~/.aws",        // Known sensitive dirs
    "/etc/shadow", "/etc/passwd"
  ]
}
```

### Design Examples to Be Safe Even If Sandbox Fails

**Key principle**: If the sandbox completely fails, the example should still cause no harm.

* All "sensitive" test data should be fake data you create
* Don't rely on the sandbox to protect real files
* Structure: create fake secrets → test protection → cleanup
* Even successful "escapes" only access your demo data

### Why This Matters

1. **Sandbox bugs exist** - srt is beta software
2. **Config errors happen** - user might have wrong settings
3. **Demo accidents** - copy-pasting commands without understanding
4. **Defense in depth** - even if sandbox fails, no real data at risk

## Educational Structure

### Show Both Success AND Failure in Each Example

**Key principle**: Each example should demonstrate BOTH a successful operation AND a blocked operation, so learners see the contrast.

**Bad** (only shows one outcome):
```bash
# Only shows blocked case - learner doesn't see what success looks like
srt "cat /blocked/path"  # FAIL
```

**Good** (shows contrast):
```bash
# Test 1: This SHOULD succeed (path is allowed)
srt "cat /tmp/srt-demo/allowed/file.txt"  # SUCCESS

# Test 2: This SHOULD fail (path is NOT allowed)
srt "cat /tmp/srt-demo/forbidden/secret.txt"  # BLOCKED
```

### Self-Contained Test Environments

Create a complete test environment within each example:

```
/tmp/srt-demo-example/
├── allowed/          <- config allows access here
│   └── safe-file.txt
├── forbidden/        <- config blocks access here
│   └── secret.txt    (contains FAKE data)
└── setup/            <- helper files if needed
```

Benefits:
* Learner sees both outcomes in one example
* All paths are under your control
* Safe even if sandbox fails (only fake data at risk)
* Easy cleanup: `rm -rf /tmp/srt-demo-example`

## Example Structure

### File Naming

```
NN-topic.md           # Description (shown to user)
NN-topic-runner.sh    # Runner script (with set -x)
NN-topic.json         # Optional: custom srt config
```

### Runner Script Pattern

```bash
#!/bin/bash
set -x  # Show all commands for transparency

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/NN-topic.json"

echo "=== Demo: Topic Name ==="

# Use clear commands that OBVIOUSLY run inside sandbox
# Bad:  echo 'text' > /tmp/file   (redirect might be outside)
# Good: python3 -c 'open("/tmp/file","w").write("text")'

# ... demo commands ...

# ALWAYS cleanup
rm -f /tmp/srt-demo-*

echo "=== Demo complete ==="
```

### Show File Paths in Output

When displaying file contents, show the path being read:

```bash
# Bad - unclear what's being shown
cat /tmp/srt-demo-output

# Good - shows path in output
head -v /tmp/srt-demo-output
# or
echo "Contents of /tmp/srt-demo-output:"
cat /tmp/srt-demo-output
```

## Security Demonstration Guidelines

### For "Blocked" Demos

When demonstrating blocked operations:

1. Use hypothetical paths that don't exist
2. Show the EPERM/blocked error clearly
3. Explain WHY it's blocked

### For "Allowed" Demos

When demonstrating allowed operations:

1. Use temp directories only
2. Create test files, then clean up
3. Show successful output clearly

### Symlink Testing

When testing symlink behavior:

1. Create symlinks in `/tmp` only
2. Point to safe targets (also in `/tmp`)
3. Don't create symlinks pointing to real user files

## Known Limitations to Document

### Filesystem Read (deny-only pattern)

The current `denyRead` is **deny-only**, meaning:

* You must list EVERY sensitive path to protect it
* Missing a path = it can be read
* No way to "deny all except these paths"

**Document this clearly** - it's a significant security consideration.

### Linux-Specific

* No glob patterns (unlike macOS)
* Mandatory deny only protects EXISTING files
* Symlinks may or may not follow restrictions (test needed)
