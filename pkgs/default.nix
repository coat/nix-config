# Packages that only make sense in this config. Reusable ones live in
# github:coat/nur-packages.
{
  pkgs ? import <nixpkgs> {},
  ...
}: {
  pair-invite = pkgs.callPackage ./pair-invite {};
}
