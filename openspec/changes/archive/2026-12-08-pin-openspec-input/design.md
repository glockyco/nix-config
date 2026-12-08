## Decisions

Pin a second `llm-agents` input at a fixed revision, as `plannotator-packages` does, rather than packaging OpenSpec in this repository or depending on the omp-agent-setup flake. omp-agent-setup keeps its flake interface only for the remaining `lib.openspecCheck` consumers and plans to retire it, and this repository's contract already excludes a personal plugin dependency from the flake. A second copy of the npm packaging would duplicate the plugin's hash-locked package. The pinned input keeps the vendor's own transitive inputs, so the build matches the binary cache.

`nix flake update` keeps a revision written into an input URL, so the weekly update cannot change the selection. Advancing OpenSpec means choosing an `llm-agents` revision that provides the release used by the omp-agent-setup workflow, and moving it with the Windows pin and the workflow reference in one pull request. The existing agent-tools check still requires the Mac and Windows versions to match.

Renovate would otherwise propose a newer workflow reference alone. That pull request would run a newer CLI in CI than the hosts use, so disable that one dependency and leave the other GitHub Actions updates to Renovate.

## Verification

Evaluate the Mac's `openspec` before and after the change, then run `nix flake update` in a scratch copy and evaluate it again. The version and the derivation must stay the same.
