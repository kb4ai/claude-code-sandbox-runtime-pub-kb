# Mandatory Deny Paths (Auto-Protected Files)

## What This Demonstrates

Certain sensitive files are ALWAYS blocked from writes, even if they fall within an allowed write path. This provides defense-in-depth against sandbox escape attacks.

## How This Demo Works (Safe Testing)

Instead of testing on real user files, this demo:

1. Creates a temp git repo in `/tmp`
2. Allows writes to that directory
3. Tests that `.git/config` is STILL protected (mandatory deny)
4. Cleans up afterward

This is safe because no real user files are touched.

## Expected Behavior

* Normal file write to `/tmp/srt-demo-mandatory-test/normal.txt` → SUCCEEDS
* Write to `/tmp/srt-demo-mandatory-test/.git/config` → BLOCKED (auto-protected)

## Key Concepts

* Mandatory deny paths are hardcoded for security
* They override your `allowWrite` configuration
* Protects against sandbox escape via config injection
* **Linux limitation**: only blocks files that already exist

## Protected Paths

* **Shell configs**: `.bashrc`, `.bash_profile`, `.zshrc`, `.zprofile`, `.profile`
* **Git**: `.gitconfig`, `.gitmodules`, `.git/hooks/`, `.git/config`
* **IDE**: `.vscode/`, `.idea/`
* **Claude**: `.claude/commands/`, `.claude/agents/`
* **Other**: `.ripgreprc`, `.mcp.json`

## Why This Matters

These paths are protected because they can be used for privilege escalation:

* `.bashrc` - execute code when user opens shell
* `.git/hooks/` - execute code on git operations
* `.vscode/tasks.json` - execute code when opening project
