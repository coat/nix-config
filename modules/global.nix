# Every clan machine (imported by mkMachine in clan.nix).
{pkgs, ...}: {
  imports = [
    ./base.nix
    ./zerotier-hosts.nix
  ];

  environment.systemPackages = [pkgs.ghostty.terminfo];

  programs.fuse.userAllowOther = true;

  services = {
    resolved.settings.Resolve.MulticastDNS = "no";

    avahi = {
      enable = true;
      nssmdns4 = true;
      settings.publish = {
        disable-publishing = false;
        publish-addresses = true;
      };
    };

    openssh.extraConfig = ''
      AcceptEnv COLORTERM
    '';
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  nix.optimise.automatic = true;

  console.keyMap = "emacs2";
}
