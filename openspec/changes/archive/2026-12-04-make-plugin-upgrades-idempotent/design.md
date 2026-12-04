# Design

## Context

In OMP 19.4.3 a named upgrade is a reinstall. Untargeted upgrade preview reports OMP's version decision for individual scopes without changing the plugin cache.

## Decisions

- Record the declared user plugins whose registered sources match and whose refresh succeeded. Read one untargeted preview, then intersect its user-scope upgrades with that set. An unreadable listing or preview fails closed.
- Delegate version precedence to OMP rather than comparing versions separately in Bash and PowerShell. Use individual user-scope upgrades only for selected IDs because untargeted application ignores scope and can hide partial failure.
- Keep the existing login-session execution, deadlines and Windows retry policy. Log skipped source mismatches with recovery instructions without changing registrations.

## Risks

The text preview is the supported CLI output in the deployed OMP version. An unrecognized output format must fail before any named upgrade.
