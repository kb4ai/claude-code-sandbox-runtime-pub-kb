# Network Access Control

## What This Demonstrates

How `allowedDomains` controls which network destinations the sandboxed process can reach.

This example shows **both success and failure** cases:

* Request to allowed domain → SUCCESS
* Request to non-allowed domain → BLOCKED

## Expected Behavior

Config: `allowedDomains: ["example.com"]`

| Test | Domain | Expected Result |
|------|--------|-----------------|
| 1 | `example.com` | SUCCESS (in allowedDomains) |
| 2 | `httpbin.org` | BLOCKED (not in allowedDomains) |

## Key Concepts

* Network uses an **allow-only** pattern
* Empty `allowedDomains` = no network access at all (see example 01)
* Add specific domains to grant access
* Wildcards supported: `*.github.com` matches any subdomain
* `deniedDomains` takes precedence (checked first)

## Security Best Practice

**Bad** (too permissive):
```json
{ "allowedDomains": ["*"] }
```

**Good** (specific):
```json
{ "allowedDomains": ["api.github.com", "pypi.org"] }
```

Only allow domains you actually need (principle of least privilege).
