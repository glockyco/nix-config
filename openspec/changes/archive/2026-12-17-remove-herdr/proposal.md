## Why

Tern replaced Herdr as the terminal for OMP sessions. On 7 October the owner kept Herdr as a secondary tool on the Mac, but its server log was last written on 21 October, Korolev never had it, and Ghostty, the other secondary tool, left on 30 November. Herdr's OMP extension still loads in every Mac session. On 13 December the owner decided to remove Herdr.

## What Changes

- Remove the `herdr` package from the Mac's user packages and from the overlay.
- Remove the `llm-agents` flake input, which only supplied Herdr. Plannotator and OpenSpec keep their own pinned inputs from the same repository.
- The Mac no longer retains Herdr as a secondary tool.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `personal-omp-workstation`: the Mac keeps Tern as its only terminal for OMP and no longer retains Herdr.
- `user-configuration`: the Mac no longer retains Herdr or its settings.

## Impact

`modules/shared/user-packages.nix`, `flake-modules/packages.nix`, `flake.nix` and `flake.lock`. The package leaves the Mac at the next approved activation. Herdr's OMP extension in `~/.omp/agent/extensions` and its settings folder `~/.config/herdr` are runtime data outside Nix and chezmoi, so they are removed by hand on the Mac. Korolev and the Windows engine don't change.
