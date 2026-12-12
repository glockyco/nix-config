# Proposal

## Why

Native developer bootstrap can fail after extracting and validating all tools because Windows refuses to rename a directory with a descendant open without delete sharing. A CI rerun can pass without removing this race.

## What Changes

- Extract each installation into its final directory and publish it by replacing only its manifest after validation.
- Preserve the installed tool selection when a replacement fails validation.
- Exercise publication with an open descendant on Windows without changing workstation-engine failure handling.

## Capabilities

### Modified Capabilities

- `repository-quality-gates`: publish locked native tools without moving their executable tree.

## Impact

`windows/dev/bootstrap.ps1`, native tool resolution and the native bootstrap fixture change. Workstation provisioning and repository commands stay the same.
