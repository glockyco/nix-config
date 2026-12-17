# Mac Tern remote host

Tern on Korolev and on the personal desktop can show and run the Mac's Tern sessions in their own window, with the Mac's Files pane. The Mac runs Tern's remote service for this. Windows can't serve its sessions to other computers in Tern 0.9.54, so this works only toward the Mac. Agents keep using `ssh macbook-pro-batch 'tern ...'`, because Tern's script commands can't address a remote host.

[tailscale.nix](../../modules/roles/darwin/desktop/tailscale.nix) owns the service. It starts as a launchd agent when you sign in to the Mac and listens on UDP 8376 at the Mac's tailnet IPv4 address only, without Stencil's relay. It accepts only the keys in `/var/lib/tern-remote/authorized_keys/glockyco`. These keys grant no SSH access. The service logs to `~/Library/Logs/tern-remote.log`.

## Connect from Korolev or the desktop

Pin the Mac's host key once, in a Tern pane on that machine:

```sh
tern remote trust macbook-pro SHA256:GpQQXb3yuSoUMF3dJ/SMyocf76Rp1STUnoBiAvmhTCk
tern remote doctor glockyco@macbook-pro
```

`doctor` ends with `ok auth` when the key is accepted. Then open the Mac's sessions with **Switch host…** or **New session on host…** in Tern's command palette.

Korolev offers its `korolev-windows` key and the desktop its `id_ed25519` key. Run `tern remote doctor` in a Tern session, not over SSH, because a program started over SSH can see different keys.

## Add or revoke a device

Each device's public key is one line in `ternKeys` in tailscale.nix. Add or remove a line, merge it and activate the Mac. `tern remote doctor glockyco@macbook-pro` on a device lists the keys it offers.

A phone needs the Tailscale app on the same tailnet, because the service doesn't use the relay. The Tern app shows no public key, so take it from a pairing:

1. Stop the managed service with `launchctl bootout gui/$(id -u)/org.nixos.tern-remote`.
1. Choose **Connect from mobile…** in Tern on the Mac and scan the code with the phone. Tern installs its own service, which saves the phone's key in `~/.ssh/authorized_keys`. Until step 3 it also listens on every interface and through Stencil's relay.
1. Copy that line into `ternKeys`. Then stop Tern's service with `launchctl bootout user/$(id -u)/so.stencil.tern.remote`, delete `~/Library/LaunchAgents/so.stencil.tern.remote.plist`, `~/Library/LaunchAgents/so.stencil.tern.remote-login.plist` and `~/.ssh/authorized_keys`, and activate the Mac.
1. Activation reloads the agent only when its plist changed, so start it again with `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/org.nixos.tern-remote.plist`.

Pairing while the managed service runs doesn't work: the service refuses to write to its root-owned key file, and Tern's own service fails because UDP 8376 is taken. Don't use **Add remote host…** or `tern remote setup` for the Mac either, for the same reasons.

## Troubleshoot

On the Mac, run:

```sh
tern remote doctor --host --authorized-keys /var/lib/tern-remote/authorized_keys/glockyco
```

After Tailscale enrollment changes the Mac's tailnet address, restart the agent with `launchctl kickstart -k gui/$(id -u)/org.nixos.tern-remote`. The host key lives in `~/Library/Application Support/Tern/host_key_v2`. If it is lost, the service creates a new one, and every device has to pin the new fingerprint.
