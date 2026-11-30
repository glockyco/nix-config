## MODIFIED Requirements

### Requirement: Private age credentials remain host-local

Managed credentials SHALL use private whole-file age sources and private destination permissions. Each host that decrypts credentials SHALL hold its own age identity, which never leaves it. The Mac SHALL receive every credential. Korolev SHALL receive only the Fastmail token, encrypted also to Korolev's recipient. Conversion/decryption SHALL keep plaintext out of repository/store/output and other hosts, with its at-rest trade-off documented. Retirement SHALL transfer no credentials or identities.

#### Scenario: Convert existing credentials

- **WHEN** the Mac migrates Fastmail and Cloudflare DNS/Workers credentials
- **THEN** only ciphertext enters tracked source and the existing identity decrypts replacements before old ciphertext retires

#### Scenario: Apply credentials and verify consumers

- **WHEN** the Mac applies encrypted source
- **THEN** destination files have mode 0600 in a private directory
- **AND** Fastmail and opt-in direnv helpers use new paths without printing values

#### Scenario: Apply on Korolev

- **WHEN** Korolev applies with its own identity
- **THEN** `~/.config/credentials/fastmail-token` holds the token
- **AND** no Cloudflare token, Mac identity or WSL authentication file is copied

#### Scenario: Apply on Windows without an identity

#### Scenario: Apply on another platform

- **WHEN** native Windows applies without an enrolled identity of its own
- **THEN** Mac credential sources are excluded
- **AND** no Mac token, private age identity or WSL authentication file is copied

## ADDED Requirements

### Requirement: Mail server configuration

Chezmoi SHALL deliver `~/.config/omp-mail/config.json` on the Mac and Korolev with the service address patterns that the personal plugin's `mail` server leaves out of searches by default. The file SHALL hold no credential.

#### Scenario: Search on either host

- **WHEN** an agent searches private mail on the Mac or Korolev
- **THEN** mail to the sign-up account and to Masked Email addresses is left out by default
