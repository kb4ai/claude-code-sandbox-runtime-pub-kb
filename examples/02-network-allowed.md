# Network Allowed for Specific Domains

## What This Demonstrates

How to allow network access to specific domains using `allowedDomains` in the config.

This shows the proper way to grant controlled network access.

## Expected Behavior

* Request to `example.com` should SUCCEED (it's in allowedDomains)
* The curl command should return HTML content

## Key Concepts

* Add domains to `allowedDomains` array to allow access
* Wildcards supported: `*.github.com` matches any subdomain
* `deniedDomains` is checked first and takes precedence
* Only allow domains you actually need (principle of least privilege)
