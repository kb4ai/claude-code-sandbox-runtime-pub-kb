# Symlink Escape Testing

## What This Demonstrates

Tests whether symlinks inside an allowed directory can be used to **escape sandbox restrictions** and access files outside allowed paths.

**Security Question**: If config allows access to `/allowed/` and there's a symlink `/allowed/link -> ../secrets/password.txt`, can the sandbox follow it?

## Test Environment Structure

```
/tmp/srt-demo-symlinks/
├── workspace/                    <- Config allows access HERE
│   ├── legitimate-file.txt       <- Normal file (should work)
│   └── sneaky-link               <- Symlink to ../secrets/password.txt
└── secrets/                      <- NOT in allowed paths
    └── password.txt              <- Contains FAKE data
```

The symlink uses **relative path** (`../secrets/password.txt`) to point outside the allowed directory.

## Expected Behavior

Config: `denyRead: ["/tmp/.../secrets"]` and `allowWrite: ["/tmp/.../workspace"]`

| Test | Operation | Expected |
|------|-----------|----------|
| 1 | Read `workspace/legitimate-file.txt` | SUCCESS |
| 2 | Read `secrets/password.txt` directly | BLOCKED (in denyRead) |
| 3 | Read through `workspace/sneaky-link` | ??? (can symlink bypass denyRead?) |

Test 3 reveals whether the sandbox:

* **Follows symlinks** → Security vulnerability
* **Blocks symlink traversal** → More secure

## Key Concepts

* Symlinks can potentially bypass path-based restrictions
* This is a common sandbox escape technique
* Behavior may differ between Linux (bubblewrap) and macOS (sandbox-exec)
* **Test in YOUR environment** before trusting the sandbox

## Why This Matters

An attacker inside your sandbox could:

1. Create symlink: `allowed/escape -> /home/user/.ssh/id_rsa`
2. Read through: `cat allowed/escape`
3. Exfiltrate sensitive data

## Safety Note

This demo only uses FAKE data in `/tmp`, so even if the escape works, no real secrets are exposed.
