# Design

## Context

Tern 0.9.54's `tern remote serve` fronts the user's Tern session daemon. A login needs the client's SSH public key in the authorization file and an allow rule. In user mode (`--user`) the built-in rule lets any key in the file log in as the serving user. The client offers, in order, its Tern device key, its ssh-agent keys, the `IdentityFile`s that `ssh_config` names for the host, then `~/.ssh/id_ed25519`, `id_ecdsa` and `id_rsa`.

A throwaway run on the Mac established the flags this design relies on:

- `--listen` needs an IP literal. `macbook-pro.tail8768af.ts.net:18376` failed with "invalid socket address syntax", and `100.88.17.38:18376` worked.
- With `--relay none --authorized-keys FILE`, Tern in the desktop's signed-in session logged in with the desktop's `id_ed25519` key (`SHA256:dHDqTWZ/vcoOJlFn4GDp3dlFprvgzPkYf316UrtLxgY`). The desktop has no Tern device key and no agent keys, so that file key is what it offers.
- `tern remote doctor --host --authorized-keys` accepted the root-owned, mode 0444 file `/var/lib/tailnet-sshd/authorized_keys/glockyco` and reported Korolev's key as allowed to act as `glockyco`.

Tern's own setup (`tern remote setup`, **Allow connections from your devices**) writes `~/.ssh/authorized_keys`, its own LaunchAgent and a crontab entry, and enables the relay. None of these is declared.

## Goals / Non-Goals

**Goals:**

- Korolev's and the desktop's Tern windows can open the Mac's sessions over the tailnet.
- Adding or revoking a device is a one-line change to the declaration.

**Non-Goals:**

- Serving Korolev's or the desktop's sessions. Tern 0.9.54 can't serve from Windows.
- Agent automation. Tern's script commands can't address a remote host, so agents keep using `ssh HOST 'tern ...'`.
- Access from outside the tailnet. A phone needs Tailscale to connect.

## Decisions

### Run as a launchd user agent at sign-in

`launchd.user.agents.tern-remote` runs the service in the signed-in user's session, beside the Tern daemon it fronts, so sessions it starts can read the login keychain as the Mac's own Tern sessions do. It starts at sign-in, with `RunAtLoad` and `KeepAlive`.

Alternatives: a LaunchDaemon with `UserName` would start before sign-in, but programs started from it can't read the login keychain, so `gh` and Git over HTTPS would fail there. Tern's own installer leaves an undeclared plist and crontab entry.

### Resolve the tailnet address at start

A start script reads the address with `tailscale ip -4` and runs `tern remote serve --user --listen ADDR:8376 --relay none --authorized-keys FILE`. If Tailscale has no address yet, the script exits non-zero and launchd retries after its throttle interval. It never falls back to another address.

Alternative: hard-coding `100.88.17.38` would break silently after Tailscale enrollment changes, and the repository names tailnet endpoints, not addresses.

### Separate Tern authorization file

Activation installs `/var/lib/tern-remote/authorized_keys/glockyco` as a root-owned, mode 0444 file, the way it installs the SSH server's file. The file lists `korolev-windows` and `desktop`. The Korolev key is declared once and used in both files, so revoking Korolev's SSH access doesn't silently leave its Tern access behind, or the reverse, without an edit to that line.

Alternative: pointing Tern at the SSH server's file would grant every Tern device SSH access too. The desktop doesn't need SSH access to the Mac.

### No access file, no relay

The built-in user-mode rule is the policy that's needed: any listed key logs in as `glockyco`, never as root. Without the relay, the Mac's service accepts UDP only on its tailnet address, which matches the SSH server's boundary.

## Risks / Trade-offs

- \[Tern's own **Allow connections from your devices** or **Connect from mobile…** would install a second service on UDP 8376.\] The operations guide says not to use them on the Mac and describes how to add a device instead.
- [A Tern update could rename or drop a flag.] The agent's log at `~/Library/Logs/tern-remote.log` shows the error, and `tern remote doctor --host` reports the service down.
- [If the tailnet address changes while the service runs, it keeps the old address.] The operations guide says to restart the agent after re-enrolling, as the Korolev guide does for its SSH server.
- [Only IPv4.] Every fleet device has a tailnet IPv4 address.
- \[The desktop's `id_ed25519` key may also be used elsewhere.\] Listing its public key grants only Tern access to the Mac.

## Migration Plan

Activate the Mac. Record the fingerprint that `tern remote host-key --user` prints in the operations guide. Pin it on the desktop and on Korolev with `tern remote trust macbook-pro SHA256:...`. Rollback: revert the commit and activate. The host key in `~/Library/Application Support/Tern` stays, so pins stay valid if the service is turned on again.

## Open Questions

- How Tern's iPhone app shows its own public key, so it can be declared without pairing. This changes only the steps for adding a phone, not the service.
