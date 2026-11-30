# Design

## Context

Credentials are age-encrypted chezmoi sources under `home/dot_config/private_credentials/`, decrypted with chezmoi's built-in age and the identity named in `credentials.toml`. `.chezmoiignore` excludes `.config/credentials` on every host but the desktop Mac, and the render check fails if a Windows render selects them. Korolev is SCCH's domain-joined computer.

## Decisions

### Korolev's own identity

Korolev generates its identity with `age-keygen` at `~/.config/sops/age/keys.txt`, the path `credentials.toml` already names, and only its public recipient enters the repository. Copying the Mac's identity would let Korolev decrypt the Cloudflare tokens too. `age` comes from winget (`FiloSottile.age`) as a user-scope application in `windows/workstation.json`, because chezmoi's built-in age can't generate keys.

### Recipients per credential

`credentials.toml` keeps the Mac's `recipient` and gains a `windows` table with Korolev's recipient and the credentials Windows receives:

```toml
[credentials.windows]
recipient = "age1..."
names = ["fastmail-token"]
```

The Fastmail ciphertext is re-encrypted on the Mac to both recipients. Chezmoi decrypts with whichever identity the host holds, so it needs no recipient list for decryption. The Mac's `recipient` stays the one chezmoi uses for `chezmoi add --encrypt`.

### Windows selection

`.chezmoi.toml.tmpl` enables age on Windows too when the host has a `windows` credentials entry. `.chezmoiignore` on such a Windows host excludes every credential except the names in `credentials.windows.names`. The render check changes from "Windows selects no credentials" to "Windows selects exactly the Fastmail token", and the encryption check decrypts the Fastmail ciphertext with a second test identity.

### Mail configuration

`home/dot_config/omp-mail/config.json` is a static file:

```json
{ "serviceAddresses": ["wowmuch1@gmail.com", "*.*[0-9]@fastmail.*"] }
```

The Fastmail token path and the SCCH backend need no entry, because the server's defaults match.

## Risks / Trade-offs

- [The token's plaintext sits on a managed work computer] → It can only read mail, the identity stays on Korolev, and revoking the token in Fastmail ends access. The README names this trade-off.
- [Korolev's identity is lost] → Generate a new one and re-encrypt on the Mac. Nothing else depends on it.
