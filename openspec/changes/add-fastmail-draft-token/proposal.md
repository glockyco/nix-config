# Proposal

## Why

The personal plugin's `mail` server is gaining Fastmail drafts. They need a second Fastmail token that may write mail but has no permission to send it, delivered to the Mac and Korolev like the read-only token, and the addresses that private drafts may come from.

## What Changes

- A new encrypted credential `fastmail-draft-token`, decryptable on the Mac and on Korolev.
- `~/.config/omp-mail/config.json` names the Fastmail addresses for drafts, `fastmailAddresses`, the first being the sender of a new private mail.
- The credential checks and the README name both Fastmail tokens on Korolev.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `user-configuration`: Korolev receives both Fastmail tokens, and the mail server configuration names the draft addresses.

## Impact

- `home/.chezmoidata/credentials.toml`, `home/dot_config/private_credentials/encrypted_private_fastmail-draft-token.age`, `home/dot_config/omp-mail/config.json`.
- `checks/chezmoi-render-check.py`, `checks/secret-encryption-check.nix`, `windows/tests/chezmoi-core.ps1`, `README.md`.
