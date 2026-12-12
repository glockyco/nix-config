{ nixpkgs }:
{
  registry.nixpkgs.flake = nixpkgs;
  channels.enable = false;
  maintenance = {
    garbageCollection = true;
    # System generations older than this are deleted on `schedule`, except the
    # one that was current at the cutoff.
    deleteOlderThan = "30d";
    storeOptimisation = true;
    schedule = "weekly";
  };
}
