# System account. Groups and the password come from the clan `users`
# instance in clan.nix.
{
  config,
  pkgs,
  ...
}: let
  sshKeys = import ../../lib/ssh-keys.nix;
in {
  imports = [
    ../../modules/agentrun-token.nix
  ];

  # AgentRun CLI + skill against the shared server on crystalpalace
  # (modules/agentrun.nix). By hostname rather than a .local name: mDNS
  # only works on the home LAN, while the hostname resolves over ZeroTier
  # everywhere (modules/zerotier-hosts.nix) and to itself on crystalpalace.
  clan.core.vars.generators.agentrun-token.files.token.owner = "sadbeast";
  home-manager.users.sadbeast.agentrun = {
    url = "http://crystalpalace:7340/v2";
    tokenFile = config.clan.core.vars.generators.agentrun-token.files.token.path;
  };

  # Shell history and agent threads, synced through crystalpalace
  # (modules/atuin-server.nix), by hostname for the same reason.
  home-manager.users.sadbeast.atuin = {
    enable = true;
    syncAddress = "http://crystalpalace:8888";
  };

  users.users.sadbeast = {
    isNormalUser = true;
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = sshKeys.sadbeast;
    # Keeps user services (the Rex server) running after logout.
    linger = true;
    # Rootless podman/docker.
    subUidRanges = [
      {
        startUid = 100000;
        count = 65536;
      }
    ];
    subGidRanges = [
      {
        startGid = 100000;
        count = 65536;
      }
    ];
  };
}
