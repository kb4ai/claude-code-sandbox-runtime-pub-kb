# Installing Anthropic Sandbox Runtime on Arch Linux

## Overview

The Anthropic Sandbox Runtime (`srt`) is a lightweight sandboxing tool for enforcing filesystem and network restrictions on arbitrary processes at the OS level, without requiring a container. It's developed as a research preview for [Claude Code](https://www.claude.com/product/claude-code).

**Status**: Beta Research Preview (as of December 2025)

## Package Availability

### Official Repositories

* No official Arch Linux package exists in the main repos
* No AUR package exists for `@anthropic-ai/sandbox-runtime`

### Related AUR Packages

* `claude-code` (v2.0.55+) - The main Claude Code CLI
* `claude-code-router` - Request routing tool
* `claude-code-acp` - ACP client integration

## Installation Method

### 1. Install System Dependencies

```bash
# Required dependencies
sudo pacman -S bubblewrap socat ripgrep

# Optional (only needed for non-x64/arm64 architectures)
sudo pacman -S gcc libseccomp
```

### 2. Install via npm

```bash
npm install -g @anthropic-ai/sandbox-runtime
```

**Current version**: 0.0.17 (as of December 2025)

## Verification

```bash
# Verify installation
which srt
srt --version

# Test basic functionality
srt "echo hello"
```

## References

* [GitHub Repository](https://github.com/anthropic-experimental/sandbox-runtime)
* [Claude Code Sandboxing Blog Post](https://www.anthropic.com/engineering/claude-code-sandboxing)
* [Claude Code Setup Docs](https://docs.anthropic.com/en/docs/claude-code/setup)
