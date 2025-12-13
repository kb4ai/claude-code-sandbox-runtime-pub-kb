# Network Blocked by Default

## What This Demonstrates

By default, `srt` blocks ALL network access. This is the secure-by-default behavior.

When no domains are allowed in the config, any network request will fail.

## Expected Behavior

The `curl` command should FAIL with a connection error because:

* No `~/.srt-settings.json` exists, or
* `allowedDomains` is empty in the config

This demonstrates that network isolation is working.

## Key Concepts

* Network uses an **allow-only** pattern
* Empty `allowedDomains` = no network access
* Even DNS resolution is blocked
* This protects against data exfiltration
