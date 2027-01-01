{ config, ... }:
{
  imports = [
    ./tailscale.nix
    ./rosetta.nix
    ./defaults.nix
    ./power.nix
    ./fonts.nix
    ./game-builds.nix
    ./homebrew.nix
    ./login-applications.nix
    ./mac-backup.nix
    ./personal-plugin-updates.nix
    ./rectangle.nix
    ./zen.nix
    ./chezmoi-resources.nix
  ];
  assertions = [
    {
      assertion =
        config.host.displayName != null
        && config.host.paths.screenshots != null
        && config.host.locale.use24HourClock != null
        && config.host.locale.useMetric != null;
      message = "desktop role requires host display name, screenshots path, and locale formats";
    }
  ];

  host.importedRoles.desktop = true;
}
