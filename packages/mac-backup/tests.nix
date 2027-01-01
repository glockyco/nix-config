{
  mac-backup,
  runCommand,
  writeShellScriptBin,
}:
let
  restic = writeShellScriptBin "restic" ''
    echo "restic $*" >> "$CALLS"
    if [ "''${RESTIC_HANG:-}" = "$1" ]; then
      trap 'echo terminated >> "$CALLS"; exit 1' TERM
      while :; do sleep 0.1; done
    fi
    if [ "$1" = backup ] && [ -n "''${RESTIC_ERROR:-}" ]; then
      echo "$RESTIC_ERROR"
      exit "$RESTIC_STATUS"
    fi
  '';
  rclone = writeShellScriptBin "rclone" ''
    echo "rclone $*" >> "$CALLS"
    if [ -n "''${RCLONE_ERROR:-}" ]; then
      echo "$RCLONE_ERROR" >&2
      exit 1
    fi
  '';
  command = mac-backup.override {
    inherit restic rclone;
    systemPath = "/build-doubles:/usr/bin:/bin";
    pollSeconds = 1;
    checkSeconds = 1;
  };
in
runCommand "check-mac-backup-command" { } ''
  mkdir doubles home
  export HOME="$PWD/home" CALLS="$PWD/calls" POWER="$PWD/power" SHOWN="$PWD/shown"
  state="$HOME/Library/Application Support/mac-backup"
  sed "s|/build-doubles|$PWD/doubles|" ${command}/bin/mac-backup > mac-backup

  cat > doubles/pmset <<'SH'
  #!/bin/bash
  echo "Now drawing from '$(cat "$POWER")'"
  SH
  cat > doubles/networksetup <<'SH'
  #!/bin/bash
  printf 'Hardware Port: Ethernet\nDevice: en3\n\nHardware Port: Wi-Fi\nDevice: en0\n'
  SH
  cat > doubles/ipconfig <<'SH'
  #!/bin/bash
  test "$*" = 'getifaddr en0' && test -z "''${NO_WIFI:-}"
  SH
  cat > doubles/pgrep <<'SH'
  #!/bin/bash
  test -n "''${OTHER_BACKUP:-}"
  SH
  cat > doubles/osascript <<'SH'
  #!/bin/bash
  cat > /dev/null
  printf '%s | %s\n' "$3" "$2" >> "$SHOWN"
  SH
  chmod +x doubles/*

  fresh() {
    rm -rf home calls shown
    mkdir -p home/{.omp,.codex,.config,Documents,Pictures,src} "$state/teralizer" \
      "home/Library/Application Support/diffodil"
    touch calls shown
    echo 'AC Power' > power
  }
  # Runs the job as launchd does, with Apple's bash, and checks its status.
  job() {
    local expected=$1 status=0
    shift
    env "$@" /bin/bash mac-backup run > log 2>&1 || status=$?
    cat log
    test "$status" = "$expected"
  }
  backups() {
    grep -c '^restic backup' calls || true
  }
  days_ago() {
    echo $(($(date +%s) - $1 * 86400))
  }

  echo "every set is saved once a day, then old versions are removed per set"
  fresh
  job 0
  test "$(backups)" = 4
  test "$(grep -cE '^restic (backup|forget) .*--limit-upload 500' calls)" = 5
  grep -q '^restic forget --group-by tags --keep-daily 14 --keep-weekly 8 --keep-monthly 12 .*--tag teralizer --tag crossover --tag home --tag projects' calls
  job 0
  test "$(backups)" = 4
  test ! -s shown

  echo "nothing runs on battery, without wifi or beside another backup"
  fresh
  echo 'Battery Power' > power
  job 0
  echo 'AC Power' > power
  job 0 NO_WIFI=1
  job 0 OTHER_BACKUP=1
  test ! -s calls

  echo "a running upload stops when the Mac leaves power"
  fresh
  (sleep 3; echo 'Battery Power' > power) &
  job 0 RESTIC_HANG=backup
  grep -qx terminated calls
  test "$(backups)" = 1
  test ! -e "$state/success-teralizer"

  echo "an expired sign-in is named once a day after three days"
  fresh
  export RCLONE_ERROR="couldn't fetch token: invalid_grant: maybe token expired?"
  job 1
  test ! -s shown
  days_ago 4 > "$state/first-run"
  job 1
  job 1
  test "$(wc -l < shown)" -eq 1
  grep -q "^No backup for 4 days: .*projects | The Google Drive sign-in has expired" shown

  echo "the reason survives a run on battery"
  rm "$state/notified"
  echo 'Battery Power' > power
  job 0
  test "$(grep -c 'sign-in has expired' shown)" -eq 2
  unset RCLONE_ERROR

  echo "one set that keeps failing is reported although the others succeed"
  fresh
  rmdir "$state/teralizer"
  days_ago 3 > "$state/first-run"
  job 1
  test "$(backups)" = 3
  grep -q "^No backup for 3 days: Teralizer's database | For Teralizer's database: The database has not been exported yet" shown

  echo "vanished files are normal, files that macOS withholds are not"
  fresh
  job 0 RESTIC_STATUS=3 RESTIC_ERROR='error: lstat /x: no such file or directory'
  fresh
  job 1 RESTIC_STATUS=3 RESTIC_ERROR='error: open /x: operation not permitted'
  test ! -e "$state/success-home"

  echo "a missing folder does not become a snapshot"
  fresh
  rmdir home/Documents
  job 1
  test "$(backups)" = 3

  echo "old versions stay until every set is saved, so an unfinished upload is not pruned"
  test "$(grep -c '^restic forget' calls)" = 0
  mkdir home/Documents
  job 0
  test "$(backups)" = 4
  test "$(grep -c '^restic forget' calls)" = 1
  touch "$out"
''
