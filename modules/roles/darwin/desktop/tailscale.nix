{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (import ../../../shared) tailnetDnsDomain;
  cfg = config.services.tailscale;
  tailscaleSetAfterLogin = pkgs.tailscale-set-after-login.override { tailscale = cfg.package; };
  home = config.users.users.${config.host.username}.home;
  # One public key per source device. Remove a line and reactivate to revoke
  # that device alone.
  korolevKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOdM+z+Cp2wKP0mXqJgBHQqaA/Qbf1x9w8/cDSWQNo9l korolev-windows";
  desktopKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINWLBTdI4Xne2yIL9X+8bzmiKhVFRrrjbpBW0k6u1RlJ desktop";
  iphoneKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFmOWAGhVAtrUo22w4JO3PEjnwyOSFjHqApJm6oUJIQx iphone-14-pro";
  # Korolev's native Windows user administers the Mac and needs a terminal for
  # sudo prompts. The daemon denies forwarding and tunnels to every key.
  authorizedKeys = pkgs.writeText "macbook-pro-tailnet-authorized-keys" ''
    ${korolevKey}
  '';
  authorizedKeysDirectory = "/var/lib/tailnet-sshd/authorized_keys";
  authorizedKeysFile = "${authorizedKeysDirectory}/${config.host.username}";
  # Keys that may open the Mac's Tern sessions. They grant no SSH access.
  ternKeys = pkgs.writeText "macbook-pro-tern-remote-authorized-keys" ''
    ${korolevKey}
    ${desktopKey}
    ${iphoneKey}
  '';
  ternKeysDirectory = "/var/lib/tern-remote/authorized_keys";
  ternKeysFile = "${ternKeysDirectory}/${config.host.username}";
  # `tern remote serve --listen` takes only an IP literal. Exit without an
  # address so launchd retries instead of listening anywhere else.
  ternRemote = pkgs.writeShellScript "tern-remote" ''
    set -eu
    address=$(${lib.getExe' cfg.package "tailscale"} ip -4)
    case "$address" in
      100.*) ;;
      *) echo "no tailnet IPv4 address" >&2; exit 1 ;;
    esac
    exec /Applications/Tern.app/Contents/MacOS/tern remote serve --user \
      --listen "$address:8376" --relay none --authorized-keys ${ternKeysFile}
  '';
in
{
  options.services.tailscale.extraSetFlags = lib.mkOption {
    description = "Extra flags to pass to {command}`tailscale set`.";
    type = lib.types.listOf lib.types.str;
    default = [ ];
    example = [ "--advertise-exit-node" ];
  };

  config = {
    services.tailscale = {
      enable = true;
      extraSetFlags = [ "--ssh=false" ];
    };

    # Apple's socket-activated listener does not honor ListenAddress.
    services.openssh = {
      enable = false;
      hostKeys = [
        {
          type = "ed25519";
          path = "/etc/ssh/ssh_host_ed25519_key";
        }
      ];
    };

    # OpenSSH canonicalizes this path before applying StrictModes. Copy the
    # public key outside the group-writable Nix store before launchd reloads.
    system.activationScripts.extraActivation.text = ''
      /usr/bin/install -d -o root -g wheel -m 0755 \
        /var/lib/tailnet-sshd ${authorizedKeysDirectory}
      /usr/bin/install -o root -g wheel -m 0444 \
        ${authorizedKeys} ${authorizedKeysFile}
      /usr/bin/install -d -o root -g wheel -m 0755 \
        /var/lib/tern-remote ${ternKeysDirectory}
      /usr/bin/install -o root -g wheel -m 0444 \
        ${ternKeys} ${ternKeysFile}
    '';

    environment.etc."ssh/sshd_config_tailnet".text = ''
      ListenAddress ${config.host.name}.${tailnetDnsDomain}
      HostKey /etc/ssh/ssh_host_ed25519_key
      AuthorizedKeysFile ${authorizedKeysFile}
      StrictModes yes
      UsePAM yes
      AuthenticationMethods publickey
      PubkeyAuthentication yes
      PasswordAuthentication no
      KbdInteractiveAuthentication no
      PermitRootLogin no
      AllowUsers ${config.host.username}
      DisableForwarding yes
      PermitTunnel no
    '';

    launchd.daemons.tailnet-sshd.serviceConfig = {
      ProgramArguments = [
        "/usr/sbin/sshd"
        "-D"
        "-f"
        (toString config.environment.etc."ssh/sshd_config_tailnet".source)
      ];
      RunAtLoad = true;
      KeepAlive = true;
    };

    launchd.user.agents.tern-remote.serviceConfig = {
      ProgramArguments = [ "${ternRemote}" ];
      RunAtLoad = true;
      KeepAlive = true;
      ThrottleInterval = 30;
      StandardErrorPath = "${home}/Library/Logs/tern-remote.log";
    };

    launchd.daemons.tailscaled-set = lib.mkIf (cfg.extraSetFlags != [ ]) {
      serviceConfig = {
        ProgramArguments = [ (lib.getExe tailscaleSetAfterLogin) ] ++ cfg.extraSetFlags;
        RunAtLoad = true;
        KeepAlive.SuccessfulExit = false;
      };
    };
  };
}
