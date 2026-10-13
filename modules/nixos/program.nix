{...}: {
  programs.dconf.enable = true;
  programs.zsh.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
    # pinentryFlavor = "";
  };
  programs.nix-ld.enable = true;
  # Keep the nixpkgs curated default for `programs.nix-ld.libraries`
  # (libstdc++, openssl, zlib, curl, ...). Prebuilt Rust/Node binaries such as
  # biome and native npm addons need them; overriding with an empty list strips
  # them and breaks those tools.
}
