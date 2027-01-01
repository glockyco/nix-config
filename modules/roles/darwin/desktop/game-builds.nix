{ config, pkgs, ... }:
let
  home = config.users.users.${config.host.username}.home;
  log = "${home}/Library/Logs/keep-game-builds.log";
  # Each game project with a diffodil.toml takes part. A worktree has a file
  # instead of the folder .git and is left out, because it can be behind and
  # would not know which build the project still needs.
  runner = pkgs.writeShellScript "keep-game-builds" ''
    set -u
    # Diffodil installs itself there.
    diffodil="${home}/.local/bin/diffodil"
    [[ -x "$diffodil" ]] || exit 0
    for config in "${home}"/src/github.com/*/*/diffodil.toml; do
      project="''${config%/diffodil.toml}"
      [[ -d "$project/.git" ]] || continue
      # A project without a Steam game keeps its own copies.
      ${pkgs.gnugrep}/bin/grep -q '^app' "$config" || continue
      answer="$("$diffodil" keep --newest 3 --project "$project" 2>&1)"
      # Every run without news says only this.
      [[ "$answer" == "Build "*" is already in "* && "$answer" != *" Deleted "* ]] && continue
      echo "$(${pkgs.coreutils}/bin/date -u '+%Y-%m-%dT%H:%M:%SZ') ''${project##*/}: $answer"
    done
  '';
in
{
  # Steam replaces the code files of a game with each update, and they can't be
  # downloaded again. Diffodil needs the old ones to show what changed.
  launchd.user.agents.keep-game-builds.serviceConfig = {
    ProgramArguments = [ "${runner}" ];
    RunAtLoad = true;
    # Steam writes there when it finishes an update. The timer covers a run that
    # found the update still going on.
    WatchPaths = [
      "${home}/Library/Application Support/CrossOver/Bottles/Steam/drive_c/Program Files (x86)/Steam/steamapps"
    ];
    ThrottleInterval = 60;
    StartInterval = 3600;
    ProcessType = "Background";
    LowPriorityIO = true;
    Nice = 15;
    LimitLoadToSessionType = "Aqua";
    StandardOutPath = log;
    StandardErrorPath = log;
  };
}
