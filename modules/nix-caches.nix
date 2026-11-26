# Binary caches for every NixOS and darwin system. Works with both, since
# nix.settings has the same shape in NixOS and nix-darwin.
{
  nix.settings = {
    # github:coat/nur-packages, pushed by its CI.
    substituters = ["https://coat.cachix.org"];
    trusted-public-keys = ["coat.cachix.org-1:ff9FjQdQ5ZnE9B6imBV5Y4Q5XuCDiTo7TRMbeb9jEqw="];
  };
}
