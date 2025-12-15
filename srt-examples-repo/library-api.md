# Library API Reference

Complete API reference for using `@anthropic-ai/sandbox-runtime` as a library in TypeScript/JavaScript.

## Installation

```bash
npm install @anthropic-ai/sandbox-runtime
```

## Exports

```typescript
// Main manager
import { SandboxManager } from '@anthropic-ai/sandbox-runtime'

// Violation tracking
import { SandboxViolationStore } from '@anthropic-ai/sandbox-runtime'

// Configuration types
import type {
  SandboxRuntimeConfig,
  NetworkConfig,
  FilesystemConfig,
  IgnoreViolationsConfig,
} from '@anthropic-ai/sandbox-runtime'

// Schema types
import type {
  SandboxAskCallback,
  FsReadRestrictionConfig,
  FsWriteRestrictionConfig,
  NetworkRestrictionConfig,
  NetworkHostPattern,
} from '@anthropic-ai/sandbox-runtime'

// Zod schemas (for validation)
import {
  SandboxRuntimeConfigSchema,
  NetworkConfigSchema,
  FilesystemConfigSchema,
  IgnoreViolationsConfigSchema,
  RipgrepConfigSchema,
} from '@anthropic-ai/sandbox-runtime'

// Utilities
import { getDefaultWritePaths } from '@anthropic-ai/sandbox-runtime'

// macOS-specific
import type { SandboxViolationEvent } from '@anthropic-ai/sandbox-runtime'
```

## SandboxManager

The main singleton interface for sandbox operations. Runs on the **host machine** (outside the sandbox).

### `initialize(config, callback?, enableLogMonitor?)`

Initialize the sandbox with configuration and start proxy servers.

```typescript
await SandboxManager.initialize(
  config: SandboxRuntimeConfig,
  sandboxAskCallback?: SandboxAskCallback,
  enableLogMonitor?: boolean  // macOS only, default: false
): Promise<void>
```

**Parameters:**

* `config` - Sandbox configuration (see SandboxRuntimeConfig below)
* `sandboxAskCallback` - Called when network request doesn't match allow/deny rules
* `enableLogMonitor` - Enable macOS sandbox violation log monitoring

**Throws:** Error if dependencies are missing

**Example:**

```typescript
const config: SandboxRuntimeConfig = {
  network: {
    allowedDomains: ['github.com'],
    deniedDomains: [],
  },
  filesystem: {
    denyRead: ['~/.ssh'],
    allowWrite: ['.'],
    denyWrite: ['.env'],
  },
}

await SandboxManager.initialize(config)
```

### `wrapWithSandbox(command, binShell?, customConfig?, abortSignal?)`

Wrap a command with sandbox restrictions.

```typescript
const wrappedCmd = await SandboxManager.wrapWithSandbox(
  command: string,
  binShell?: string,
  customConfig?: Partial<SandboxRuntimeConfig>,
  abortSignal?: AbortSignal
): Promise<string>
```

**Parameters:**

* `command` - The command to sandbox
* `binShell` - Custom shell path (default: system shell)
* `customConfig` - Override parts of the initialized config
* `abortSignal` - Signal to abort command preparation

**Returns:** Shell command string ready to execute

**Example:**

```typescript
const cmd = await SandboxManager.wrapWithSandbox('curl https://api.github.com')
// Returns: bwrap --ro-bind / / --tmpfs /tmp ... /bin/bash -c 'curl ...'

// Execute with spawn
const child = spawn(cmd, { shell: true, stdio: 'inherit' })
```

### `reset()`

Clean up all sandbox resources (proxies, sockets, bridges).

```typescript
await SandboxManager.reset(): Promise<void>
```

Called automatically on process exit, but can be called manually.

### `checkDependencies(ripgrepConfig?)`

Check if sandbox dependencies are available.

```typescript
const ready = SandboxManager.checkDependencies(
  ripgrepConfig?: { command: string; args?: string[] }
): boolean
```

**Returns:** `true` if all dependencies available

**Platform dependencies:**

* Linux: `bubblewrap`, `socat`, `ripgrep`
* macOS: `ripgrep`

### `isSandboxingEnabled()`

Check if sandboxing has been initialized.

```typescript
const enabled = SandboxManager.isSandboxingEnabled(): boolean
```

### `isSupportedPlatform(platform)`

Check if platform supports sandboxing.

```typescript
const supported = SandboxManager.isSupportedPlatform(platform: 'macos' | 'linux' | 'windows'): boolean
```

**Supported:** `macos`, `linux`
**Not supported:** `windows`

### `getConfig()` / `updateConfig(config)`

Get or update the current configuration.

```typescript
const config = SandboxManager.getConfig(): SandboxRuntimeConfig | undefined

SandboxManager.updateConfig(newConfig: SandboxRuntimeConfig): void
```

### Configuration Getters

```typescript
// Filesystem
SandboxManager.getFsReadConfig(): FsReadRestrictionConfig
SandboxManager.getFsWriteConfig(): FsWriteRestrictionConfig

// Network
SandboxManager.getNetworkRestrictionConfig(): NetworkRestrictionConfig
SandboxManager.getProxyPort(): number | undefined
SandboxManager.getSocksProxyPort(): number | undefined
SandboxManager.getLinuxHttpSocketPath(): string | undefined
SandboxManager.getLinuxSocksSocketPath(): string | undefined
SandboxManager.getAllowUnixSockets(): string[] | undefined
SandboxManager.getAllowLocalBinding(): boolean | undefined

// Other
SandboxManager.getIgnoreViolations(): Record<string, string[]> | undefined
SandboxManager.getEnableWeakerNestedSandbox(): boolean | undefined
```

### Violation Handling

```typescript
// Get violation store
const store = SandboxManager.getSandboxViolationStore(): SandboxViolationStore

// Annotate stderr with violations (macOS)
const annotated = SandboxManager.annotateStderrWithSandboxFailures(
  command: string,
  stderr: string
): string

// Get Linux glob pattern warnings
const warnings = SandboxManager.getLinuxGlobPatternWarnings(): string[]
```

### Network Initialization

```typescript
// Wait for network infrastructure to be ready
const ready = await SandboxManager.waitForNetworkInitialization(): Promise<boolean>
```

## Type Definitions

### SandboxRuntimeConfig

Main configuration object passed to `initialize()`.

```typescript
interface SandboxRuntimeConfig {
  network: {
    // Domains allowed for network access (allow-only pattern)
    allowedDomains: string[]
    // Domains explicitly denied (checked first)
    deniedDomains: string[]
    // Unix sockets to allow (macOS only)
    allowUnixSockets?: string[]
    // Allow ALL Unix sockets (Linux only, disables blocking)
    allowAllUnixSockets?: boolean
    // Allow binding to local ports
    allowLocalBinding?: boolean
    // External HTTP proxy port (skip starting internal proxy)
    httpProxyPort?: number
    // External SOCKS proxy port (skip starting internal proxy)
    socksProxyPort?: number
  }
  filesystem: {
    // Paths to deny reading (deny-only pattern)
    denyRead: string[]
    // Paths to allow writing (allow-only pattern)
    allowWrite: string[]
    // Paths to deny within allowed paths
    denyWrite: string[]
  }
  // Violations to ignore by command pattern
  ignoreViolations?: Record<string, string[]>
  // Enable weaker sandbox for Docker environments
  enableWeakerNestedSandbox?: boolean
  // Custom ripgrep configuration
  ripgrep?: {
    command: string
    args?: string[]
  }
  // Max depth to search for dangerous files (Linux, default: 3)
  mandatoryDenySearchDepth?: number
}
```

### FsReadRestrictionConfig

Read restrictions (deny-only pattern).

```typescript
interface FsReadRestrictionConfig {
  // Paths denied for reading
  // Empty array = allow all reads
  denyOnly: string[]
}
```

### FsWriteRestrictionConfig

Write restrictions (allow-only pattern).

```typescript
interface FsWriteRestrictionConfig {
  // Paths allowed for writing
  // Empty array = deny ALL writes
  allowOnly: string[]
  // Exceptions within allowed paths
  denyWithinAllow: string[]
}
```

### NetworkRestrictionConfig

Network restrictions (allow-only pattern).

```typescript
interface NetworkRestrictionConfig {
  // Hosts allowed for connections
  // Empty = deny all network
  allowedHosts?: string[]
  // Hosts explicitly denied (checked first)
  deniedHosts?: string[]
}
```

### SandboxAskCallback

Callback for network requests not matching rules.

```typescript
type NetworkHostPattern = {
  host: string
  port: number | undefined
}

type SandboxAskCallback = (params: NetworkHostPattern) => Promise<boolean>
```

**Example:**

```typescript
const askUser: SandboxAskCallback = async ({ host, port }) => {
  const answer = await promptUser(`Allow connection to ${host}:${port}?`)
  return answer === 'yes'
}
```

## SandboxViolationStore

Tracks sandbox violations (primarily useful on macOS).

```typescript
import { SandboxViolationStore } from '@anthropic-ai/sandbox-runtime'

const store = SandboxManager.getSandboxViolationStore()

// Get violations for a specific command
const violations = store.getViolationsForCommand('curl https://example.com')

for (const v of violations) {
  console.log(v.line)  // Violation log line
}
```

## Zod Schemas

Use for validating configuration files.

```typescript
import { SandboxRuntimeConfigSchema } from '@anthropic-ai/sandbox-runtime'
import * as fs from 'fs'

const content = fs.readFileSync('config.json', 'utf-8')
const parsed = JSON.parse(content)

const result = SandboxRuntimeConfigSchema.safeParse(parsed)

if (!result.success) {
  console.error('Invalid config:', result.error.issues)
  process.exit(1)
}

// result.data is typed as SandboxRuntimeConfig
await SandboxManager.initialize(result.data)
```

## Utility Functions

### getDefaultWritePaths()

Get default system paths that are always writable.

```typescript
import { getDefaultWritePaths } from '@anthropic-ai/sandbox-runtime'

const paths = getDefaultWritePaths()
// ['/dev/null', '/tmp/claude', ...]
```

## Complete Example

```typescript
import {
  SandboxManager,
  SandboxRuntimeConfigSchema,
  type SandboxRuntimeConfig,
  type SandboxAskCallback,
} from '@anthropic-ai/sandbox-runtime'
import { spawn } from 'child_process'
import * as fs from 'fs'

async function main() {
  // Load and validate config
  const configPath = process.env.SRT_CONFIG || '~/.srt-settings.json'
  const content = fs.readFileSync(configPath, 'utf-8')
  const result = SandboxRuntimeConfigSchema.safeParse(JSON.parse(content))

  if (!result.success) {
    console.error('Invalid config')
    process.exit(1)
  }

  const config: SandboxRuntimeConfig = result.data

  // Permission callback for unknown domains
  const askCallback: SandboxAskCallback = async ({ host, port }) => {
    console.log(`Unknown domain: ${host}:${port}`)
    return false  // Deny by default
  }

  // Check dependencies
  if (!SandboxManager.checkDependencies()) {
    console.error('Missing sandbox dependencies')
    process.exit(1)
  }

  // Initialize with log monitoring (macOS)
  const enableLogs = process.platform === 'darwin'
  await SandboxManager.initialize(config, askCallback, enableLogs)

  // Run sandboxed command
  const command = process.argv.slice(2).join(' ')
  const sandboxedCmd = await SandboxManager.wrapWithSandbox(command)

  const child = spawn(sandboxedCmd, {
    shell: true,
    stdio: 'inherit',
  })

  child.on('exit', async (code) => {
    // Check for violations (macOS)
    const violations = SandboxManager.getSandboxViolationStore()
      .getViolationsForCommand(command)

    if (violations.length > 0) {
      console.error('\nSandbox violations detected:')
      violations.forEach(v => console.error(`  ${v.line}`))
    }

    await SandboxManager.reset()
    process.exit(code ?? 0)
  })
}

main().catch(console.error)
```

---
*See also: [usage-examples.md](usage-examples.md), [architecture.md](architecture.md)*
