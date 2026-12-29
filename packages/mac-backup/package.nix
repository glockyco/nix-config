{
  coreutils,
  docker-client,
  flock,
  lib,
  rclone,
  restic,
  writeShellApplication,
  # The tests put doubles in front of the macOS commands and shorten the waits.
  systemPath ? "/usr/bin:/bin:/usr/sbin:/sbin",
  pollSeconds ? 5,
  checkSeconds ? 60,
}:
writeShellApplication {
  name = "mac-backup";
  runtimeInputs = [
    coreutils
    docker-client
    flock
    rclone
    restic
  ];
  inheritPath = false;
  # The containers expand these variables, not this script.
  excludeShellChecks = [ "SC2016" ];
  text = ''
    PATH="$PATH:${systemPath}"
    lists=${./sets}
    poll_seconds=${toString pollSeconds}
    check_seconds=${toString checkSeconds}
    ${builtins.readFile ./mac-backup.sh}
  '';
  meta = {
    description = "Back up this Mac to an encrypted restic repository in Google Drive";
    mainProgram = "mac-backup";
    platforms = lib.platforms.darwin;
  };
}
