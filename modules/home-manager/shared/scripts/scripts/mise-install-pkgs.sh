#!/usr/bin/env bash

# Install the global tools declared in ~/.config/mise/config.toml.
#
# That file is managed declaratively by home-manager (see
# modules/home-manager/shared/zsh/zsh.nix, programs.mise.globalConfig) and is a
# read-only store symlink, so tools are declared there rather than added with
# `mise use -g`. This helper just materialises them.
set -euo pipefail

mise install

# Some npm packages (e.g. @biomejs/biome) ship native bindings that pnpm blocks
# by default. If an install fails with a build-approval error, run:
#   pnpm approve-builds
# and approve the listed packages, then re-run this script.
