{pkgs, ...}: {
  imports = [
    ./agentrun.nix
    ./ai-beacon-cleanup.nix
    ./antigravity.nix
    ./atuin.nix
    ./direnv.nix
    ./git.nix
    ./herdr.nix
    ./nixvim
    ./tmux.nix
    ./zsh.nix
  ];

  programs = {
    btop = {
      enable = true;
      settings = {
        vim_keys = true;
        clock_format = "";
      };
    };
    fd.enable = true;
    ripgrep.enable = true;
    starship.enable = true;

    fzf = {
      enable = true;
      defaultCommand = "fd -H -E .git --type f";
      changeDirWidget.command = "fd --type d";
      fileWidget.command = "fd --type f";
      historyWidget.options = [
        "--sort"
        "--exact"
      ];
    };

    keychain = {
      enable = true;
      enableZshIntegration = true;
      keys = ["id_ed25519"];
      extraFlags = ["--quiet"];
    };
  };

  home = {
    packages = with pkgs; [
      comma
      home-manager
    ];
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";
}
