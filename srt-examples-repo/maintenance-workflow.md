# Maintaining Sandbox Runtime on Arch Linux

## Key Difference from Claude Code

Unlike Claude Code (which auto-updates and has `/doctor` command), the sandbox-runtime requires **manual updates** via npm.

## Update Workflow

### Check Current Version

```bash
# Local installed version
npm list -g @anthropic-ai/sandbox-runtime

# Latest available on npm
npm view @anthropic-ai/sandbox-runtime version
```

### Update to Latest

```bash
npm update -g @anthropic-ai/sandbox-runtime
```

### Force Reinstall (if issues)

```bash
npm uninstall -g @anthropic-ai/sandbox-runtime
npm install -g @anthropic-ai/sandbox-runtime
```

## Automation Options

### Simple Update Check Script

Save to `~/.local/bin/check-sandbox-runtime-update`:

```bash
#!/bin/bash
# Check for sandbox-runtime updates

CURRENT=$(npm list -g @anthropic-ai/sandbox-runtime 2>/dev/null | grep sandbox-runtime | sed 's/.*@//')
LATEST=$(npm view @anthropic-ai/sandbox-runtime version 2>/dev/null)

if [[ -z "$CURRENT" ]]; then
    echo "sandbox-runtime not installed"
    exit 1
fi

if [[ "$CURRENT" != "$LATEST" ]]; then
    echo "sandbox-runtime update available: $CURRENT -> $LATEST"
    echo "Run: npm update -g @anthropic-ai/sandbox-runtime"
    exit 0
else
    echo "sandbox-runtime is up to date: $CURRENT"
fi
```

Make executable:

```bash
chmod +x ~/.local/bin/check-sandbox-runtime-update
```

### Systemd Timer (Optional)

Create `~/.config/systemd/user/sandbox-runtime-check.service`:

```ini
[Unit]
Description=Check for sandbox-runtime updates

[Service]
Type=oneshot
ExecStart=%h/.local/bin/check-sandbox-runtime-update
```

Create `~/.config/systemd/user/sandbox-runtime-check.timer`:

```ini
[Unit]
Description=Weekly sandbox-runtime update check

[Timer]
OnCalendar=weekly
Persistent=true

[Install]
WantedBy=timers.target
```

Enable:

```bash
systemctl --user enable --now sandbox-runtime-check.timer
```

## System Dependency Updates

Keep system dependencies updated via normal pacman workflow:

```bash
sudo pacman -Syu bubblewrap socat ripgrep
```

## Troubleshooting

### Verify Dependencies

```bash
pacman -Q bubblewrap socat ripgrep
```

### Check bwrap Functionality

```bash
bwrap --version
bwrap --ro-bind / / /bin/echo "bwrap works"
```

### Debug Mode

```bash
srt --debug "your-command"
```

### Trace Violations (Linux)

```bash
strace -f srt <command> 2>&1 | grep EPERM
```
