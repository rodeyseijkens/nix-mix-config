#!/usr/bin/env sh
# Update the flake inputs of the current flake.
#
# GitHub authentication is optional for the public inputs in this repo, but a
# token avoids API rate limits. The token is read from the sops-managed
# git-credentials secret, falling back to `gh auth token`. A token is only
# passed to Nix when it is validated: an empty or revoked token makes Nix
# send a bogus Authorization header, which GitHub answers with HTTP 401.
set -eu

# sops-nix exposes the secret at different locations per platform.
if [ -r /run/secrets/git-credentials ]; then
  secret_file=/run/secrets/git-credentials
else
  secret_file="${XDG_CONFIG_HOME:-$HOME/.config}/sops-nix/secrets/git-credentials"
fi

extract_token() {
  sed -n 's#^https://[^:]*:\([^@]*\)@github\.com.*#\1#p' "$1" | head -n1
}

# Returns 0 only when the token is known to work. When there is no way to
# validate it, fail closed so we never send a bad token.
token_valid() {
  command -v curl >/dev/null 2>&1 || return 1
  http_code=$(curl -sS --max-time 15 -o /dev/null -w '%{http_code}' \
    -H "Authorization: Bearer $1" https://api.github.com/rate_limit 2>/dev/null || true)
  [ "$http_code" = "200" ]
}

token=""

if [ -r "$secret_file" ]; then
  sops_token=$(extract_token "$secret_file" || true)
  if [ -n "$sops_token" ] && token_valid "$sops_token"; then
    token="$sops_token"
  fi
fi

if [ -z "$token" ] && command -v gh >/dev/null 2>&1; then
  gh_token=$(gh auth token 2>/dev/null || true)
  if [ -n "$gh_token" ] && token_valid "$gh_token"; then
    token="$gh_token"
  fi
fi

if [ -n "$token" ]; then
  exec nix flake update --option access-tokens "github.com=$token" "$@"
fi

# No valid token: fall back to anonymous access rather than failing with 401.
# Clear any access-tokens from NIX_CONFIG or nix.conf so a revoked token there
# cannot reintroduce the 401 this script exists to avoid. This is placed before
# "$@" on purpose: nix is last-wins, so an explicit access-tokens passed by the
# caller still takes effect. An empty value yields an empty token list, not a
# bogus Bearer header.
echo "nix-flake-update: no valid GitHub token found; updating anonymously" >&2
exec nix flake update --option access-tokens "" "$@"
