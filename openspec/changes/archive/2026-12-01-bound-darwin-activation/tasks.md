## 1. Implementation and checks

- [x] 1.1 Skip a redundant launchd write and bound a necessary write. Check the rendered Darwin activation for matching, missing or different saved values and a failed write.
- [x] 1.2 Move Unity's optional environment to Darwin `.zshenv` and check that all zsh modes load it once when present.

## 2. Live acceptance

- [x] 2.1 Merge after CI passes. Run `darwin-switch` on the Mac and verify it exits successfully, `/run/current-system` changes and both managed shell files are clean.
