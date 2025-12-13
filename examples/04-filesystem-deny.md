# Filesystem Read Protection

## What This Demonstrates

How `denyRead` protects sensitive files from being read by sandboxed processes.

By default, all reads are ALLOWED. Use `denyRead` to block specific paths.

## Expected Behavior

* Reading `/etc/hostname` should SUCCEED (not in denyRead)
* Reading `~/.ssh/*` should FAIL (blocked by denyRead)

## Key Concepts

* Filesystem read uses a **deny-only** pattern
* Empty `denyRead` = full read access
* Add sensitive paths to `denyRead` to protect them
* Common protections: `~/.ssh`, `~/.gnupg`, `~/.aws`, `.env` files
