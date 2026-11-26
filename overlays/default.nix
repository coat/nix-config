{inputs}: rec {
  # Reusable custom packages, from github:coat/nur-packages.
  nur-packages = inputs.nur-packages.overlays.default;

  # Custom packages from ../pkgs that only make sense in this config.
  additions = final: prev:
    import ../pkgs {pkgs = final;};

  # Pinned or overridden upstream packages. Add overrides here with a comment
  # saying when they can be dropped.
  modifications = final: prev: {
    # 7-Zip's unfree RAR codecs instead of unar, matching the upstream image.
    romarr = prev.romarr.override {withUnfreeRar = true;};
  };

  herdr = inputs.herdr.overlays.default;

  # Composed in order, so modifications sees nur-packages in prev.
  all = inputs.nixpkgs.lib.composeManyExtensions [
    nur-packages
    additions
    modifications
    herdr
  ];
}
