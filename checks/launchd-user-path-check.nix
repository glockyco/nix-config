{
  hostName,
  username,
  postActivation,
  coreutils,
  runCommand,
  writeShellScript,
}:
let
  recordLaunchctl = writeShellScript "record-launchctl" ''
    printf '%s\n' "$@" > actual
    case "$launchctlMode" in
      fail) exit 7 ;;
      hang) exec ${coreutils}/bin/sleep 10 ;;
    esac
  '';
  # Keep the real plist reader and timeout. Use a disposable plist and a
  # short deadline so the test never needs root, launchd or a long wait.
  activation = writeShellScript "check-launchd-user-path" (
    builtins.replaceStrings
      [
        "/private/var/db/com.apple.xpc.launchd/config/user.plist"
        "/bin/launchctl"
        "--kill-after=1s 30s"
      ]
      [
        "saved.plist"
        "${recordLaunchctl}"
        "--kill-after=1s 2s"
      ]
      postActivation
  );
in
runCommand "check-${hostName}-launchd-user-path" { } ''
  set -e
  expected='/usr/bin:/bin:/usr/sbin:/sbin:/etc/profiles/per-user/${username}/bin:/nix/var/nix/profiles/default/bin'
  printf '%s\n' config user path "$expected" > wanted

  /usr/libexec/PlistBuddy -c "Add :PathEnvironmentVariable string $expected" saved.plist
  ${activation}
  test ! -e actual

  /usr/libexec/PlistBuddy -c 'Set :PathEnvironmentVariable /usr/bin:/bin' saved.plist
  ${activation}
  diff -u wanted actual
  rm saved.plist actual

  ${activation}
  diff -u wanted actual

  status=0
  launchctlMode=fail ${activation} 2> error || status=$?
  test "$status" -eq 7
  grep -F 'Could not save the launchd user PATH' error

  status=0
  launchctlMode=hang ${coreutils}/bin/timeout 5s ${activation} 2> error || status=$?
  test "$status" -eq 124
  grep -F 'Could not save the launchd user PATH' error
  touch "$out"
''
