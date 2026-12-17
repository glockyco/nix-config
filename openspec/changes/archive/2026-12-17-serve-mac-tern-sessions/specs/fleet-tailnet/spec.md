## ADDED Requirements

### Requirement: Tern remote access to the Darwin host

The Darwin host SHALL serve its Tern sessions to declared source devices through Tern's remote service, running as the declared Mac user. It SHALL listen only on the Mac's tailnet IPv4 address, use no relay and accept only keys from a declared, regular root-owned file outside the Nix store. Tern and SSH authorization SHALL stay independent.

#### Scenario: Korolev opens the Mac's sessions

- **WHEN** Tern on Korolev connects to `glockyco@macbook-pro` after pinning the Mac's Tern host key
- **THEN** Korolev's declared key logs in as the declared Mac user
- **AND** Korolev's Tern window shows the Mac's Tern sessions

#### Scenario: The personal desktop opens the Mac's sessions

- **WHEN** Tern in the personal desktop's signed-in session connects to `glockyco@macbook-pro` after pinning the Mac's Tern host key
- **THEN** the desktop's declared key logs in as the declared Mac user
- **AND** the desktop's key still fails to authenticate to the Mac's SSH server

#### Scenario: An undeclared key connects

- **WHEN** a tailnet device offers only keys that the Tern authorization file does not list
- **THEN** the service refuses the login even though tailnet policy permits the network path

#### Scenario: Revoke a device

- **WHEN** a device's entry is removed from the declaration and the owner authorizes Darwin activation
- **THEN** that device's key fails to log in to the Tern service
- **AND** the other declared devices keep their access

#### Scenario: Tailnet-only listening without a relay

- **WHEN** the service runs
- **THEN** it listens on UDP 8376 at the Mac's tailnet IPv4 address only
- **AND** it registers with no relay
- **AND** failure to obtain the tailnet address leaves it stopped rather than listening on another address

#### Scenario: The Mac restarts

- **WHEN** the declared Mac user signs in after a restart
- **THEN** the service starts again with the same host key, so pinned clients connect without a new trust prompt
