# Tasks

## 1. Credential

- [x] 1.1 Add `fastmail-draft-token` to both credential lists in `credentials.toml` and commit its ciphertext for the Mac and Korolev recipients, and verify that the encryption and render checks and `windows/tests/chezmoi-core.ps1` expect both Fastmail tokens on Korolev
- [x] 1.2 Name both Fastmail tokens in the README's credential paragraph, and verify it reads correctly

## 2. Mail configuration

- [x] 2.1 Add `fastmailAddresses` to `home/dot_config/omp-mail/config.json` with the address for new private mail first, and verify the file still holds no credential

## 3. Verification

- [x] 3.1 Run `chezmoi apply` on Korolev from the branch and confirm `~/.config/credentials/fastmail-draft-token` exists with private permissions and the mail config carries the addresses, and run the native Windows chezmoi check
- [ ] 3.2 After merge, run `chezmoi apply` on the Mac and confirm the same file

## Workflow follow-up

- Archive the change after both hosts verify.
