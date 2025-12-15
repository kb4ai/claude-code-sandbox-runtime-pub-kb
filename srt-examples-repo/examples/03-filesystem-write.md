# Filesystem Write Permissions

## What This Demonstrates

How `allowWrite` controls which directories the sandboxed process can write to.

This example shows **both success and failure** cases:

* Write to allowed path → SUCCESS
* Write to forbidden path → BLOCKED

## Test Environment Structure

```
/tmp/srt-demo-write/
├── allowed/          <- allowWrite points HERE (restricted!)
└── forbidden/        <- NOT in allowWrite (should be blocked)
```

**Important**: We only allow `/tmp/srt-demo-write/allowed/`, NOT all of `/tmp`!

## Expected Behavior

| Test | Path | Expected Result |
|------|------|-----------------|
| 1 | `/tmp/srt-demo-write/allowed/test.txt` | SUCCESS |
| 2 | `/tmp/srt-demo-write/forbidden/test.txt` | BLOCKED |
| 3 | `/tmp/outside-test.txt` | BLOCKED |

## Key Concepts

* Filesystem write uses an **allow-only** pattern
* Empty `allowWrite` = no write access anywhere
* **Use specific subdirectories**, not broad paths like `/tmp`
* `denyWrite` creates exceptions within allowed paths

## Security Best Practice

**Bad** (too broad):
```json
{ "allowWrite": ["/tmp"] }
```

**Good** (specific):
```json
{ "allowWrite": ["/tmp/myapp-workspace"] }
```

Never allow writes to: `/tmp` (full), `/proc`, `/sys`, `/dev`, `/etc`
