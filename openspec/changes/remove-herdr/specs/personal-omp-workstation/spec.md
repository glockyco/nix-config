## MODIFIED Requirements

### Requirement: Tern terminal delivery

Tern SHALL remain the primary interactive OMP terminal on Mac and native Windows Korolev. The Mac SHALL retain its manual self-updating bundle, CLI PATH and Dock pin. The Mac SHALL NOT declare Herdr or Ghostty. Korolev SHALL retain C3's native Tern/OMP ownership without a Linux session dependency.

#### Scenario: Activate the Mac terminal cutover

- **WHEN** reviewed Mac configuration activates after upstream OMP/plugin verification
- **THEN** Tern remains primary with its Dock entry and declared CLI path
- **AND** neither Herdr nor Ghostty is installed or pinned

#### Scenario: Start native Korolev work

- **WHEN** the owner starts a new interactive project session in Tern on Korolev
- **THEN** it runs native Windows OMP against the stable native checkout
- **AND** it requires no NixOS distribution or Linux terminal pane
