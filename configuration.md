# Sandbox Runtime Configuration

## Configuration File Location

Default: `~/.srt-settings.json`

Custom location via CLI:

```bash
srt --settings /path/to/srt-settings.json <command>
```

## Configuration Schema

```json
{
  "network": {
    "allowedDomains": [],
    "deniedDomains": [],
    "allowUnixSockets": [],
    "allowLocalBinding": false
  },
  "filesystem": {
    "denyRead": [],
    "allowWrite": [],
    "denyWrite": []
  },
  "ignoreViolations": {},
  "enableWeakerNestedSandbox": false,
  "mandatoryDenySearchDepth": 3
}
```

## Permission Models

### Network (Allow-Only Pattern)

* **Default**: All network access DENIED
* Must explicitly allow domains
* Empty `allowedDomains` = no network access
* Wildcards supported: `*.github.com`

### Filesystem Read (Deny-Only Pattern)

* **Default**: All reads ALLOWED
* Add paths to `denyRead` to block
* Empty `denyRead` = full read access

### Filesystem Write (Allow-Only Pattern)

* **Default**: All writes DENIED
* Must explicitly allow paths via `allowWrite`
* `denyWrite` creates exceptions within allowed paths
* Empty `allowWrite` = no write access

## Mandatory Deny Paths (Auto-Protected)

These are **always blocked** regardless of configuration:

### Files

* `.bashrc`, `.bash_profile`, `.zshrc`, `.zprofile`, `.profile`
* `.gitconfig`, `.gitmodules`
* `.ripgreprc`, `.mcp.json`

### Directories

* `.vscode/`, `.idea/`
* `.claude/commands/`, `.claude/agents/`
* `.git/hooks/`, `.git/config`

## Example Configurations

### Development Workflow (GitHub + npm)

```json
{
  "network": {
    "allowedDomains": [
      "github.com",
      "*.github.com",
      "api.github.com",
      "lfs.github.com",
      "npmjs.org",
      "*.npmjs.org",
      "registry.npmjs.org"
    ],
    "deniedDomains": []
  },
  "filesystem": {
    "denyRead": ["~/.ssh", "~/.gnupg"],
    "allowWrite": [".", "/tmp"],
    "denyWrite": [".env", ".env.local", "secrets/"]
  }
}
```

### Minimal / Offline Development

```json
{
  "network": {
    "allowedDomains": [],
    "deniedDomains": []
  },
  "filesystem": {
    "denyRead": ["~/.ssh"],
    "allowWrite": ["."],
    "denyWrite": [".env"]
  }
}
```

### Docker Development

```json
{
  "network": {
    "allowedDomains": ["docker.io", "*.docker.io"],
    "deniedDomains": [],
    "allowUnixSockets": ["/var/run/docker.sock"]
  },
  "filesystem": {
    "denyRead": [],
    "allowWrite": [".", "/tmp"],
    "denyWrite": []
  }
}
```

**Warning**: Allowing `/var/run/docker.sock` effectively grants host access.

## Claude Code Integration

Run `/sandbox` in Claude Code to configure interactively.

## Path Syntax Notes

### Linux Limitations

* **No glob matching** on Linux - use literal paths only
* Paths can be absolute or relative to CWD
* `~` expands to home directory

### macOS (for reference)

* Supports git-style globs: `*`, `**`, `?`, `[abc]`
* Example: `src/**/*.ts`

## References

* [README Configuration Section](https://github.com/anthropic-experimental/sandbox-runtime#configuration)
* [Claude Code Sandboxing Docs](https://docs.claude.com/en/docs/claude-code/sandboxing)
