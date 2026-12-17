# Proposal

## Why

Korolev and the personal desktop can reach the Mac only through a plain SSH terminal, which ends when the connection drops and has no Files pane. Tern's remote service lets a Tern window on those machines show and drive the Mac's Tern sessions directly. Tern 0.9.54 can't serve sessions from Windows, so the Mac is the only possible host.

## What Changes

- The Mac runs Tern's remote service (`tern remote serve --user`) as the signed-in user, listening on UDP 8376 on its tailnet IPv4 address only, with Stencil's relay disabled.
- The service accepts only keys from a root-owned authorization file that Nix declares, separate from the SSH server's file: Korolev's existing `korolev-windows` key and the personal desktop's `id_ed25519` key. A key on that list grants Tern access only, not SSH access.
- Another device, such as an iPhone running Tern's mobile app on the tailnet, gets access by adding its key to the same declaration.
- An operations guide tells you how to connect from Korolev and the desktop, how to pin the Mac's Tern host key and how to add or revoke a device. The README's Network section links it.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `fleet-tailnet`: adds a requirement for Tern remote access to the Darwin host, with its own listening, key and relay boundaries.

## Impact

- `modules/roles/darwin/desktop/tailscale.nix`: a launchd user agent, its start script and the Tern authorization file.
- `docs/operations/mac-tern-remote.md` (new) and `README.md`.
- Korolev and the desktop: each pins the Mac's Tern host key once with `tern remote trust`. No Windows configuration changes.
- Activating the Mac requires approval.
