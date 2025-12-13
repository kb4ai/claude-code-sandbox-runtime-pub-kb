# Read Protection Limitation (Deny-Only Pattern)

## What This Demonstrates

**CRITICAL SECURITY LIMITATION**: The `denyRead` option uses a deny-only pattern.

This means:

* You CANNOT say "deny all reads except /tmp"
* You MUST list EVERY sensitive path individually
* Any path NOT in `denyRead` CAN be read

## The Problem

If you're sandboxing untrusted code and forget to list a sensitive path, that code CAN read it.

Example sensitive paths you might forget:

* `~/.ssh/` - SSH keys
* `~/.gnupg/` - GPG keys
* `~/.aws/` - AWS credentials
* `~/.config/` - App configs with tokens
* `~/.netrc` - FTP/HTTP credentials
* `~/.bash_history` - Command history
* `~/.docker/config.json` - Docker registry auth
* `~/.*rc` files - Shell configs with secrets
* `.env` files in projects

## Expected Behavior

This demo shows that a "forgotten" sensitive file CAN be read when not listed in `denyRead`.

## Key Takeaway

**denyRead is NOT a security boundary for untrusted code.**

For truly untrusted code, use:

1. Containers (Docker, Podman)
2. Virtual machines
3. Separate user accounts
4. Dedicated minimal environments

The sandbox is best for semi-trusted code where you want defense-in-depth, not complete isolation.
