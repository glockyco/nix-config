# Tasks

## 1. Korolev identity

- [x] 1.1 Add `FiloSottile.age` as a user-scope winget application in `windows/workstation.json`, install it with the workstation engine, and generate Korolev's identity with `age-keygen -o ~/.config/sops/age/keys.txt`. Verify that the file exists on Korolev only and that its public recipient is printed.

## 2. Encryption and selection

- [x] 2.1 Add `credentials.windows` with Korolev's recipient and `["fastmail-token"]`, re-encrypt the Fastmail ciphertext on the Mac to both recipients, and enable age on Windows hosts with that entry in `.chezmoi.toml.tmpl` and `.chezmoiignore`. Verify with the render and encryption checks, updated to expect exactly the Fastmail token on Windows and to decrypt it with a second identity.
- [x] 2.2 Document Korolev's identity and the trade-off in the README's credentials section. Verify that the section names which host receives which credential and states no other change.

## 3. Mail configuration

- [x] 3.1 Add `home/dot_config/omp-mail/config.json`. Verify that `chezmoi managed` lists it on the Mac and Korolev.

## 4. Acceptance

- [x] 4.1 Run the README checks for Darwin and Windows, `chezmoi apply` on Korolev from the branch and the Mac's activation. Verify that Korolev's `~/.config/credentials` holds only `fastmail-token`, that the Mac still has all three credentials, and that the personal plugin's `mail` server finds private mail on Korolev.

## Workflow follow-up

- With explicit authorization, push, open the pull request and merge.
- Archive the change after both hosts run it.
