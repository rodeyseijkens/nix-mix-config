{
  inputs,
  lib,
  ...
}: {
  nixpkgs.overlays = [
    inputs.gen-commit.overlays.default
    (final: prev:
      lib.optionalAttrs prev.stdenv.hostPlatform.isDarwin {
        # notify-rust does not build on aarch64-darwin; starship marks it
        # optional for this reason (NixOS/nixpkgs#160876).
        starship = prev.starship.overrideAttrs (o: {
          cargoBuildFlags = (o.cargoBuildFlags or []) ++ ["--no-default-features" "--features" "battery"];
          doCheck = false;
        });
      })
  ];
}
