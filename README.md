# Rodey's nix configs

The following machines are being configured:

1. _pingu_: Linux
2. _malus_: MacOS (Darwin)

## Command to install

sudo darwin-rebuild switch --flake .#<host>

## Features

- **Editors**: Helix (default editor), Neovim, micro.
- **Prompt**: starship, themed from the stylix gruvb0x palette (replaced powerlevel10k). Desktop notifications are disabled on macOS because `notify-rust` does not build on aarch64-darwin (NixOS/nixpkgs#160876).
- **Shell**: zsh with config under `~/.config/zsh`, history dedup, `ni`-routed `npm`/`npx`, volta + mise toolchains.
- **Toolchains**: mise manages the global dev tools declared in `modules/home-manager/shared/mise/config.toml`, symlinked writable to `~/.config/mise/config.toml`; `mise-install-pkgs` installs them and `mise use -g` edits the repo. Volta remains available for legacy pins.
- **Terminal multiplexer**: herdr, themed with the Gruvb0x palette. The [codey](https://github.com/rodeyseijkens/codey) review-first sidebar is installed with the `herdr-install-plugins` helper, and `~/.config/codey/config.toml` is managed from this repo.
- **File managers**: yazi, superfile (alias `sf`).
- **VSCode**: settings and keybindings are symlinked from this repo; on macOS they land in `~/Library/Application Support/Code/User`.

Inspiration repos:
[bfpimentel/nixos](https://github.com/bfpimentel/nixos)
[rodeyseijkens/nixos-config](https://github.com/rodeyseijkens/nixos-config)

[Yabai fixes](https://github.com/asmvik/yabai/issues/2686#issuecomment-3678216885)
