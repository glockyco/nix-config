# Spec Delta

## MODIFIED Requirements

### Requirement: Private age credentials remain host-local

Managed credentials SHALL use private whole-file age sources and private destination permissions. Each decrypting host SHALL hold its own age identity, which never leaves it. The Mac SHALL receive every credential, and Korolev only the two Fastmail tokens. Decryption SHALL keep plaintext out of repository, store, output and other hosts, and its at-rest trade-off SHALL be documented. Retirement SHALL transfer no credentials or identities.

#### Scenario: Convert existing credentials

- **WHEN** the Mac migrates Fastmail and Cloudflare DNS/Workers credentials
- **THEN** only ciphertext enters tracked source and the existing identity decrypts replacements before old ciphertext retires

#### Scenario: Apply credentials and verify consumers

- **WHEN** the Mac applies encrypted source
- **THEN** destination files have mode 0600 in a private directory
- **AND** Fastmail and opt-in direnv helpers use new paths without printing values

#### Scenario: Apply on Korolev

- **WHEN** Korolev applies with its own identity
- **THEN** `~/.config/credentials/fastmail-token` and `~/.config/credentials/fastmail-draft-token` hold the tokens
- **AND** no Cloudflare token, Mac identity or WSL authentication file is copied

#### Scenario: Apply on another platform

- **WHEN** native Windows applies without an enrolled identity of its own
- **THEN** Mac credential sources are excluded
- **AND** no Mac token, private age identity or WSL authentication file is copied

### Requirement: Mail server configuration

Chezmoi SHALL deliver `~/.config/omp-mail/config.json` on the Mac and Korolev with the service address patterns that the personal plugin's `mail` server leaves out of searches by default, and the Fastmail addresses that private drafts may come from. The file SHALL hold no credential.

#### Scenario: Search on either host

- **WHEN** an agent searches private mail on the Mac or Korolev
- **THEN** mail to the sign-up account and to Masked Email addresses is left out by default

#### Scenario: Draft a new private mail

- **WHEN** an agent drafts a new mail in Fastmail on the Mac or Korolev
- **THEN** the draft comes from the first configured Fastmail address
