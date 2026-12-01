# Spec Delta

## ADDED Requirements

### Requirement: Coordinated application advancement

Automation SHALL open one review-only pull request that advances the Mac Plannotator input and lock, Windows installer pin and OMP extension pin to the same stable release. It SHALL wait at least three days after the official release and matching extension publication and for a Mac vendor revision with that version. Ordinary Nix lock updates SHALL NOT advance the selected Plannotator source or application version.

#### Scenario: An eligible release is available

- **WHEN** a newer stable release and its extension have aged and a matching Mac vendor revision and official Windows asset exist
- **THEN** a single pull request changes the Mac input and its lock, the Windows installer and the OMP extension together
- **AND** the updater neither merges the pull request nor installs the release

#### Scenario: A release is too new or incomplete

- **WHEN** the age limit has not elapsed or a matching pin cannot be resolved
- **THEN** the updater does not open a partial pull request or move any of the pins

#### Scenario: Routine complete lock update

- **WHEN** the central updater runs the routine complete lock update
- **THEN** Plannotator's selected source and version remain unchanged while other eligible inputs can advance
- **AND** build dependencies or a vendor recipe may rebuild the same application version

## MODIFIED Requirements

### Requirement: Shared unmodified vendor package

Both hosts SHALL use unmodified vendor Plannotator with explicit native provenance. The Mac SHALL use a commit-pinned vendor Nix package with its own transitive inputs. Windows SHALL use the official native release. Both SHALL select the same release version without sharing a Nix package or requiring a downstream recipe or patch.

#### Scenario: Evaluate the final host compositions

- **WHEN** each host resolves its annotation executable
- **THEN** the Mac selects its unmodified `plannotator-packages` output and Windows its accepted official native release
- **AND** both selections resolve to the release version in the coordinated pull request
- **AND** other tool selections remain unchanged

### Requirement: Verified Plannotator advancement

Plannotator updates SHALL preserve both hosts' native gates. Maintenance SHALL NOT introduce automatic activation, custom CI caching, a mutable source checkout, a second Windows installer or a Linux fallback. Documentation SHALL explain how to apply the reviewed selections, verify both commands after merge and distinguish pins from guaranteed build reuse.

#### Scenario: Verify the final stock selection

- **WHEN** a coordinated Plannotator pull request is reviewed
- **THEN** evidence shows that all three pins select one release and the native selections retain their provenance
- **AND** the applicable native checks and Mac build plan and system build gates pass

#### Scenario: Verify the merged release

- **WHEN** the coordinated update merges and its pinned CLI and extension are installed on both hosts
- **THEN** `/plannotator-annotate` and `/plannotator-last` pass in a fresh OMP session on each host

## REMOVED Requirements

### Requirement: On-demand application advancement

**Reason**: The Mac, Windows and extension pins now advance through one automated review.
**Migration**: Use the coordinated application advancement requirement. The routine Nix lock update still cannot advance the selected Plannotator source.
