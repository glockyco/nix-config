# Tasks

## 1. Declare the app

- [x] 1.1 Add `codex-app` with a rationale to the MacBook Pro inventory in `home/.chezmoidata/hosts.toml`. Verify that the evaluated casks include it once and that the record requests neither Dock placement nor login startup.
- [x] 1.2 Run the README's macOS checks and confirm the MacBook Pro system builds.

## 2. Activate and verify

- [ ] 2.1 After approval, run `darwin-switch` and confirm `brew list --cask --versions codex-app` reports the installed version.
- [ ] 2.2 Launch `/Applications/Codex.app` and verify its window opens without completing account setup. Confirm a fresh login shell cannot resolve `codex`.
