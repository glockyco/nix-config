{ inputs, lib, ... }:

let
  shared = import ../shared;
  inherit (shared) binaryCaches;
  nixPolicy = shared.nixPolicy { nixpkgs = inputs.nixpkgs; };
  inherit (nixPolicy) maintenance;
  # The Nix that Determinate installs and Determinate Nixd runs.
  installedNix = "/nix/var/nix/profiles/default/bin/nix";
  calendarIntervals.weekly = [
    {
      Weekday = 7;
      Hour = 3;
      Minute = 15;
    }
  ];
  pruneLog = "/var/log/prune-system-generations.log";
in
{
  imports = [ inputs.determinate.darwinModules.default ];

  # Determinate Nix owns `/etc/nix/nix.conf` and disables nix-darwin's
  # `nix.settings`/`nix.extraOptions`; configure Nix through `customSettings`.
  determinateNix = {
    enable = true;

    # This module forces `nix.enable = false`, so nix-darwin's own
    # `nix.registry` never reaches disk. Pin the indirect `nixpkgs` reference
    # here instead: without it `nix run nixpkgs#...` resolves through
    # Determinate's `nixpkgs-weekly` default rather than the flake input this
    # system is built from.
    registry.nixpkgs.flake = nixPolicy.registry.nixpkgs.flake;
    # Determinate Nixd collects unreferenced paths as free space runs low. It
    # stays the only collector, as Determinate advises.
    determinateNixd.garbageCollector.strategy =
      if maintenance.garbageCollection then "automatic" else "disabled";

    customSettings = {
      eval-cores = 0;
      # The nix-darwin channel option is inactive when Determinate owns Nix.
      nix-path = if nixPolicy.channels.enable then "/nix/var/nix/profiles/per-user/root/channels" else "";
      # Nix 2.33 fixed the macOS hard-link race of NixOS/nix#7273.
      auto-optimise-store = maintenance.storeOptimisation;

      extra-experimental-features = [ "build-time-fetch-tree" ];

      # Use `extra-*` variants so this cache supplements rather than replaces
      # `cache.nixos.org`.
      extra-substituters = binaryCaches.substituters;
      extra-trusted-public-keys = binaryCaches.trustedPublicKeys;
    };
  };

  # Determinate Nixd cannot free what old generations still reference, and
  # nix-darwin's `nix.gc` needs `nix.enable`, which the Determinate module
  # turns off. Deleting generations collects nothing by itself.
  launchd.daemons.prune-system-generations = lib.mkIf maintenance.garbageCollection {
    command = "${installedNix} profile wipe-history --profile /nix/var/nix/profiles/system --older-than ${maintenance.deleteOlderThan}";
    serviceConfig = {
      StartCalendarInterval = calendarIntervals.${maintenance.schedule};
      StandardOutPath = pruneLog;
      StandardErrorPath = pruneLog;
    };
  };
}
