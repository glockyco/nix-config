# launchd starts this script with /bin/bash, so it must run in bash 3.2.

remote=jaichbergw
export RESTIC_REPOSITORY="rclone:$remote:Backups/macbook-pro-restic"
export RESTIC_PASSWORD_COMMAND="/usr/bin/security find-generic-password -s mac-backup-restic -w"
export RESTIC_PACK_SIZE=64

state="$HOME/Library/Application Support/mac-backup"
exports="$state/teralizer"
log="$HOME/Library/Logs/mac-backup.log"
# Small sets first, so that a long upload of projects delays nothing else.
sets="teralizer crossover home projects"
late_seconds=$((3 * 24 * 60 * 60))
# A first upload can take days. Stop it after this time to give the other sets
# their turn. Restic keeps what it has uploaded and continues in the next run.
longest_seconds=$((20 * 60 * 60))
# The home connection sends about 750 to 900 KiB/s. At full speed, the backup made
# website uploads fail and SSH connections time out.
upload_kib_per_second=500

dry_run=
child=
attempt=
# Why this run did not try, or has not finished, a backup.
waiting=

say() {
  printf '%s %s\n' "$(date '+%F %T')" "$*"
}

name_of() {
  case "$1" in
    teralizer) echo "Teralizer's database" ;;
    crossover) echo "game saves" ;;
    home) echo "documents and settings" ;;
    projects) echo "projects" ;;
  esac
}

lock() {
  mkdir -p "$state"
  chmod 700 "$state"
  exec 9> "$state/lock"
  flock -n 9
}

# Prints why no backup should run now, or nothing.
obstacle() {
  local wifi
  case "$(pmset -g batt)" in
    *"'AC Power'"*) ;;
    *)
      echo "The Mac was not on power."
      return
      ;;
  esac
  wifi=$(networksetup -listallhardwareports | awk '/^Hardware Port: Wi-Fi$/ { getline; print $2 }')
  if [ -z "$wifi" ] || ! ipconfig getifaddr "$wifi" > /dev/null; then
    echo "The Mac was not on wifi."
  fi
}

# Turns the output of a failed command into a reason that fits a notification.
explain() {
  if grep -qiE 'invalid_grant|config reconnect' "$1"; then
    echo "The Google Drive sign-in has expired. Run \"mac-backup sign-in\" in a terminal."
  elif grep -qi 'Resolving password failed' "$1"; then
    echo "The login keychain did not give out the backup password."
  elif grep -qi 'operation not permitted' "$1"; then
    echo "macOS did not let the backup read some files. Allow /bin/bash under Full Disk Access in System Settings."
  elif grep -qiE 'no such host|network is unreachable|i/o timeout|connection refused' "$1"; then
    echo "Google Drive could not be reached."
  else
    awk 'NF { line = $0 } END { print line }' "$1" | cut -c 1-200
  fi
}

failed() {
  say "$1 failed: $2"
  [ -n "$dry_run" ] || printf '%s\n' "$2" > "$state/failure-$1"
}

succeeded() {
  [ -n "$dry_run" ] && return
  date '+%F %s' > "$state/success-$1"
  rm -f "$state/failure-$1"
}

done_today() {
  local day=
  [ -f "$state/success-$1" ] && read -r day _ < "$state/success-$1"
  [ "$day" = "$(date +%F)" ]
}

# Shows at most one notification a day. It names every set whose last backup is
# too old, with the reason recorded for all sets or for each of them.
notify_if_late() {
  local set name last now oldest='' names='' reason='' title
  if [ -f "$state/notified" ] && [ "$(cat "$state/notified")" = "$(date +%F)" ]; then
    return
  fi
  now=$(date +%s)
  for set in $sets; do
    if [ -f "$state/success-$set" ]; then
      read -r _ last < "$state/success-$set"
    else
      last=$(cat "$state/first-run")
    fi
    [ $((now - last)) -ge "$late_seconds" ] || continue
    name=$(name_of "$set")
    names="$names${names:+, }$name"
    if [ -z "$oldest" ] || [ "$last" -lt "$oldest" ]; then
      oldest=$last
    fi
    if [ -f "$state/failure-$set" ]; then
      reason="$reason${reason:+ }For $name: $(cat "$state/failure-$set")"
    fi
  done
  [ -n "$oldest" ] || return 0
  if [ -f "$state/failure-drive" ]; then
    reason=$(cat "$state/failure-drive")
  fi
  title="No backup for $(((now - oldest) / 86400)) days: $names"
  reason="${reason:-${waiting:-See $log.}}"
  say "notification: $title. $reason"
  if osascript - "$reason" "$title" << 'SCRIPT'; then
on run argv
  display notification (item 1 of argv) with title (item 2 of argv)
end run
SCRIPT
    date +%F > "$state/notified"
  fi
}

finish() {
  local status=$?
  trap - EXIT
  if [ -n "$child" ] && kill -TERM "$child" 2> /dev/null; then
    wait "$child" || true
  fi
  if [ -z "$dry_run" ]; then
    notify_if_late || true
  fi
  [ -z "$attempt" ] || rm -f "$attempt"
  [ "$status" = 0 ] || say "finished with status $status"
  exit "$status"
}

# Runs restic and stops it when the Mac leaves power or wifi. Returns restic's
# status, or 1 after setting `stopped`.
stopped=
guarded_restic() {
  local started checked now status=0
  stopped=
  started=$(date +%s)
  checked=$started
  restic "$@" > "$attempt" 2>&1 &
  child=$!
  while kill -0 "$child" 2> /dev/null; do
    sleep "$poll_seconds"
    now=$(date +%s)
    [ $((now - checked)) -ge "$check_seconds" ] || continue
    checked=$now
    if [ $((now - started)) -ge 3600 ]; then
      waiting="The upload is still running."
      notify_if_late
    fi
    stopped=$(obstacle)
    if [ -z "$stopped" ] && [ $((now - started)) -ge "$longest_seconds" ]; then
      stopped="The upload is not finished and continues in the next run."
    fi
    if [ -n "$stopped" ]; then
      kill -TERM "$child" 2> /dev/null || true
      break
    fi
  done
  wait "$child" || status=$?
  child=
  waiting=$stopped
  cat "$attempt"
  if [ -n "$stopped" ]; then
    say "stopped: $stopped"
    return 1
  fi
  return "$status"
}

teralizer_container() {
  local socket="$HOME/.config/colima/default/docker.sock"
  [ -S "$socket" ] || return 1
  unset DOCKER_CONTEXT
  export DOCKER_HOST="unix://$socket"
  container=$(timeout 30 docker ps --quiet --filter volume=teralizer_postgres-data | head -n 1)
  [ -n "$container" ]
}

# Exports every database of the running container and reads each file back to
# the end. The previous export stays until the new one is complete.
export_teralizer() {
  local new="$exports.new" databases database
  rm -rf "$new"
  mkdir -p "$new" || return 1
  docker exec "$container" sh -c 'exec pg_dumpall -U "$POSTGRES_USER" --globals-only' > "$new/globals.sql" || return 1
  databases=$(docker exec "$container" sh -c 'exec psql -U "$POSTGRES_USER" -d postgres -Atc "select datname from pg_database where datallowconn and not datistemplate order by 1"') || return 1
  for database in $databases; do
    say "exporting $database"
    docker exec "$container" sh -c 'exec pg_dump -U "$POSTGRES_USER" --format=custom --compress=zstd "$1"' sh "$database" > "$new/$database.dump" || return 1
    docker exec -i "$container" pg_restore --file=/dev/null < "$new/$database.dump" || return 1
  done
  [ -n "$databases" ] || return 1
  rm -rf "$exports"
  mv "$new" "$exports"
  say "exported and verified $(du -sh "$exports" | cut -f 1) in $exports"
}

prepare_teralizer() {
  local running=
  teralizer_container && running=1
  if [ -n "$dry_run" ]; then
    say "Teralizer's container is $([ -n "$running" ] || echo "not ")running"
  elif [ -n "$running" ]; then
    if ! export_teralizer 2> "$attempt"; then
      cat "$attempt"
      failed teralizer "The export failed. $(explain "$attempt")"
      return 1
    fi
  else
    say "Teralizer's container is not running, keeping the last export"
  fi
  if [ ! -d "$exports" ]; then
    failed teralizer "The database has not been exported yet. Start it and run \"mac-backup export-teralizer\"."
    return 1
  fi
}

# Without this check, a missing permission would leave a snapshot without the
# folder, which would then count as one of the kept versions.
readable() {
  local path
  while IFS= read -r path; do
    case "$path" in
      '' | '#'* | *'*'*) continue ;;
    esac
    if ! ls -- "$HOME/$path" > /dev/null 2> "$attempt"; then
      cat "$attempt"
      return 1
    fi
  done < "$lists/$1.include"
}

back_up() {
  local set=$1 status=0
  say "backing up $set"
  if ! readable "$set"; then
    failed "$set" "$(explain "$attempt")"
    return 1
  fi
  # Relative paths and grouping by tag let restic find the previous snapshot of
  # the set, even after the list of games changed.
  set -- backup --tag "$set" --group-by tags --retry-lock 30m \
    --limit-upload "$upload_kib_per_second" \
    --files-from "$lists/$set.include" --exclude-file "$lists/$set.exclude"
  if [ -n "$dry_run" ]; then
    restic "$@" --dry-run --no-lock || status=$?
    say "$set dry run: $status"
    return "$status"
  fi
  guarded_restic "$@" || status=$?
  [ -z "$stopped" ] || return 1
  # Status 3 means that restic saved the snapshot but could not read some
  # files. Files that disappear during the backup are normal.
  if [ "$status" = 0 ] || { [ "$status" = 3 ] && ! grep -q 'operation not permitted' "$attempt"; }; then
    say "$set backed up"
    succeeded "$set"
  else
    failed "$set" "$(explain "$attempt")"
    return 1
  fi
}

retain() {
  local set status=0
  set -- forget --group-by tags --keep-daily 14 --keep-weekly 8 --keep-monthly 12 \
    --prune --max-repack-size 2G --limit-upload "$upload_kib_per_second"
  for set in $sets; do
    set -- "$@" --tag "$set"
  done
  if [ -n "$dry_run" ]; then
    restic "$@" --dry-run --no-lock || status=$?
    say "retention dry run: $status"
    return "$status"
  fi
  # Removes only locks whose process is gone, such as after a crash.
  restic unlock || return 1
  guarded_restic "$@" --retry-lock 30m || return 1
  succeeded retention
}

run() {
  local set status=0 due=
  trap finish EXIT
  trap 'exit 143' TERM INT
  cd "$HOME"
  attempt=$(mktemp "${TMPDIR:-/tmp}/mac-backup.XXXXXX")
  if [ -n "$dry_run" ]; then
    say "dry run: nothing is uploaded, removed or recorded"
    waiting=$(obstacle)
    [ -z "$waiting" ] || say "a real run would stop here: $waiting"
    if pgrep -x '(\.restic-wrapped|restic)' > /dev/null; then
      say "a real run would stop here: another backup is running"
    fi
  else
    if ! lock || pgrep -x '(\.restic-wrapped|restic)' > /dev/null; then
      waiting="Another backup was running."
      say "$waiting"
      [ -f "$state/first-run" ] || date +%s > "$state/first-run"
      return 0
    fi
    [ -f "$state/first-run" ] || date +%s > "$state/first-run"
    for set in $sets retention; do
      done_today "$set" || due=1
    done
    [ -n "$due" ] || return 0
    waiting=$(obstacle)
    if [ -n "$waiting" ]; then
      say "$waiting"
      return 0
    fi
    # One quick request finds an expired sign-in before anything else starts.
    if ! rclone lsf --max-depth 1 --contimeout 30s "$remote:Backups/macbook-pro-restic" > "$attempt" 2>&1; then
      cat "$attempt"
      failed drive "$(explain "$attempt")"
      return 1
    fi
    rm -f "$state/failure-drive"
  fi
  for set in $sets; do
    if [ -z "$dry_run" ] && done_today "$set"; then
      continue
    fi
    if [ "$set" = teralizer ] && ! prepare_teralizer; then
      status=1
      continue
    fi
    back_up "$set" || status=1
    [ -z "$stopped" ] || return 0
  done
  # Pruning also deletes what an unfinished upload has already stored, because no
  # snapshot refers to it yet.
  if [ -n "$dry_run" ] || { [ "$status" = 0 ] && ! done_today retention; }; then
    retain || status=1
  fi
  return "$status"
}

command=${1:-}
[ $# = 0 ] || shift
case "$command:$*" in
  run:) run ;;
  run:--dry-run)
    dry_run=1
    run
    ;;
  sign-in:) exec rclone config reconnect "$remote:" ;;
  export-teralizer:)
    if ! lock; then
      echo "mac-backup: a backup is running, try again later" >&2
      exit 1
    fi
    if ! teralizer_container; then
      echo "mac-backup: Teralizer's container is not running" >&2
      exit 1
    fi
    export_teralizer
    ;;
  restic:*) exec restic "$@" ;;
  *)
    echo "usage: mac-backup run [--dry-run] | restic ARGUMENT... | export-teralizer | sign-in" >&2
    exit 64
    ;;
esac
