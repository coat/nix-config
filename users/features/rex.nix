{
  inputs,
  lib,
  pkgs,
  ...
}: let
  # Same prefix as tmux (shortcut = "a") and herdr (prefix = "ctrl+a").
  prefix = "ctrl+a";
  bind = key: action: args:
    "rex.bind(${builtins.toJSON "${prefix}>${key}"}, ${builtins.toJSON action}"
    + lib.optionalString (args != {}) ", { ${lib.concatStringsSep ", " (lib.mapAttrsToList (k: v: "${k} = ${builtins.toJSON v}") args)} }"
    + ")";
in {
  imports = [inputs.rex.homeManagerModules.default];

  programs.rex = {
    enable = true;

    # On macOS the Rex app ships the server and the `rex` CLI and updates
    # itself; the flake's darwin package is only a CLI binary, which could
    # drift from the app's server version. Without a package the module
    # installs nothing and only writes init.lua, so terminfo and the ssh
    # guard come from running `rex terminfo setup` once instead.
    package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;

    config = lib.concatLines [
      "-- Managed by home-manager (users/features/rex.nix). Run `rex config reload` after a switch."
      ""
      "-- tmux"
      (bind prefix "pane.send_key" {key = prefix;})
      (bind "shift+\\" "pane.split" {direction = "right";})
      (bind "-" "pane.split" {direction = "down";})
      (bind "c" "client.tab.new" {})
      ""
      "-- herdr"
      (bind ";" "session.previous" {})
      (bind "'" "session.next" {})
      (bind "shift+," "client.tab.move" {direction = "backward";})
      (bind "shift+." "client.tab.move" {direction = "forward";})
    ];
  };

  # On Linux, a systemd user service keeps the server up (the Mac app runs its
  # own). It needs lingering, set in each user's nixos.nix, to outlive logout.
  # A switch never restarts it: run `systemctl --user restart rex` to upgrade.
  services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

  # nix-darwin resets PATH when each shell starts, hiding the rex binary the
  # Rex terminal points REX_BIN_DIR at. Rex's docs say not to use
  # home.sessionPath: outside Rex the variable is empty.
  programs.zsh.initContent = lib.mkAfter ''
    if [ -n "$REX_BIN_DIR" ]; then
      export PATH="$REX_BIN_DIR:$PATH"
    fi
  '';
}
