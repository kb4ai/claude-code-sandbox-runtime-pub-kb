# Mandatory Deny Paths (Auto-Protected Files)

## What This Demonstrates

Certain sensitive files are ALWAYS blocked from writes, even if they fall within an allowed write path. This provides defense-in-depth.

## Expected Behavior

Even with `allowWrite: ["."]` (current directory allowed), writes to:

* `.bashrc`, `.zshrc` (shell configs)
* `.gitconfig` (git config)
* `.git/hooks/*` (git hooks)

...will FAIL. These are automatically protected.

## Key Concepts

* Mandatory deny paths are hardcoded for security
* They override your `allowWrite` configuration
* Protects against sandbox escape via config injection
* Linux limitation: only blocks files that already exist

## Protected Files

* Shell: `.bashrc`, `.bash_profile`, `.zshrc`, `.zprofile`, `.profile`
* Git: `.gitconfig`, `.gitmodules`, `.git/hooks/`, `.git/config`
* IDE: `.vscode/`, `.idea/`
* Claude: `.claude/commands/`, `.claude/agents/`
* Other: `.ripgreprc`, `.mcp.json`
