# Filesystem Read Protection (denyRead)

## What This Demonstrates

How `denyRead` protects specific paths from being read by sandboxed processes.

**IMPORTANT LIMITATION**: This is a **deny-only** pattern, meaning:

* By default, ALL reads are ALLOWED everywhere
* You must explicitly list EVERY sensitive path to protect it
* If you miss a path, it CAN be read

## Expected Behavior

This demo creates a hypothetical sensitive directory with fake secrets, then:

* Reading `/etc/hostname` should SUCCEED (not in denyRead)
* Reading `/tmp/srt-demo-secrets.hypothetical/` should FAIL (in denyRead)

## Key Concepts

* Filesystem read uses a **deny-only** pattern (not allow-only like writes)
* Empty `denyRead` = full read access to entire filesystem
* You must list ALL sensitive paths individually
* This is a **security limitation** - there's no "deny all except X" option

## Security Warning

The deny-only pattern means you must know ALL paths that need protection.
If you're sandboxing untrusted code, consider:

1. Listing ALL known sensitive paths (`~/.ssh`, `~/.gnupg`, `~/.aws`, etc.)
2. Using additional isolation (containers, VMs) for truly untrusted code
3. Running in a minimal environment with few sensitive files
