# Tasks

## 1. Bootstrap and lookup

- [ ] 1.1 Publish a verified native tool generation through its manifest. Verify the fresh install with a real Windows handle held on a staged descendant and verify a failed replacement leaves the selected manifest unchanged.
- [ ] 1.2 Preserve the archive cache, hook and formatting behavior. Run the native bootstrap fixture and real native smoke on Windows.

## 2. Acceptance

- [ ] 2.1 Validate this change with `openspec validate publish-native-tools-without-renaming --strict` and pass the required GitHub checks.
- [ ] 2.2 Record the Korolev engine dry run and `chezmoi apply` from the PR branch.
