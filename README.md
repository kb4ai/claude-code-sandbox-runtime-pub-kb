# Anthropic Sandbox Runtime Knowledge Base

Documentation for [Anthropic Sandbox Runtime](https://github.com/anthropic-experimental/sandbox-runtime) (`srt`) - a containerized environment for safely executing commands, used by Claude Code on **Linux** and **macOS**.

## Contents

### Getting Started

* [installation-arch-linux.md](installation-arch-linux.md) - Installation guide for Arch Linux
* [cli-tools-overview.md](cli-tools-overview.md) - The `srt` command and how it differs from unrelated `srt-*` tools
* [hello-world.md](hello-world.md) - Quick tests to verify your sandbox is working
* **Interactive Demo**: Run `./srt-demo` for hands-on examples (see below)

### Usage

* [usage-examples.md](usage-examples.md) - Practical examples: CLI, configs, MCP sandboxing, testing
* [configuration.md](configuration.md) - Configuration options and example configs
* [library-api.md](library-api.md) - TypeScript/JavaScript API reference for programmatic usage

### Technical Details

* [architecture.md](architecture.md) - How the sandbox works internally (bubblewrap, proxies, seccomp)
* [security-considerations.md](security-considerations.md) - Security model, limitations, and best practices

### Maintenance

* [maintenance-workflow.md](maintenance-workflow.md) - How to keep sandbox-runtime updated

## Quick Reference

### Install

```bash
sudo pacman -S bubblewrap socat ripgrep
npm install -g @anthropic-ai/sandbox-runtime
```

### Update

```bash
npm update -g @anthropic-ai/sandbox-runtime
```

### Check Version

```bash
npm view @anthropic-ai/sandbox-runtime version   # latest
npm list -g @anthropic-ai/sandbox-runtime        # installed
```

### Configure

Create `~/.srt-settings.json` or run `/sandbox` in Claude Code.

## Interactive Demo

Run `./srt-demo` for hands-on examples demonstrating sandbox features:

```bash
./srt-demo              # Run all examples interactively
./srt-demo --all        # Run all without prompts
./srt-demo --list       # List available examples
./srt-demo 00-basic     # Run specific example
```

Examples included:

| # | Example | Demonstrates |
|---|---------|--------------|
| 00 | basic | Simple command execution in sandbox |
| 01 | network-blocked | Default: all network blocked |
| 02 | network-allowed | Allowing specific domains |
| 03 | filesystem-write | Write permissions (allowWrite) |
| 04 | filesystem-deny | Read protection (denyRead) |
| 05 | mandatory-deny | Auto-protected files (.bashrc, etc) |
| 06 | symlink-escape | Symlink attack testing |
| 07 | read-limitation | Deny-only pattern security warning |

## Key Points

1. **No AUR package exists** - install via npm
2. **Manual updates required** - unlike Claude Code which auto-updates
3. **Requires system deps**: bubblewrap, socat, ripgrep
4. **Linux limitations**: no glob paths, no automatic violation monitoring

## References

* [GitHub: anthropic-experimental/sandbox-runtime](https://github.com/anthropic-experimental/sandbox-runtime)
* [Anthropic Blog: Claude Code Sandboxing](https://www.anthropic.com/engineering/claude-code-sandboxing)
* [Claude Code Docs: Sandboxing](https://docs.claude.com/en/docs/claude-code/sandboxing)
* [InfoQ: Anthropic Adds Sandboxing](https://www.infoq.com/news/2025/11/anthropic-claude-code-sandbox/)

---
*Created: 2025-12-02*
