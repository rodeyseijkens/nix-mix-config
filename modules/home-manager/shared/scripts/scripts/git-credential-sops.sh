#!/usr/bin/env sh
# Read-only git credential helper backed by the sops-managed git-credentials secret.
set -eu

# sops-nix exposes the secret at different locations per platform.
if [ -r /run/secrets/git-credentials ]; then
  store_file=/run/secrets/git-credentials
else
  store_file="${XDG_CONFIG_HOME:-$HOME/.config}/sops-nix/secrets/git-credentials"
fi

action="${1:-}"

case "$action" in
  get)
    if [ -r "$store_file" ]; then
      git credential-store --file "$store_file" get
    fi
    ;;
  store|erase)
    # Read-only helper: secrets are managed by sops-nix, not written by git.
    exit 0
    ;;
  *)
    exit 0
    ;;
esac
