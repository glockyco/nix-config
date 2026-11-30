# Proposal

## Why

The personal plugin's `mail` server reads private mail from Fastmail with the read-only token in `~/.config/credentials/fastmail-token`. Chezmoi delivers that token only on the Mac, so agents on Korolev can't reach private mail. Delivering this one credential to Korolev was approved on 2026-11-30, with a key of Korolev's own. The server also needs a small configuration file on every host that runs it.

## What Changes

- Korolev gets an age identity of its own, generated on Korolev, and `age` through the Windows workstation applications.
- The Fastmail token's ciphertext is encrypted to the Mac's and Korolev's recipients. The Cloudflare tokens stay encrypted to the Mac only.
- Chezmoi on Windows decrypts and delivers only the Fastmail token. The other credentials stay excluded.
- Chezmoi delivers `~/.config/omp-mail/config.json` on the Mac and Korolev, with the patterns of service addresses whose mail the server leaves out of searches by default.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `user-configuration`: the host-local credentials requirement allows Korolev's own identity for the Fastmail token, and chezmoi delivers the mail server's configuration.

## Impact

- `home/.chezmoidata/credentials.toml`, `home/.chezmoi.toml.tmpl`, `home/.chezmoiignore`, the Fastmail ciphertext, `windows/workstation.json`, `checks/chezmoi-render-check.py`, `checks/secret-encryption-check.nix`, the README's credentials section and a new `home/dot_config/omp-mail/config.json`.
- Korolev's identity stays on Korolev. Plaintext and identities never enter the repository.
