{
  config,
  lib,
  ...
}: let
  repoPath = "${config.home.homeDirectory}/nix-config";
in {
  programs.mise = {
    enable = true;
    enableZshIntegration = true;
  };

  # Writable mise config: link out of the Nix store into the repo so
  # `mise use -g` updates modules/home-manager/shared/mise/config.toml instead
  # of failing on a read-only store symlink.
  xdg.configFile."mise/config.toml".source = lib.mkForce (
    config.lib.file.mkOutOfStoreSymlink "${repoPath}/modules/home-manager/shared/mise/config.toml"
  );

  home.sessionVariables = {
    MISE_NPM_PACKAGE_MANAGER = "pnpm";
    # mise forces all_compile=true on NixOS/Alpine by default, which builds
    # Node/Python/etc. from source on every install. Force prebuilt binaries
    # so installs stay fast and don't need a C toolchain.
    MISE_ALL_COMPILE = "0";
  };
}
