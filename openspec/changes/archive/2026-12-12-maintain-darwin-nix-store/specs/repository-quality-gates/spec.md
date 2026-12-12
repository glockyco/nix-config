## MODIFIED Requirements

### Requirement: Nix policy uses supported platform interfaces

The Mac SHALL retain its pinned registry and disabled legacy channels, use Determinate automatic garbage collection as its only collector and enable auto-optimise-store. A weekly root job SHALL delete system generations older than 30 days except the current one and the one current 30 days earlier. No native Windows Nix daemon, Linux weekly GC/optimisation timers or retired remote-builder trust SHALL be declared. Generic Nix CI SHALL retain its explicitly selected implementation/cache behavior.

#### Scenario: Evaluate each native adapter

- **WHEN** the Mac evaluates Nix settings and native Windows setup is inspected
- **THEN** the Mac retains its registry/channel policy, Determinate automatic GC and auto-optimise-store
- **AND** the Mac declares one weekly root job that deletes old system generations and no other garbage collection job
- **AND** Windows declares no Nix/WSL maintenance service
- **AND** the Mac no longer trusts a non-root SSH user solely for importing retired Korolev builder paths

#### Scenario: Weekly generation pruning

- **WHEN** the weekly job runs while the system profile holds generations from 40 days ago, 35 days ago and today, with today's current
- **THEN** the job deletes the generation from 40 days ago
- **AND** it keeps the generation from 35 days ago, which was current 30 days earlier, and the current generation
- **AND** it collects no garbage itself
