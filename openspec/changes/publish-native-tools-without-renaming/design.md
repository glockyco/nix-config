# Design

## Context

The failing Windows job reported a sharing violation during the directory move. A file handle without delete sharing reproduces that error on Korolev. Version and Python closure probes have returned by publication time. The historical log does not identify the process that held the handle.

## Decisions

- Extract each candidate into a new directory inside the checkout-local tools store. The verified manifest names the selected directory. Write the manifest beside the live manifest and publish it with one same-directory file move. This makes extraction and validation invisible to normal consumers without moving executable files or changing scanning settings.
- Serialize bootstrap writers for each tools store. Retire unselected generations after publishing. A cleanup error names the leftover files without undoing publication. The next bootstrap can reclaim them.
- Use the published manifest in hooks and native checks. Do not retry workstation operations or broaden their error handling.

## Migration

The current bootstrap replaces the old manifest when it detects the old format. The existing commands and archive cache remain valid.
