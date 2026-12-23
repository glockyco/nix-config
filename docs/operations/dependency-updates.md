# Updates

| What                              | How it updates                                                                                       |
| --------------------------------- | ---------------------------------------------------------------------------------------------------- |
| Nix inputs                        | [Dependency automation](https://github.com/glockyco/dependency-automation) opens a PR every Saturday |
| GitHub Actions                    | Renovate PRs                                                                                         |
| Markdown Oxide and Roslyn         | By hand in their package declarations, see [pinned artifacts](#pinned-artifacts)                     |
| Plannotator                       | One coordinated [dependency update PR](#plannotator)                                                 |
| OpenSpec                          | By hand, see [OpenSpec](#openspec)                                                                   |
| OMP and the personal plugin       | Their own commands, see the [README](../../README.md#omp)                                            |
| Windows applications and TeX Live | See [Korolev Windows](korolev-windows.md#change-or-update-something)                                 |
| The personal desktop's OpenSSH    | By hand, see [Personal desktop](desktop.md#openssh-server-updates)                                   |

No updater merges or activates anything. The dependency automation repository owns manual dispatch, run inspection and App key rotation. This repository holds no App credential. Do not add a second Nix updater or enable Renovate's Nix manager.

## Pinned artifacts

[Markdown Oxide](../../packages/markdown-oxide/package.nix) and [Roslyn](../../packages/roslyn-language-server/package.nix) are pinned release assets. Change the version, the platform asset and the hash together, and never accept changed bytes under an existing hash. If the personal plugin starts selecting a different language server, release the plugin and change the [user package list](../../modules/shared/user-packages.nix) together, without keeping the old server as a fallback.

## OpenSpec

One OpenSpec release serves the Mac, Korolev and CI. Routine updates leave it alone: the Mac takes the exact locked OpenSpec package from the dedicated `openspec-packages` input in [flake.nix](../../flake.nix), and Renovate skips the Windows pin and the reusable workflow reference. To advance it, change these together in one pull request:

1. Release [omp-agent-setup](https://github.com/glockyco/omp-agent-setup/blob/main/README.md#coordinate-an-openspec-update) with the new CLI.
1. Point the [CI workflow reference](../../.github/workflows/check.yml) and the dedicated `openspec-packages` input at the same reviewed full commit. Update only that flake input.
1. Set the version in the Windows [npm manifest](../../windows/npm/package.json) and [consumer declaration](../../windows/workstation.json), then refresh the npm lock as [Korolev Windows](korolev-windows.md#change-or-update-something) describes.

The `openspecPins` check fails if the Mac and Windows versions differ. Run strict active and archived validation with the new CLI. Compare the candidate and active Mac closures before activation; investigate unrelated changes before switching. Run the Korolev dry run and approved apply from its desktop session. Repositories whose pre-push hook compares the host CLI with a pinned version, such as [obsidian-workbench](https://github.com/glockyco/obsidian-workbench/blob/main/scripts/validate-openspec.sh), move their pin and workflow reference with the host rollout.

The personal Windows desktop is not managed by the Korolev declaration. To stage the same CLI for OMP there without changing another application, use the portable [native Node archive and digest](../../windows/dev/dependencies.lock.json), the released OpenSpec npm tarball verified against the npm lock's package integrity, and omp-agent-setup's vendored OpenSpec lock from that reviewed commit. Install with `npm ci --omit=dev --ignore-scripts` in a versioned per-user directory. Verify the exact Node and CLI paths and the two validation modes before selecting that version in a fresh Tern/OMP session. Do not run `openspec init` or change the Codex setup, the system Node, or persistent PATH as part of this staging.

## Plannotator

The central updater proposes one Plannotator release for the Mac package, Windows installer and OMP extension once all three are available and the release has aged. Routine lock updates do not advance these pins.

1. Review the [Mac input and lock](../../flake.nix), the [Windows installer](korolev-windows.md#tern-omp-and-plannotator) and the [OMP extension command](../../README.md#omp) together. A pinned Mac input selects the vendor source and its transitive inputs, not guaranteed build reuse.
1. After merge, activate the Mac and run the pinned installer on Korolev. Run the exact extension install command on both hosts.
1. In a fresh OMP session in Tern on each host, run `/plannotator-annotate <path>` on a disposable document and `/plannotator-last` on a response. Check that each review opens and its feedback returns to the session. Record the results with the update PR.
1. If a check fails, revert all three pins with the lock, restore the previous native installations and reinstall the previous exact extension. Do not edit the installed plugin cache.

## After an update

- `omp --version` shows the expected version, and `omp plugin list` shows each plugin of [omp.toml](../../home/.chezmoidata/omp.toml) once, in user scope.
- After an OMP, plugin or Plannotator change, start a fresh session in a disposable repository. The personal policy applies, the `/personal:opsx-*` commands are listed and a `personal_commit` preview leaves the repository unchanged.
- After a language-server change, open a representative project at its root and check diagnostics, definition, references and rename. Roslyn loads projects in the background, so judge its results after loading finishes.
