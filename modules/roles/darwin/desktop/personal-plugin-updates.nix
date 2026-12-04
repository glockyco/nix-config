{ config, pkgs, ... }:
let
  home = config.users.users.${config.host.username}.home;
  log = "${home}/Library/Logs/personal-plugin-upgrade.log";
  plugins =
    (builtins.fromTOML (builtins.readFile ../../../../home/.chezmoidata/omp.toml)).omp.plugins;
  quote = pkgs.lib.escapeShellArg;
  forPlugins = render: pkgs.lib.concatMapStringsSep "\n    " render plugins;
  runner = pkgs.writeShellScript "personal-plugin-upgrade" ''
    set -eu
    export HOME=${quote home}
    export PATH="$HOME/.local/bin:${
      pkgs.lib.makeBinPath [
        pkgs.gh
        pkgs.git
      ]
    }:/usr/bin:/bin:/usr/sbin:/sbin"
    export GIT_TERMINAL_PROMPT=0
    export GIT_SSH_COMMAND="ssh -o BatchMode=yes"
    export FORCE_COLOR=0
    omp="$HOME/Library/Application Support/Tern/omp/bin/omp"
    echo "$(date -u '+%Y-%m-%dT%H:%M:%SZ') personal plugin update starting"
    finish() {
      result=$?
      echo "$(date -u '+%Y-%m-%dT%H:%M:%SZ') personal plugin update finished: $result"
    }
    trap finish EXIT

    run_command() {
      local status
      if ${pkgs.coreutils}/bin/timeout --kill-after=1s 300s "$@" < /dev/null; then
        return 0
      else
        status=$?
      fi
      if (( status == 124 || status == 137 )); then
        printf 'Command timed out: %s\n' "$*" >&2
      else
        printf 'Command failed (exit %s): %s\n' "$status" "$*" >&2
      fi
      return "$status"
    }

    check_git_auth() {
      local url="https://github.com/$1"
      if ! run_command ${pkgs.git}/bin/git ls-remote --exit-code "$url" HEAD; then
        printf 'Git cannot read %s: run gh auth login -h github.com --web\n' "$url"
      fi
    }

    declare -A registered=()
    parse_marketplaces() {
      local line name header=0
      local row='^[[:blank:]]+([^[:blank:]]+)[[:blank:]]{2,}([^[:blank:]]+)[[:blank:]]*$'
      if [[ "$1" == $'No marketplaces configured\n\nAdd one with: omp plugin marketplace add <source>' ]]; then
        return 0
      fi
      while IFS= read -r line; do
        if [[ "$line" == 'Configured Marketplaces:' ]] && (( ! header )); then
          header=1
        elif [[ "$line" =~ ^[[:blank:]]*$ ]]; then
          continue
        elif (( header )) && [[ "$line" =~ $row ]]; then
          name="''${BASH_REMATCH[1]}"
          [[ -z "''${registered[$name]+present}" ]] || return 1
          registered["$name"]="''${BASH_REMATCH[2]}"
        else
          return 1
        fi
      done <<< "$1"
      (( header ))
    }

    declare -a refreshed=()
    refresh_plugin() {
      local marketplace="$1" source="$2" plugin="$3" actual
      actual="''${registered[$marketplace]-}"
      if [[ -z "$actual" ]]; then
        printf 'Marketplace %s is not registered: run omp plugin marketplace add %s\n' "$marketplace" "$source"
        failed=1
      elif [[ "$actual" != "$source" ]]; then
        printf 'Marketplace %s is registered as %s, declared %s: run omp plugin marketplace remove %s && omp plugin marketplace add %s\n' \
          "$marketplace" "$actual" "$source" "$marketplace" "$source"
        failed=1
      elif run_command "$omp" plugin marketplace update "$marketplace"; then
        refreshed+=("$plugin")
      else
        failed=1
      fi
    }

    declare -A upgrades=()
    parse_upgrades() {
      local line
      local row='^\[dry-run\] Would upgrade ([a-zA-Z0-9.-]+@[a-zA-Z0-9.-]+) \((user|project)\): [^[:space:]]+ -> [^[:space:]]+$'
      [[ "$1" == '[dry-run] All marketplace plugins are up to date' ]] && return 0
      while IFS= read -r line; do
        [[ "$line" =~ $row ]] || return 1
        if [[ "''${BASH_REMATCH[2]}" == user ]]; then
          upgrades["''${BASH_REMATCH[1]}"]=1
        fi
      done <<< "$1"
    }

    ${forPlugins ({ source, ... }: "check_git_auth ${quote source}")}

    if ! listing=$(run_command "$omp" plugin marketplace list) || ! parse_marketplaces "$listing"; then
      echo "Cannot read omp plugin marketplace list"
      exit 1
    fi

    failed=0
    ${forPlugins (
      {
        marketplace,
        source,
        plugin,
      }:
      "refresh_plugin ${quote marketplace} ${quote source} ${quote plugin}"
    )}

    if [[ -n "''${refreshed[0]-}" ]]; then
      # A named upgrade force-reinstalls. Only target user upgrades from OMP's preview.
      if ! preview=$(run_command "$omp" plugin upgrade --dry-run); then
        exit 1
      fi
      printf '%s\n' "$preview"
      if ! parse_upgrades "$preview"; then
        echo "Cannot read omp plugin upgrade --dry-run"
        exit 1
      fi
      for plugin in "''${refreshed[@]}"; do
        if [[ -n "''${upgrades[$plugin]-}" ]] &&
          ! run_command "$omp" plugin upgrade --scope user "$plugin"; then
          failed=1
        fi
      done
    fi
    exit "$failed"
  '';
in
{
  launchd.user.agents.personal-plugin-upgrade.serviceConfig = {
    ProgramArguments = [ "${runner}" ];
    RunAtLoad = true;
    StartInterval = 3600;
    ProcessType = "Background";
    LimitLoadToSessionType = "Aqua";
    StandardOutPath = log;
    StandardErrorPath = log;
  };
}
