{
  pkgs,
  inputs,
  ...
}: let
  # tomm/vim-ez80 (a fork of samsaga2/vim-z80) isn't in nixpkgs. It's a pure
  # Vimscript plugin - ftdetect, ftplugin, syntax - so there's no build step.
  vim-ez80 = pkgs.vimUtils.buildVimPlugin {
    name = "vim-ez80";
    src = inputs.vim-ez80;
    # syntax/ez80.vim runs global `set ts=8` / `set sw=8` / `set isk=...`.
    # Syntax loads after the modeline's ft= fires, so these clobber the
    # file's own indent settings (sw=8 + smarttab overrides varsofttabstop,
    # ts=8 re-renders literal tabs) and leak into every other buffer.
    # Drop the indent widths and make iskeyword buffer-local.
    #
    # ftplugin/ez80.vim is really an indent script (it sets b:did_indent)
    # that indents every non-label line, blank ones included. It's replaced
    # by indent/ez80.lua below; left in place it would win the b:did_indent
    # race and ours would never load.
    postPatch = ''
      sed -i \
        -e '/^set ts=8$/d' \
        -e '/^set sw=8$/d' \
        -e 's/^set isk=/setlocal isk=/' \
        syntax/ez80.vim
      rm ftplugin/ez80.vim
    '';
  };
in {
  extraPlugins = [vim-ez80];

  files."ftplugin/ez80.lua".localOpts = {
    # The plugin never sets `commentstring`, so Neovim's native `gc`/`gcc`
    # (and ts-comments, which falls back to it) have nothing to comment with.
    # ez80 comments are `;`-prefixed.
    commentstring = "; %s";
    # Columns: instruction at 2, operands at 10, comments at 16.
    expandtab = true;
    varsofttabstop = "2,10,16";
    # One indent level = the first varsofttabstop stop.
    shiftwidth = 2;
  };

  extraFiles = {
    "lua/ez80/indent.lua".source = ./ez80-indent.lua;
    "indent/ez80.lua".text = ''
      if vim.b.did_indent then
        return
      end
      vim.b.did_indent = true
      vim.bo.indentexpr = "v:lua.require'ez80.indent'.get()"
      -- `*` re-indents before the key is inserted, so a <Tab> after an
      -- opcode measures its varsofttabstop from the corrected column.
      vim.bo.indentkeys = "!^F,o,O,<:>,*<Space>,*<Tab>,*<CR>"
      vim.b.undo_indent = "setlocal indentexpr< indentkeys<"
    '';
  };
}
