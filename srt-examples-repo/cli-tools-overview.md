# CLI Tools Overview

## The `srt` Command

When you install `@anthropic-ai/sandbox-runtime`, you get the `srt` (Sandbox Runtime) command:

```bash
npm install -g @anthropic-ai/sandbox-runtime
```

This installs:

* `/path/to/npm-global/bin/srt` → symlink to `dist/cli.js`

## Other `srt-*` Commands (Unrelated)

If you also have `srt-*` commands like:

* `srt-ffplay`
* `srt-file-transmit`
* `srt-live-transmit`
* `srt-tunnel`

These are from a **completely different package** - the [SRT (Secure Reliable Transport)](https://github.com/Haivision/srt) protocol library. This is a video/audio streaming protocol, unrelated to Anthropic's sandbox runtime.

On Arch Linux, these come from the `srt` package:

```bash
pacman -Qo /usr/bin/srt-file-transmit
# /usr/bin/srt-file-transmit is owned by srt 1.5.4-1
```

## `srt` Command Reference

### Basic Usage

```bash
srt <command...>
```

Runs the specified command inside a sandbox with filesystem and network restrictions.

### Options

| Option | Description |
|--------|-------------|
| `-d, --debug` | Enable debug logging (shows proxy setup, config loading, etc.) |
| `-s, --settings <path>` | Path to config file (default: `~/.srt-settings.json`) |
| `-V, --version` | Show version number |
| `-h, --help` | Show help |

### Examples

```bash
# Run curl in sandbox (network restricted by config)
srt curl https://github.com

# Run with debug logging
srt --debug curl https://api.github.com

# Use custom config file
srt --settings /path/to/my-settings.json npm install

# Run a shell script
srt "./build.sh"

# Run multiple commands
srt "npm install && npm test"
```

### What Happens When You Run `srt`

1. **Load config** from `~/.srt-settings.json` (or `--settings` path)
2. **Validate config** against Zod schema
3. **Start proxy servers** (HTTP and SOCKS5) on localhost
4. **On Linux**: Initialize network bridge via Unix sockets + socat
5. **Wrap command** with platform-specific sandbox:
   - Linux: `bubblewrap` (bwrap) with seccomp filters
   - macOS: `sandbox-exec` with Seatbelt profile
6. **Execute sandboxed command** with stdio inherited
7. **Clean up** on exit (kill proxies, remove sockets)

### Exit Codes

* `0` - Command succeeded
* Non-zero - Command failed (exit code passed through from sandboxed command)

### Environment Variables

| Variable | Description |
|----------|-------------|
| `DEBUG=true` | Enable debug logging (same as `--debug`) |
| `HTTP_PROXY` | Set automatically inside sandbox (Linux) |
| `HTTPS_PROXY` | Set automatically inside sandbox (Linux) |
| `ALL_PROXY` | Set to SOCKS5 proxy for non-HTTP traffic |

### Config File Location

Default: `~/.srt-settings.json`

If file doesn't exist, uses minimal default config:

```json
{
  "network": {
    "allowedDomains": [],
    "deniedDomains": []
  },
  "filesystem": {
    "denyRead": [],
    "allowWrite": [],
    "denyWrite": []
  }
}
```

This means: **no network access, no write access** (maximally restrictive).

## Quick Troubleshooting

### Command: "No such file or directory"

Ensure dependencies are installed:

```bash
# Arch Linux
sudo pacman -S bubblewrap socat ripgrep

# Debian/Ubuntu
sudo apt install bubblewrap socat ripgrep
```

### Network requests blocked

Check your `~/.srt-settings.json`:

```bash
cat ~/.srt-settings.json | jq .network.allowedDomains
```

Add needed domains:

```json
{
  "network": {
    "allowedDomains": ["github.com", "*.github.com"]
  }
}
```

### Write operations fail

Check allowed write paths:

```bash
cat ~/.srt-settings.json | jq .filesystem.allowWrite
```

Add needed paths:

```json
{
  "filesystem": {
    "allowWrite": [".", "/tmp"]
  }
}
```

### Debug mode

Use `--debug` to see what's happening:

```bash
srt --debug curl https://example.com
```

This shows:

* Config loading
* Proxy port assignments
* Network restriction rules
* Full sandboxed command

---
*See also: [configuration.md](configuration.md), [usage-examples.md](usage-examples.md)*
