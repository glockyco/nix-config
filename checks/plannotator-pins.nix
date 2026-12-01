{
  lib,
  runCommand,
  version,
}:
let
  extract =
    name: pattern: path:
    let
      matches = lib.filter (match: match != null) (
        map (builtins.match pattern) (lib.splitString "\n" (builtins.readFile path))
      );
    in
    assert lib.assertMsg (
      builtins.length matches == 1
    ) "Expected one Plannotator ${name} pin in ${toString path}";
    builtins.head (builtins.head matches);
  revision =
    extract "Mac"
      ''[[:space:]]*plannotator-packages\.url = "github:numtide/llm-agents\.nix/([0-9a-f]{40})";''
      ../flake.nix;
  lock = lib.importJSON ../flake.lock;
  locked = lock.nodes.${lock.nodes.${lock.root}.inputs.plannotator-packages};
  installer =
    extract "Windows installer"
      ''pwsh .*plannotator\.ai/install\.ps1.* -Version v([0-9]+\.[0-9]+\.[0-9]+) -VerifyAttestation .*''
      ../docs/operations/korolev-windows.md;
  extension =
    extract "OMP extension" ''omp plugin install @plannotator/pi-extension@([0-9]+\.[0-9]+\.[0-9]+)''
      ../README.md;
in
assert lib.assertMsg (
  locked.original.rev == revision && locked.locked.rev == revision
) "Plannotator Mac input and lock do not select the same revision";
assert lib.assertMsg (
  installer == version && extension == version
) "Plannotator pins differ: Mac ${version}, Windows ${installer}, OMP extension ${extension}";
runCommand "check-plannotator-pins" { } "touch $out"
