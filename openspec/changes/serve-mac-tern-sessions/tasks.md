# Tasks

## 1. Declare the service

- [x] 1.1 In `modules/roles/darwin/desktop/tailscale.nix`, declare the Korolev and desktop public keys once, install `/var/lib/tern-remote/authorized_keys/glockyco` (root-owned, mode 0444) from the Tern key list during activation, and keep the SSH server's file listing only Korolev. Verify with `nix build .#darwinConfigurations.macbook-pro.system` and by reading both rendered key files in the build result.
- [x] 1.2 Add the start script and `launchd.user.agents.tern-remote` (`RunAtLoad`, `KeepAlive`, a throttle interval, stderr to `~/Library/Logs/tern-remote.log`). The script resolves the address with `tailscale ip -4`, exits non-zero without one and runs `tern remote serve --user --listen ADDR:8376 --relay none --authorized-keys FILE`. Verify by reading the rendered plist and script in the build result.

## 2. Document access

- [x] 2.1 Write `docs/operations/mac-tern-remote.md`: what the service offers, connecting from Korolev and the desktop, pinning the host key, adding or revoking a device such as a phone, not using Tern's own remote setup on the Mac, and restarting after re-enrollment. Link it from the README's Network section. Verify that every link resolves.

## 3. Checks

- [x] 3.1 Run the README's macOS checks and confirm each passes.

## 4. Activate and verify (needs approval)

- [ ] 4.1 After approval, activate the Mac. Verify with `tern remote doctor --host --authorized-keys /var/lib/tern-remote/authorized_keys/glockyco` and `lsof -nP -iUDP:8376` that the service listens only on the tailnet address, then record the host key fingerprint in the operations guide.
- [ ] 4.2 In a Tern session on the desktop, pin the host key and run `tern remote doctor glockyco@macbook-pro`. Verify that `auth` reports the desktop key accepted, and that `ssh` from the desktop to the Mac is still refused.
- [ ] 4.3 While Korolev is on the VPN or office network, pin the host key in a Tern session on Korolev and run the same doctor check. Verify that `auth` reports `korolev-windows` accepted.

## Workflow follow-up

- Archive the change after the checks pass and the pull request is merged.
