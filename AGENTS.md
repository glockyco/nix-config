# Repository guidance

The [README](README.md) covers hosts, checks, activation, updates and recovery. The guides in [docs/operations](docs/operations/) cover each host and recurring procedure. Read declarations for configuration facts.

## Changes

Plan work in the conversation or in the vault item. Record lasting decisions where they apply: in the declaration, in a nearby comment or in the relevant operations guide.

## Boundaries

- Nix owns packages and host configuration on macOS, never OMP. Tern installs and updates OMP on macOS and Windows, and the plugin manager installs its plugins. Do not add wrappers, launcher flags, patched sources or activation steps that install, update or reconfigure OMP.
- Chezmoi owns user files from `home/`. Read shared TOML facts through the typed host registry in Nix and directly in templates, and never duplicate them. The system switch precedes the user apply. Never run chezmoi as root or let it manage application runtime data.
- Keep project SDKs, builds and domain skills in their own repositories. Add a workstation language-server override only after a representative project proves it necessary.
- Put reusable Darwin setup helpers in `packages/`. Call the installed helper from chezmoi and test the packaged program against fixtures.
- Do not run Windows resources from Nix activation. The Windows engine runs unelevated, although an installer it starts may ask for Administrator credentials. Request an interactive run of the Administrator scripts `windows/apply-*.ps1` instead of running them unattended.
- Run the README checks and the [Windows engine dry run](docs/operations/korolev-windows.md#what-owns-what) without asking. Get approval before running a live `chezmoi apply`, activating a Mac configuration, or publishing the DNS zone with `dnscontrol push`.
- Korolev's OpenSSH server listens only on tailnet addresses and accepts only keys. Keep local Administrator and Mac recovery access while changing networking.
- Do not install Nix inside CrossOver bottles. Activation may install CrossOver and create an empty bottle, but must not sign in to Steam, update games, install loaders, deploy mods, launch games or delete bottle data.
- The borrowed Air is temporary and must not become a builder, storage, authentication or release dependency. [Issue #17](https://github.com/glockyco/nix-config/issues/17) tracks its removal.

## Before merging

Run the README checks for every platform a change touches. Before merging Windows changes, run the engine dry run and, after approval, `chezmoi apply` on Korolev from the PR branch. Run Windows host checks and approved applies in Korolev's desktop session through `skill://tern`, because user settings such as animation effects differ under plain SSH. An OMP or plugin change needs a fresh session in Tern. Keep previous generations until the checks pass. Keep dependency updates on the existing automation and Nix dependency updates review-only. The personal plugin's user jobs are declared in the host layers, so do not add a competing scheduler.

Approval of a plan or merge does not authorize workstation activation or a direct edit to the live tailnet policy.

## Activating the Mac

Once activation is approved, run it yourself and leave credential prompts to the person. Run the commands that may ask for credentials in a Tern pane below your own, so the person sees and answers the prompt. On the Mac, run `tern split "$TERN_PANE" down --keep-open -- zsh -lc 'cd ~/.config/nix-darwin && git pull --ff-only && darwin-switch'`. From another host, replace `zsh -lc` with `ssh -t macbook-pro`. The Mac refuses SSH from itself. `@focused` would put the pane wherever the person is looking. Tell the person that the pane waits for their input, wait with `tern wait <block> --until exit`, read the pane with `tern capture`, and close it. Never pipe the switch's output, because the prompt would echo the password into the transcript.
