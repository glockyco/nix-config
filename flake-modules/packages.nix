{
  config,
  inputs,
  lib,
  self,
  ...
}:
let
  inherit (import ../modules/shared) tailnetPeers;
in
{
  flake.overlays.default =
    final: prev:
    lib.packagesFromDirectoryRecursive {
      inherit (final) callPackage;
      directory = ../packages;
    }
    // {
      inherit (inputs.llm-agents.packages.${final.stdenv.hostPlatform.system}) herdr;
      inherit (inputs.openspec-packages.packages.${final.stdenv.hostPlatform.system}) openspec;
      plannotator = inputs.plannotator-packages.packages.${final.stdenv.hostPlatform.system}.plannotator;
      nixosOptionsDoc = final.callPackage ../overlays/nixos-options-doc.nix {
        nixosOptionsDoc = prev.nixosOptionsDoc;
      };
    };

  perSystem =
    { system, ... }:
    let
      # Flake packages and hosts consume this one overlay-extended package set.
      pkgs = inputs.nixpkgs.legacyPackages.${system}.extend self.overlays.default;
      hasDarwinHost = lib.any (host: host.system == system) (builtins.attrValues config.fleet.hosts);
      # The temporary Air tools belong to the Air role. Export them only for a
      # system where a host selects that role, so a host without the role
      # publishes no Air command and no Air release gate.
      hasAirClient = lib.any (host: host.system == system && host.roles.airClient) (
        builtins.attrValues config.fleet.hosts
      );
      # Export the overlay's own derivations, so an exported package and the
      # package a host installs are one value with one call site.
      packageNames = builtins.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir ../packages)
      );
      supported = lib.filterAttrs (_: package: lib.meta.availableOn pkgs.stdenv.hostPlatform package) (
        lib.genAttrs packageNames (name: pkgs.${name})
      );
      tailnetPolicy = (pkgs.callPackage ../lib/tailnet-policy.nix { }) {
        managedHosts = config.fleet.hosts;
        peers = tailnetPeers;
      };
    in
    {
      _module.args.pkgs = pkgs;
      packages =
        (
          if hasAirClient then
            supported
          else
            removeAttrs supported [
              "air-batch-check"
              "air-share-mount"
            ]
        )
        // {
          inherit (pkgs) openspec;
          tailnet-policy = tailnetPolicy;
        }
        # Export the applied source for daemon-free configuration consumers.
        // lib.listToAttrs (
          map (
            host: lib.nameValuePair "${host.name}-chezmoi-rendered" self.checks.${system}."${host.name}-chezmoi"
          ) (builtins.attrValues (lib.filterAttrs (_: host: host.system == system) config.fleet.hosts))
        )
        // lib.optionalAttrs hasDarwinHost {
          inherit (inputs.nix-darwin.packages.${system}) darwin-rebuild;
          check-darwin-build-plans = pkgs.check-darwin-build-plans.override {
            flakeSource = self.outPath;
          };
        };
    };
}
