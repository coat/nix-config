{pkgs, ...}: {
  stylix = {
    enable = true;

    # Stylix master lags nixpkgs-unstable after a NixOS branch-off and warns
    # that its release (26.11) differs from NixOS/HM (27.05).
    enableReleaseChecks = false;

    base16Scheme = "${pkgs.base16-schemes}/share/themes/eighties.yaml";
    polarity = "dark";

    fonts = with pkgs; {
      serif.package = alegreya;
      serif.name = "Alegreya";

      sansSerif.package = fira-sans;
      sansSerif.name = "Fira Sans";

      monospace.package = nerd-fonts.iosevka;
      monospace.name = "Iosevka Nerd Font";

      sizes.terminal = 12;
    };
  };
}
