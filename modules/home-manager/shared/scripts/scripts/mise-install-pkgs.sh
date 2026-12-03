#!/usr/bin/env bash

# Install the global tools declared in ~/.config/mise/config.toml.
#
# That file lives in this repo at modules/home-manager/shared/mise/config.toml
# and is symlinked out of the Nix store by home-manager, so it stays writable
# and `mise use -g` edits the repo. This helper just materialises the tools.
set -euo pipefail

mise install

# Some npm packages (e.g. @biomejs/biome) ship native bindings that pnpm blocks
# by default. If an install fails with a build-approval error, run:
#   pnpm approve-builds
# and approve the listed packages, then re-run this script.
