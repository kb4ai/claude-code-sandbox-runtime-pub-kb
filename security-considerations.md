# Sandbox Runtime Security Considerations

## Security Model

The sandbox is designed with a **secure-by-default** philosophy:

* Processes start with minimal access
* You explicitly poke only the holes you need

## Limitations & Caveats

### Network Filtering

* Domain-based filtering only - does not inspect traffic content
* Allowing broad domains like `github.com` may allow data exfiltration
* [Domain fronting](https://en.wikipedia.org/wiki/Domain_fronting) bypass possible in some cases

### Unix Socket Risks

`allowUnixSockets` can inadvertently grant powerful access:

* `/var/run/docker.sock` effectively grants host system access
* Carefully consider any unix sockets allowed

### Filesystem Write Escalation

Overly broad write permissions can enable privilege escalation:

* Writes to directories in `$PATH`
* System configuration directories
* Shell config files (`.bashrc`, etc.)

These are auto-protected via mandatory deny paths, but caution still needed.

### Docker/Nested Sandbox Mode

`enableWeakerNestedSandbox: true`:

* Enables operation inside Docker without privileged namespaces
* **Considerably weakens security**
* Only use when additional isolation is otherwise enforced

### Linux-Specific Limitations

1. **No glob matching** for paths - literals only
2. **Mandatory deny only for existing files** - new files in protected patterns not blocked
3. **No automatic violation monitoring** - must use strace manually
4. **Proxy bypass possible** for apps ignoring environment variables

## Mandatory Deny Paths

These paths are **always blocked from writes** regardless of config:

### Shell Config

* `.bashrc`, `.bash_profile`
* `.zshrc`, `.zprofile`
* `.profile`

### Git Config

* `.gitconfig`, `.gitmodules`
* `.git/hooks/`, `.git/config`

### IDE/Editor

* `.vscode/`, `.idea/`

### Claude Config

* `.claude/commands/`, `.claude/agents/`

### Other

* `.ripgreprc`, `.mcp.json`

## Best Practices

1. **Minimize allowed domains** - only what's strictly needed
2. **Minimize allowed write paths** - prefer specific directories over `.`
3. **Always deny sensitive paths** - `~/.ssh`, `~/.gnupg`, `.env` files
4. **Avoid allowing docker socket** unless absolutely necessary
5. **Don't enable weaker nested sandbox** unless in containerized environment
6. **Regularly audit your configuration** against actual needs

## Debugging Security Issues

### Trace Denied Operations

```bash
strace -f srt <command> 2>&1 | grep EPERM
```

### Trace File Operations

```bash
strace -f -e trace=open,openat,stat,access srt <command> 2>&1 | grep EPERM
```

### Trace Network Operations

```bash
strace -f -e trace=network srt <command> 2>&1 | grep EPERM
```

## References

* [OWASP Sandboxing](https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html)
* [Bubblewrap Security](https://github.com/containers/bubblewrap#security)
* [Domain Fronting - Wikipedia](https://en.wikipedia.org/wiki/Domain_fronting)
