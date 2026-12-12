# Tasks

## 1. Bootstrap and lookup

- [x] 1.1 Publish a verified native tool generation through its manifest. Verify the fresh install with a real Windows handle held on a staged descendant and verify a failed replacement leaves the selected manifest unchanged.
- [x] 1.2 Preserve the archive cache, hook and formatting behavior. Run the native bootstrap fixture and real native smoke on Windows.

## 2. Acceptance

- [x] 2.1 Validate this change with `openspec validate publish-native-tools-without-renaming --strict` and pass the required GitHub checks.
- [x] 2.2 Record the Korolev engine dry run and `chezmoi apply` from the PR branch.

## Verification

- The native bootstrap fixture and real native smoke passed in a scratch clone on Korolev and in [Windows CI](https://github.com/glockyco/nix-config/actions/runs/48977337633/job/150642437971).
- [Repository CI](https://github.com/glockyco/nix-config/actions/runs/48977337633) passed against `cd84bac`. Strict OpenSpec validation passed locally.
- On Korolev at `cd84bac`, `pwsh -NoProfile -File windows/workstation.ps1 -DryRun` reported no drift before and after `chezmoi apply`. All three commands exited zero.
