{
  config,
  inputs,
  pkgs,
  ...
}:

let
  inherit (config.host) name username;
in
{
  # `nixpkgs.hostPlatform` and `nixpkgs.overlays` are absent on purpose. The
  # flake supplies a complete package set through `nixpkgs.pkgs`, which fixes
  # both, and declaring either here is an evaluation error.
  system.stateVersion = 7;

  # `system.primaryUser` is required by options targeting a user's macOS
  # defaults, including `homebrew.*`.
  system.primaryUser = username;

  # Expose the active commit in `darwin-version`.
  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

  # Keep `localHostName` aligned with the flake attribute used by
  # `darwin-rebuild --flake .`.
  networking = {
    computerName = config.host.displayName;
    hostName = name;
    localHostName = name;

    # Stealth mode blocks ICMP pings and probes to closed ports.
    applicationFirewall = {
      enable = true;
      enableStealthMode = true;
    };
  };

  users.users.${username} = {
    name = username;
    home = config.host.homeDirectory;
  };

  # Install git system-wide so root has it during `darwin-rebuild switch`; user
  # configuration is owned by the portable chezmoi source.
  environment.systemPackages = [ pkgs.git ];

  # GUI apps do not inherit the interactive zsh profile. Persist Nix and the
  # user's profile, whose tools the managed Git configuration calls, for user
  # launchd domains across reboots. macOS commands keep precedence; repository
  # hooks keep pinned tools.
  # An app that sets its own PATH can still override this one.
  system.activationScripts.postActivation.text = ''
    launchdUserPath='/usr/bin:/bin:/usr/sbin:/sbin:/etc/profiles/per-user/${username}/bin:/nix/var/nix/profiles/default/bin'
    if ! savedLaunchdUserPath=$(/usr/libexec/PlistBuddy -c 'Print :PathEnvironmentVariable' \
      /private/var/db/com.apple.xpc.launchd/config/user.plist 2>/dev/null) ||
      [ "$savedLaunchdUserPath" != "$launchdUserPath" ]; then
      ${pkgs.coreutils}/bin/timeout --kill-after=1s 30s /bin/launchctl config user path "$launchdUserPath" || {
        status=$?
        printf 'Could not save the launchd user PATH (launchctl or timeout exited with status %s).\n' "$status" >&2
        exit "$status"
      }
    fi
  '';

  # Use Touch ID for sudo, including `sudo darwin-rebuild switch`; nix-darwin
  # writes `/etc/pam.d/sudo_local`.
  security.pam.services.sudo_local.touchIdAuth = true;
}
