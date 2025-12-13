# Basic Sandbox Execution

## What This Demonstrates

The most basic use of `srt` - running simple commands inside the sandbox.

This shows that:

* Commands execute normally inside the sandbox
* Standard output works as expected
* The sandbox is transparent for basic operations

## Expected Behavior

You should see "Hello from sandbox!" printed, confirming the sandbox executed the command successfully.

## Key Concepts

* `srt` wraps any command with sandbox restrictions
* By default, uses config from `~/.srt-settings.json` (or minimal defaults if missing)
* Basic commands like `echo`, `pwd`, `date` work normally
