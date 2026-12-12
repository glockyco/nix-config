# Proposal

## Why

Korolev can reach SCCH GitLab but has no GitLab CLI. Install `glab` there so agents can work with merge requests, pipelines, job logs and issues without relying on the browser for every operation.

## What Changes

- Deliver `glab` on Korolev as a user-scope archive and expose it on PATH.
- Leave authentication to the desktop user and leave Git's existing credential helper unchanged.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `windows-workstation-layer`: Require a native GitLab CLI on Korolev.

## Impact

The Windows workstation declaration and its role validation change. macOS, Git credentials and approval rules do not change.
