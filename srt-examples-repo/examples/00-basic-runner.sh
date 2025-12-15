#!/bin/bash
# 00-basic: Basic sandbox execution demo
set -x  # Show all commands executed

echo "=== Demo: Basic srt usage ==="

# Simple command in sandbox
srt echo "Hello from sandbox!"

# Show current working directory
srt pwd

# Show date/time
srt date

echo "=== Demo complete ==="
