# Design

## Context

Korolev's workstation engine already installs GitHub CLI from an upstream archive, verifies its executable version and adds the executable directory to the user PATH.

## Decisions

Use the existing archive resource rather than a separate installer. GitLab's [v1.138.0 Windows amd64 ZIP](https://gitlab.com/gitlab-org/cli/-/releases/v1.138.0/downloads/glab_1.138.0_windows_amd64.zip) contains `bin/glab.exe` at its root. The downloaded ZIP matched the [published SHA-256](https://gitlab.com/gitlab-org/cli/-/releases/v1.138.0/downloads/checksums.txt). Use the `gitlab-cli` role so workstation validation rejects a missing declaration.

Sign-in is separate from application delivery. `glab` owns its credentials. Keep the existing Git credential helper and do not write authentication settings or tokens from the workstation engine.

## Migration Plan

Use the Windows runbook's desktop dry run and apply from the PR branch. Verify the executable in a fresh interactive Tern shell, which loads the saved user PATH. Reverting the declaration does not uninstall the archive. To remove it, delete the GitLab CLI install directory and its user PATH entry.
