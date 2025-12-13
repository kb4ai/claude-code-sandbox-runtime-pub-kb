# Filesystem Write Permissions

## What This Demonstrates

How `allowWrite` controls which directories the sandboxed process can write to.

By default, all writes are DENIED. You must explicitly allow directories.

## Expected Behavior

* Write to `/tmp` should SUCCEED (it's in allowWrite)
* Write outside allowed directories should FAIL

## Key Concepts

* Filesystem write uses an **allow-only** pattern
* Empty `allowWrite` = no write access anywhere
* Add directories to `allowWrite` to permit writes
* `denyWrite` creates exceptions within allowed paths
* Common patterns: `.` (current dir), `/tmp`, specific project folders
