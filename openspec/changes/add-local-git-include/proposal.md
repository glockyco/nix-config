# Proposal

## Why

Korolev now also works in a partner's repositories on the partner's own Git server. Those commits need the partner account's name and email, and the server needs its own credential helper, because Git Credential Manager has no sign-in for it and every fetch after the first clone stops at a username prompt. This repository is public, and the partner must not be named in it, so the managed Git configuration cannot carry the partner's host, name or email.

## What Changes

- The managed global Git configuration includes `~/.config/git/local.gitconfig` as its last entry. Git ignores the include when the file is absent.
- chezmoi neither creates nor manages that file. A host keeps settings there that must stay out of this repository, such as an identity and a credential helper for one server, and they override the managed settings.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `windows-workstation-layer`: the managed Git configuration ends with an include of an unmanaged host-local file.

## Impact

- `home/dot_gitconfig.tmpl` and `windows/tests/chezmoi-core.ps1` change. The include renders on every platform, so the Mac gains it too, with no file behind it.
- Korolev needs a `chezmoi apply`, then the host-local file is written by hand.
