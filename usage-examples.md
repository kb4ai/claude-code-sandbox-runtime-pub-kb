# Usage Examples

Practical examples for using `srt` in common scenarios.

## CLI Examples

### Basic Command Sandboxing

```bash
# Run curl - blocks network unless allowed in config
srt curl https://api.github.com/repos/anthropics/claude-code

# Run npm install - needs network and write access
srt npm install

# Run a build script
srt "./scripts/build.sh"

# Run tests
srt "npm test"

# Chain commands
srt "npm install && npm run build && npm test"
```

### File Operations

```bash
# Read a file (reads allowed by default unless in denyRead)
srt cat README.md

# Try to read SSH keys (blocked if ~/.ssh in denyRead)
srt cat ~/.ssh/id_rsa
# cat: /home/user/.ssh/id_rsa: Operation not permitted

# Write to project directory (needs . in allowWrite)
srt "echo 'test' > output.txt"

# Write to protected file (always blocked - mandatory deny)
srt "echo 'bad' >> .bashrc"
# /bin/bash: .bashrc: Operation not permitted
```

### Network Requests

```bash
# HTTP request to allowed domain
srt curl https://github.com

# HTTPS request with verbose output
srt curl -v https://api.github.com/rate_limit

# Request to non-allowed domain (blocked)
srt curl https://evil.com
# Connection blocked by network allowlist

# Use wget instead of curl
srt wget -O - https://example.com

# Clone a git repository
srt git clone https://github.com/user/repo.git
```

### Debug Mode

```bash
# See full sandbox setup
srt --debug curl https://github.com

# Output includes:
# - Config file path and content
# - HTTP/SOCKS proxy ports
# - Network restriction config
# - Full wrapped command
```

## Configuration Examples

### Config: Allow GitHub + npm

`~/.srt-settings.json`:

```json
{
  "network": {
    "allowedDomains": [
      "github.com",
      "*.github.com",
      "api.github.com",
      "lfs.github.com",
      "npmjs.org",
      "*.npmjs.org",
      "registry.npmjs.org"
    ],
    "deniedDomains": []
  },
  "filesystem": {
    "denyRead": ["~/.ssh", "~/.gnupg", "~/.aws"],
    "allowWrite": [".", "/tmp"],
    "denyWrite": [".env", ".env.local", "secrets/"]
  }
}
```

### Config: Offline Development (No Network)

```json
{
  "network": {
    "allowedDomains": [],
    "deniedDomains": []
  },
  "filesystem": {
    "denyRead": ["~/.ssh"],
    "allowWrite": [".", "/tmp"],
    "denyWrite": [".env"]
  }
}
```

### Config: Docker Access

```json
{
  "network": {
    "allowedDomains": ["docker.io", "*.docker.io", "ghcr.io"],
    "deniedDomains": [],
    "allowUnixSockets": ["/var/run/docker.sock"]
  },
  "filesystem": {
    "denyRead": [],
    "allowWrite": [".", "/tmp"],
    "denyWrite": []
  }
}
```

**Warning**: Allowing Docker socket grants host access - use with caution.

### Config: Python Development

```json
{
  "network": {
    "allowedDomains": [
      "pypi.org",
      "*.pypi.org",
      "files.pythonhosted.org",
      "github.com",
      "*.github.com"
    ],
    "deniedDomains": []
  },
  "filesystem": {
    "denyRead": ["~/.ssh"],
    "allowWrite": [".", "/tmp", "venv/", ".venv/"],
    "denyWrite": [".env", "secrets.py"]
  }
}
```

### Config: Rust Development

```json
{
  "network": {
    "allowedDomains": [
      "crates.io",
      "*.crates.io",
      "static.crates.io",
      "github.com",
      "*.github.com"
    ],
    "deniedDomains": []
  },
  "filesystem": {
    "denyRead": ["~/.ssh"],
    "allowWrite": [".", "/tmp", "target/"],
    "denyWrite": [".env"]
  }
}
```

## Sandboxing MCP Servers

A key use case for `srt` is sandboxing Model Context Protocol (MCP) servers.

### Example: Filesystem MCP Server

`.mcp.json` **without** sandboxing:

```json
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem"]
    }
  }
}
```

`.mcp.json` **with** sandboxing:

```json
{
  "mcpServers": {
    "filesystem": {
      "command": "srt",
      "args": ["npx", "-y", "@modelcontextprotocol/server-filesystem"]
    }
  }
}
```

### Example: Database MCP Server

Restrict database MCP server to only access specific files:

```json
{
  "mcpServers": {
    "sqlite": {
      "command": "srt",
      "args": ["--settings", "/path/to/sqlite-sandbox.json", "npx", "-y", "@modelcontextprotocol/server-sqlite"]
    }
  }
}
```

`/path/to/sqlite-sandbox.json`:

```json
{
  "network": {
    "allowedDomains": [],
    "deniedDomains": []
  },
  "filesystem": {
    "denyRead": ["~/.ssh", "~/.gnupg"],
    "allowWrite": ["./data/"],
    "denyWrite": []
  }
}
```

## Programmatic Usage (TypeScript/JavaScript)

### Basic Library Usage

```typescript
import { SandboxManager, type SandboxRuntimeConfig } from '@anthropic-ai/sandbox-runtime'
import { spawn } from 'child_process'

const config: SandboxRuntimeConfig = {
  network: {
    allowedDomains: ['example.com', 'api.github.com'],
    deniedDomains: [],
  },
  filesystem: {
    denyRead: ['~/.ssh'],
    allowWrite: ['.', '/tmp'],
    denyWrite: ['.env'],
  },
}

// Initialize sandbox (starts proxy servers)
await SandboxManager.initialize(config)

// Wrap a command
const sandboxedCommand = await SandboxManager.wrapWithSandbox('curl https://example.com')

// Execute
const child = spawn(sandboxedCommand, { shell: true, stdio: 'inherit' })

child.on('exit', (code) => {
  console.log(`Exited with code ${code}`)
  // Cleanup (automatic on process exit, but can be explicit)
  SandboxManager.reset()
})
```

### With User Permission Callback

```typescript
import { SandboxManager, type SandboxRuntimeConfig, type SandboxAskCallback } from '@anthropic-ai/sandbox-runtime'

const config: SandboxRuntimeConfig = {
  network: {
    allowedDomains: ['github.com'],
    deniedDomains: [],
  },
  filesystem: {
    denyRead: [],
    allowWrite: ['.'],
    denyWrite: [],
  },
}

// Called when accessing domains not in allow/deny lists
const askCallback: SandboxAskCallback = async ({ host, port }) => {
  console.log(`Process wants to access ${host}:${port}`)
  // Return true to allow, false to deny
  // In a real app, prompt the user
  return false
}

await SandboxManager.initialize(config, askCallback)

const cmd = await SandboxManager.wrapWithSandbox('curl https://unknown-domain.com')
// Will call askCallback for unknown-domain.com
```

### Check Dependencies

```typescript
import { SandboxManager } from '@anthropic-ai/sandbox-runtime'

// Check if platform is supported and dependencies available
const ready = SandboxManager.checkDependencies()

if (!ready) {
  console.error('Missing dependencies. Install: bubblewrap, socat, ripgrep')
  process.exit(1)
}
```

### Get Current Config

```typescript
// After initialize()
const config = SandboxManager.getConfig()
console.log('Allowed domains:', config?.network.allowedDomains)

// Update config
SandboxManager.updateConfig({
  ...config!,
  network: {
    ...config!.network,
    allowedDomains: [...config!.network.allowedDomains, 'new-domain.com'],
  },
})
```

### Access Violation Store (macOS)

```typescript
import { SandboxManager } from '@anthropic-ai/sandbox-runtime'

// Initialize with log monitor enabled (macOS only)
await SandboxManager.initialize(config, undefined, true)

// After running a command
const violationStore = SandboxManager.getSandboxViolationStore()
const violations = violationStore.getViolationsForCommand('my-command')

for (const v of violations) {
  console.log('Violation:', v.line)
}
```

## Testing with `srt`

### Running Jest

Jest's Watchman can cause issues. Disable it:

```bash
srt "jest --no-watchman"
```

### Running Pytest

```bash
srt "pytest tests/"
```

### Integration Tests

Create a test-specific config:

```bash
srt --settings ./test-sandbox.json "npm run test:integration"
```

## Debugging

### Trace Denied Operations (Linux)

```bash
# All denied syscalls
strace -f srt curl https://example.com 2>&1 | grep EPERM

# File operations
strace -f -e trace=open,openat,stat,access srt ./script.sh 2>&1 | grep EPERM

# Network operations
strace -f -e trace=network srt curl https://example.com 2>&1 | grep EPERM
```

### View Sandbox Profile (macOS)

```bash
# Stream sandbox violations in real-time
log stream --predicate 'process == "sandbox-exec"' --style syslog
```

### Inspect Wrapped Command

```bash
# See the full bwrap/sandbox-exec command
srt --debug echo hello 2>&1 | grep -A 100 "Wrapped command"
```

---
*See also: [cli-tools-overview.md](cli-tools-overview.md), [library-api.md](library-api.md)*
