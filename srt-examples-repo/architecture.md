# Sandbox Runtime Architecture

## How It Works

The sandbox uses OS-level primitives to enforce restrictions on the entire process tree.

## Platform Implementations

### Linux (Arch)

Uses [bubblewrap](https://github.com/containers/bubblewrap) (`bwrap`) for containerization with:

* Network namespace isolation
* Filesystem bind mounts (read-only / read-write)
* PID namespace isolation
* Seccomp BPF filters for syscall filtering

### macOS

Uses `sandbox-exec` with dynamically generated [Seatbelt profiles](https://reverse.put.as/wp-content/uploads/2011/09/Apple-Sandbox-Guide-v1.0.pdf).

## Dual Isolation Model

Both filesystem AND network isolation required for effective sandboxing:

* Without file isolation: could exfiltrate SSH keys
* Without network isolation: could escape sandbox via network

## Network Isolation (Linux)

```
┌─────────────────────────────────────────────────────────┐
│  Host System                                            │
│  ┌─────────────────┐  ┌─────────────────┐              │
│  │  HTTP Proxy     │  │  SOCKS5 Proxy   │              │
│  │  (localhost)    │  │  (localhost)    │              │
│  └────────┬────────┘  └────────┬────────┘              │
│           │                     │                       │
│           │  Unix Domain Sockets (bind-mounted)         │
│           │                     │                       │
│  ┌────────┴─────────────────────┴────────┐              │
│  │  Bubblewrap Container                 │              │
│  │  (network namespace removed)          │              │
│  │  ┌─────────────────────────────────┐  │              │
│  │  │  Sandboxed Process              │  │              │
│  │  │  HTTP_PROXY / HTTPS_PROXY env   │  │              │
│  │  └─────────────────────────────────┘  │              │
│  └───────────────────────────────────────┘              │
└─────────────────────────────────────────────────────────┘
```

Traffic flow:

1. Network namespace removed from sandboxed process
2. All traffic must go through Unix domain sockets
3. Sockets bind-mounted from host (using `socat`)
4. Proxies on host enforce domain allowlists

## Seccomp BPF (Linux)

Blocks Unix domain socket creation at syscall level:

* Pre-generated BPF filters for x64/arm64 (~104 bytes each)
* Intercepts `socket(AF_UNIX, ...)` syscall
* Returns `EPERM` to block creation
* Applied via `apply-seccomp` binary after bwrap setup

Two-stage application:

1. Outer bwrap creates sandbox
2. Network bridging (socat) starts
3. apply-seccomp applies seccomp filter
4. User command runs with all restrictions

## Source Code Structure

```
src/
├── index.ts                  # Library exports
├── cli.ts                    # CLI entrypoint (srt command)
├── utils/
│   ├── debug.ts             # Debug logging
│   ├── settings.ts          # Settings reader
│   ├── platform.ts          # Platform detection
│   └── exec.ts              # Command execution
└── sandbox/
    ├── sandbox-manager.ts    # Main sandbox manager
    ├── sandbox-schemas.ts    # Zod schemas
    ├── sandbox-violation-store.ts
    ├── sandbox-utils.ts
    ├── http-proxy.ts         # HTTP/HTTPS proxy
    ├── socks-proxy.ts        # SOCKS5 proxy
    ├── linux-sandbox-utils.ts
    └── macos-sandbox-utils.ts
```

## Known Limitations

### Linux Proxy Bypass

Uses environment variables (`HTTP_PROXY`, `HTTPS_PROXY`, `ALL_PROXY`):

* Works for most applications
* May be ignored by programs that don't respect these vars
* Those programs won't be able to connect to internet

### Linux Violation Monitoring

* No built-in violation reporting (unlike macOS)
* Must manually use `strace` to trace violations

```bash
strace -f srt <command> 2>&1 | grep EPERM
```

### Mandatory Deny on Linux

* Only blocks files that **already exist**
* Cannot block creation of new files in protected patterns
* macOS uses globs which block both existing and new

## References

* [Bubblewrap GitHub](https://github.com/containers/bubblewrap)
* [Anthropic Engineering Blog - Claude Code Sandboxing](https://www.anthropic.com/engineering/claude-code-sandboxing)
