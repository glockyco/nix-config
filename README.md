# nix-config

Personal workstation configuration for an Apple Silicon MacBook Pro and Korolev, a Windows 11 work laptop. Nix configures the Mac, chezmoi manages user files on both, and a PowerShell 7 engine installs applications and settings on Windows. The flake also declares the [tailnet policy](lib/tailnet-policy.nix) and the [DNS zone](dns/dnsconfig.js). Review the machine-specific declarations before using this on another computer.

## Hosts

| Host          | Platform                | Configured by                                             | Guide                                                 |
| ------------- | ----------------------- | --------------------------------------------------------- | ----------------------------------------------------- |
| `macbook-pro` | macOS, `aarch64-darwin` | [nix-darwin](hosts/macbook-pro/default.nix) and chezmoi   | This README                                           |
| `korolev`     | Windows 11              | [PowerShell engine](windows/workstation.json) and chezmoi | [Korolev Windows](docs/operations/korolev-windows.md) |

Host facts live in `hosts/<name>/host.nix`, typed by [modules/fleet/host.nix](modules/fleet/host.nix). Each `hosts/<name>/default.nix` selects roles from `modules/roles/`. Change a machine value in its host declaration and role policy in its role module.

## What manages each part

| State                                                    | Managed by                                     |
| -------------------------------------------------------- | ---------------------------------------------- |
| macOS system, packages, language servers and services    | Nix (nix-darwin)                               |
| User files and app settings on every host                | chezmoi, from [home/](home/)                   |
| Windows applications and user settings                   | The PowerShell engine, which chezmoi runs      |
| OMP and its plugins                                      | Tern and OMP's plugin manager, see [OMP](#omp) |
| Credentials, sessions, browser profiles and project data | The applications themselves                    |

[Shared TOML facts](home/.chezmoidata/) feed both the Nix host declarations and the chezmoi templates. Chezmoi writes regular files. The Zed and Karabiner filters keep settings they do not declare.

The Mac's application inventory lives in [hosts.toml](home/.chezmoidata/hosts.toml). Its [typed fields](modules/fleet/host.nix) declare Homebrew casks, Mac App Store apps, existing bundles, Dock positions and login starts. App Store apps require signing in to the App Store before activation. macOS may refuse `mas install` for an app never obtained with that account. Obtain it in the App Store first, then rerun activation. Removing an App Store record does not uninstall the app.

## Develop

### macOS

`nix develop` enters the pinned environment and installs the commit hook. The hook formats staged files. `direnv allow` uses the same shell. Run the checks from the repository root, one Nix command at a time, because concurrent evaluations contend for the evaluation cache:

```sh
nix fmt -- --fail-on-change
nix flake check --print-build-logs
nix run .#check-darwin-build-plans
nix build .#darwinConfigurations.macbook-pro.system
```

`check-darwin-build-plans` evaluates every Mac output and rejects toolchains and language servers that would build from source instead of coming from the cache. It needs store access outside the check sandbox, so it runs as an app.

CI runs `check-darwin-build-plans` on Linux, so it evaluates the Mac configuration but doesn't build or test it. Run these checks on the Mac before you merge a change that affects it. When the Mac isn't available, run them on GitHub with `gh workflow run check.yml --ref <branch>`, which can fail because no macOS runner is free.

### Windows

From a checkout on Windows, install the pinned formatters, hook and test modules once, then run the checks:

```powershell
pwsh -NoProfile -File .\windows\dev\bootstrap.ps1 -IncludeTestDependencies
pwsh -NoProfile -File .\windows\dev\engine-dependencies.ps1
pwsh -NoProfile -File .\windows\dev\format.ps1 -Check
pwsh -NoProfile -File .\windows\dev\ci.ps1
```

The tools live below the checkout's Git directory and are pinned in `windows/dev/dependencies.lock.json`. `ci.ps1` validates the declaration and runs the mocked engine tests and chezmoi fixtures. It never changes the real machine. The pre-commit hook runs formatting and static checks. Windows has no Nix, so the hook only names staged `.nix` files, and CI's Nix formatting check is their gate.

Before merging a change to `windows/` or to Windows files in `home/`, run the engine's dry run and, after approval, `chezmoi apply` on Korolev from the PR branch. See [Korolev Windows](docs/operations/korolev-windows.md).

### CI

[CI](.github/workflows/check.yml) runs only the jobs a change affects: the Nix checks on Linux and macOS and `check (windows-latest)`. Changes to `.github/` run every job.

## Activate

### macOS

Keep the clone at `~/.config/nix-darwin`. The first activation and chezmoi initialization:

```sh
sudo nix run .#darwin-rebuild -- switch --flake .#macbook-pro
chezmoi init --source "$HOME/.config/nix-darwin" --promptString host=macbook-pro
chezmoi apply
```

Later activations use `darwin-switch`. It prints the closure diff, switches the system and then runs `chezmoi apply`. A failed switch skips the apply. Run it without `sudo`, because it calls `sudo` itself. Use an interactive terminal and enter the password at the prompt. From Korolev:

```sh
ssh -t macbook-pro 'cd ~/.config/nix-darwin && darwin-switch'
```

Check user files with `chezmoi verify`. Never run chezmoi with `sudo`.

### Windows

See [Korolev Windows](docs/operations/korolev-windows.md).

## Network

Tailscale connects the Mac, Korolev, the personal Windows desktop, the [second personal desktop](docs/operations/desktop-ac.md) and the borrowed MacBook Air. The policy is generated from [lib/tailnet-policy.nix](lib/tailnet-policy.nix). Pull requests test it, and the `tailnet-policy` workflow applies it after `check` passes on `main`. [Tailnet policy authorization](docs/operations/tailnet-policy.md) covers repairing the workflow's access to Tailscale.

SSH endpoints come from [home/private_dot_ssh/config.tmpl](home/private_dot_ssh/config.tmpl). They pin host keys and never fall back to passwords.

| Command                      | Result                                                                                                   |
| ---------------------------- | -------------------------------------------------------------------------------------------------------- |
| `ssh desktop`                | PowerShell on the personal desktop                                                                       |
| `ssh desktop-ac`             | Windows PowerShell on the second personal desktop, from the Mac                                          |
| `ssh korolev`                | PowerShell on Korolev, from the Mac, while Korolev is on the office network or VPN                       |
| `ssh macbook-pro`            | A shell on the Mac, from Korolev                                                                         |
| `ssh <host>-batch 'exit 23'` | The same host for unattended commands, with stdin preserved, no terminal and an 8-second connect timeout |
| `sftp desktop-batch`         | File transfer. Windows paths take the form `/D:/Projects/ynab`                                           |

For an unattended command that needs no input, pass `-n` to SSH so it does not read the caller's stdin. Leave stdin connected for SFTP and rsync.

An SSH session on the Mac, batch or not, can't read the login keychain, so `gh` and Git over HTTPS fail there. Run such commands in a Tern session on the Mac, which the [Tern skill](https://github.com/glockyco/omp-agent-setup/blob/main/plugin/skills/tern/SKILL.md) starts over SSH. Tern on Korolev and the desktop can also open the Mac's sessions directly, as [Mac Tern remote host](docs/operations/mac-tern-remote.md) describes.

Windows App on the Mac connects to the desktop at `desktop.tail8768af.ts.net`. The desktop has one session, so connecting takes it over. [Personal desktop](docs/operations/desktop.md) covers its keys, Tern sessions and OpenSSH updates. [Second personal desktop](docs/operations/desktop-ac.md) covers its SSH server and Tern access. [Korolev remote access](docs/operations/korolev-remote-access.md) covers Korolev's SSH server.

The Air is borrowed and temporary. [Issue #17](https://github.com/glockyco/nix-config/issues/17) tracks its removal.

## OMP

Tern installs and updates OMP on both hosts. Start Tern to provision OMP before using it in a shell. [omp.toml](home/.chezmoidata/omp.toml) lists the marketplace plugins both hosts use, among them the [personal plugin](https://github.com/glockyco/omp-agent-setup) and Steph Ango's [Obsidian skills](https://github.com/kepano/obsidian-skills). Install each through OMP's plugin manager with its `source` and `plugin`, then set the configuration and add Plannotator:

```sh
omp plugin marketplace add <source>
omp plugin install --scope user <plugin>
omp config set skills.ignoredSkills '["defuddle","json-canvas","knap","obsidian-headless"]'
omp config set secrets.enabled true
omp config set memory.backend off
omp plugin install @plannotator/pi-extension@0.29.49
```

Add each marketplace by its GitHub `owner/repo`, never by an SSH URL, so scheduled updates fetch over HTTPS with the GitHub sign-in.

The Obsidian skills teach agents the Markdown, Bases and command line of the [notes vault](docs/operations/obsidian.md). Ignore the skills for web clipping, canvases, template rendering and headless vault sync because this setup does not use them. Keep OMP's secret redaction enabled so configured secrets and credential-shaped tokens are masked before provider calls. Memory stays off because it gives every session rules that a model inferred from earlier chats, mixed across all projects started in the same folder. Each project's repository and the notes vault hold its decisions instead.

Plannotator's OMP plugin provides `/plannotator-annotate`, `/plannotator-last` and the tool agents use to open reviews. Install the exact version in the setup block to keep it aligned with the native executable. See [Plannotator updates](docs/operations/dependency-updates.md#plannotator) before changing either. Chezmoi turns Plannotator's sharing off in `~/.plannotator/config.json` and leaves the file's other settings alone.

The plugins declared in [`omp.toml`](home/.chezmoidata/omp.toml) update automatically at login and hourly. The jobs refresh their marketplaces and upgrade only declared user installs with a newer version available. A failure of one plugin doesn't stop the others. Commands have time limits so a prompt that nobody can answer becomes a logged failure. New sessions load the release. Running sessions keep theirs. On the Mac, read `~/Library/Logs/personal-plugin-upgrade.log`. See [Korolev Windows](docs/operations/korolev-windows.md#tern-omp-and-plannotator) for its task and log.

The log names the fix when a run can't proceed. "Git cannot read" means the GitHub sign-in is missing or expired: run `gh auth login -h github.com --web`. If a marketplace is missing or registered with the wrong source, the job skips it. Run the registration commands printed in the log. On the Mac, `gh` keeps its token in the login keychain, which only the logged-in desktop session can read, so run these in a Tern session, not over SSH.

Use [the plugin's manual upgrade instructions](https://github.com/glockyco/omp-agent-setup#upgrade) to check for a release now or deliberately repair an installed copy. Replace a bad release with a newer one rather than editing the installed cache.

## Containers

The Mac runs containers in Colima and Korolev in Docker Desktop. See [container runtime](docs/operations/container-runtime.md).

## Obsidian

Obsidian holds the notes vault on the Mac and Korolev. See [Obsidian](docs/operations/obsidian.md).

## Secrets

The workstation package declarations install the official Bitwarden CLI. The [personal OMP plugin](https://github.com/glockyco/omp-agent-setup) owns vault use, including profiles, authentication, unlock caching, entry approvals, secret delivery and model-bound scrubbing, so workstation activation leaves vault state untouched.

Chezmoi's built-in age decrypts the [encrypted sources](home/dot_config/private_credentials/) with `~/.config/sops/age/keys.txt`. [credentials.toml](home/.chezmoidata/credentials.toml) lists the recipients and the credentials, which land in `~/.config/credentials/` with mode 0600. The plaintext persists across reboots, so keep the disk and local backups encrypted. Never commit, print or export an identity or the decrypted values. There is no offline recovery recipient yet.

The Mac receives every credential. A Windows host listed under `credentials.windows` holds an identity of its own, generated there with `age-keygen`, and receives only the credentials named there. That puts the two Fastmail tokens on Korolev, SCCH's managed computer, so agents there can read private mail and save drafts of it. The draft token may write mail but has no permission to send it. Revoking a token in Fastmail ends its access. To enroll a credential for Windows, re-encrypt it on the Mac to both recipients. Other Windows hosts skip these sources.

The repository checks the encrypted file format with synthetic identities. After changing recipients, verify access on the affected hosts without printing the decrypted values.

To preview a change without decrypting credentials, run `chezmoi --override-data '{"checkMode":true}' diff`. Never use that override for a real apply.

## DNS

[`dns/dnsconfig.js`](dns/dnsconfig.js) declares the `glockyco.com` zone. `nix flake check` validates it without a token, and any DNSControl warning fails the check. Checks and activation never publish the zone.

Publish only from the Mac, after reviewing the preview. Each command reads the token inside the development shell, so only DNSControl receives it:

```sh
cd dns
nix develop .. --command bash -c 'CLOUDFLARE_API_TOKEN="$(< ~/.config/credentials/cloudflare-dns-token)" exec dnscontrol preview'
nix develop .. --command bash -c 'CLOUDFLARE_API_TOKEN="$(< ~/.config/credentials/cloudflare-dns-token)" exec dnscontrol push'
```

Run `push` only when the preview shows the intended changes and nothing else. A project that needs the token calls the `use_cloudflare_dns` direnv function from its `.envrc`.

## Update

[Dependency automation](https://github.com/glockyco/dependency-automation) opens Nix input and Plannotator PRs, and Renovate updates GitHub Actions. Neither merges nor activates anything. [Dependency operations](docs/operations/dependency-updates.md) covers review, installation and manual updates. For a manual Nix update, run `nix flake update`, or `nix flake update <input>` for one input, then review the diff and run the checks.

## Back up

The Mac backs up its files to an encrypted repository in Google Drive once a day. See [Mac backup](docs/operations/mac-backup.md) for what it covers, restoring files and renewing an expired sign-in.

## Recover

Keep the previous generation until the checks and a smoke test pass. Every Sunday at 03:15, or at the next wake, a job deletes system generations older than 30 days, except the one that was current 30 days ago, so the previous generation always survives. It logs to `/var/log/prune-system-generations.log`. On the Mac:

```sh
sudo darwin-rebuild --list-generations | cat
sudo darwin-rebuild --rollback
```

A system rollback does not restore user files. To roll them back, check out the earlier revision, [preview without decrypting credentials](#secrets) and run `chezmoi apply`. OMP and its plugins recover through their own commands, see [OMP](#omp). For Windows, see [When something goes wrong](docs/operations/korolev-windows.md#when-something-goes-wrong).
