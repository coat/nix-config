{
  imports = [
    ../common/home-base.nix
    ../features/dev.nix
    ../features/desktop/dev.nix
    ../features/rex.nix
  ];

  me = import ./identity.nix;
}
