{pkgs, ...}: {
  imports = [
    ../common/home-base.nix
    ../features/desktop/aerospace.nix
    ../features/desktop/dev.nix
    ../features/desktop/ghostty.nix
    ../features/desktop/qutebrowser.nix
    ../features/dev.nix
    ../features/rex.nix
  ];

  me = import ./identity.nix;

  # The work-only dashboard launchd runs on this laptop (hosts/darwin/work).
  ai-beacon.url = "http://localhost:8090";

  # Local-only: work agent sessions can hold PHI, so they never sync, not to
  # Atuin's cloud and not to crystalpalace. Leave syncAddress unset.
  atuin.enable = true;

  home = {
    packages = with pkgs; [
      _1password-cli
      acli
      colima
      foot-terminfo
      fzf
      google-cloud-sdk
      gws
      ollama
      opencode
      rtk
    ];

    # sessionVariables = {
    #   AWS_REGION = "us-east-1";
    #   AWS_PROFILE = "";
    # };
  };

  # Copy, not symlink: Spotlight and Launchpad don't index symlinked apps, so a
  # linked Obsidian.app can't be found from the Mac's launchers.
  targets.darwin = {
    copyApps.enable = true;
    linkApps.enable = false;
  };

  # Obsidian rewrites appearance.json in place, replacing HM's symlink with a
  # plain file that blocks the next switch.
  home.file."Documents/vault/work/.obsidian/appearance.json".force = true;

  programs = {
    obsidian = {
      enable = true;
      vaults.work.target = "Documents/vault/work";
    };

    nixvim = {
      imports = [../features/nixvim/obsidian.nix];
      plugins.obsidian.settings.workspaces = [
        {
          name = "work";
          path = "~/Documents/vault/work";
        }
      ];
    };
  };
}
