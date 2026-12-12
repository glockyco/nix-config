# Tasks

## 1. Store maintenance

- [x] 1.1 Declare the 30-day retention in the shared maintenance policy and a root launch daemon that runs `nix profile wipe-history` on the system profile weekly. Verify with `nix eval` that the Mac's `launchd.daemons.prune-system-generations` holds that command, the Sunday 03:15 interval and the log path.
- [x] 1.2 Set `auto-optimise-store` from `storeOptimisation` in Determinate's custom settings. Verify with `nix eval` that the Mac's custom settings set it to true.
- [x] 1.3 Replace the module comment that rules out store optimisation with the reasons for the daemon and the setting, and add the retention and the log path to the README's recovery section. Verify that `nix fmt -- --fail-on-change` passes and that the README names the same retention and log path as the module.

## 2. Live acceptance

- [x] 2.1 Run the README's macOS checks and verify that each passes.
- [x] 2.2 Merge after CI passes. Run `darwin-switch` on the Mac and verify that `nix config show auto-optimise-store` prints `true` and that `launchctl print system/org.nixos.prune-system-generations` shows the Sunday 03:15 interval.
- [x] 2.3 Start the daemon once with `launchctl kickstart system/org.nixos.prune-system-generations`. Verify that it exits 0 and that the current and previous system generations remain.

## Workflow follow-up

- With explicit authorization, push and open the pull request.
- Archive the change after 2.3 passes.
