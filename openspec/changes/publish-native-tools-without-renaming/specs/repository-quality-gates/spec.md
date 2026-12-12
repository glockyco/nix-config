## ADDED Requirements

### Requirement: Publish verified native tools without moving executables

Native developer bootstrap SHALL verify a complete installation before making it available to native tool consumers. Publication SHALL NOT require moving the directory containing the extracted tools. A failed replacement SHALL leave the previously published installation selected.

#### Scenario: An extracted tool remains open

- **WHEN** another process holds a verified executable open without delete sharing during publication
- **THEN** bootstrap publishes the verified installation without retrying or requiring a scan exclusion
- **AND** subsequent tool lookup resolves that installation

#### Scenario: Replacement tools fail validation

- **WHEN** an archive fails verification or a replacement tool fails its version check
- **THEN** bootstrap reports the failure and does not publish the replacement
- **AND** consumers cannot resolve files from the failed installation
