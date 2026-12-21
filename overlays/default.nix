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

    # Sprites 2 organizations need flyctl 0.5.34 or later. Drop once nixpkgs
    # has that.
    flyctl = prev.flyctl.overrideAttrs (old: rec {
      version = "0.5.38";
      src = old.src.override {
        rev = "v${version}";
        hash = "sha256-mtD0NLBzQhY1qVykbgmaoCdgWhBECJbwRTIwDDa4u7s=";
      };
      vendorHash = "sha256-uDPfmp5kYmb8jGjE0CO9wu62Wp15r8LGZTEwmUqdOrg=";
      ldflags = map (builtins.replaceStrings [old.version] [version]) old.ldflags;
      # The Go test suite takes many minutes.
      doCheck = false;
    });
  };

  # Composed in order, so modifications sees nur-packages in prev.
  all = inputs.nixpkgs.lib.composeManyExtensions [
    nur-packages
    additions
    modifications
  ];
}
