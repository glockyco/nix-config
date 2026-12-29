{
  config,
  lib,
  pkgs,
  ...
}:
let
  log = "${config.users.users.${config.host.username}.home}/Library/Logs/mac-backup.log";
in
{
  users.users.${config.host.username}.packages = [ pkgs.mac-backup ];

  # The job runs every hour, but backs up each set only once a day. A run that
  # finds the Mac on battery or away from wifi leaves the work to a later one.
  launchd.user.agents.mac-backup.serviceConfig = {
    # macOS grants access to Documents and Pictures to the program that launchd
    # starts. Apple's bash keeps that permission when the Nix store path changes.
    ProgramArguments = [
      "/bin/bash"
      (lib.getExe pkgs.mac-backup)
      "run"
    ];
    StartInterval = 3600;
    ProcessType = "Background";
    LowPriorityIO = true;
    Nice = 15;
    LimitLoadToSessionType = "Aqua";
    StandardOutPath = log;
    StandardErrorPath = log;
  };
}
