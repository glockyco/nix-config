# Tasks

## 1. Git configuration

- [x] 1.1 Append `[include] path = ~/.config/git/local.gitconfig` to `home/dot_gitconfig.tmpl` after every other section. Verify in `windows/tests/chezmoi-core.ps1`, run through `pwsh -NoProfile -File .\windows\dev\ci.ps1`: without the file the existing identity cases hold, and a fixture local file with an `includeIf` for a remote on a test host and a credential helper for that host sets the email in such a clone, leaves the other cases unchanged and replaces the helper only for that host.

## 2. Rollout

- [x] 2.1 Run the README's Windows checks and the engine's dry run, then `chezmoi apply` on Korolev from the branch. Verify that `git config --global --get-all include.path` ends with the local file and that `chezmoi managed` does not list it.

## Workflow follow-up

- Archive the change after the pull request is merged and 2.1 passes.
