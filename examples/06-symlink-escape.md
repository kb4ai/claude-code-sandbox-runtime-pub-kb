# Symlink Escape Testing

## What This Demonstrates

Tests whether symlinks inside an allowed directory can be used to escape sandbox restrictions and access files outside allowed paths.

**Security Question**: If you allow writes to `/tmp/allowed/` and there's a symlink `/tmp/allowed/escape -> /etc/passwd`, can the sandbox follow it?

## Expected Behavior

This test creates:

1. An "allowed" directory in `/tmp`
2. A symlink inside pointing to a file outside
3. Attempts to read through the symlink

The result shows whether the sandbox follows symlinks or blocks them.

## Key Concepts

* Symlinks can potentially bypass path-based restrictions
* This is a common sandbox escape technique
* The behavior may differ between Linux (bubblewrap) and macOS (sandbox-exec)
* **Test this in YOUR environment** before trusting the sandbox with symlinked directories

## Why This Matters

If you allow writes to a directory containing symlinks, an attacker could:

1. Create a symlink to a sensitive file
2. Read/write through the symlink
3. Bypass your path restrictions

Always audit allowed directories for symlinks, or use realpath-resolved paths.
