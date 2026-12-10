#!/usr/bin/env sh
# Update the flake inputs of the current flake.
#
# GitHub authentication is optional for the public inputs in this repo, but a
# token avoids API rate limits. The token is read from the sops-managed
# git-credentials secret, falling back to `gh auth token`. A token is only
# passed to Nix when it is actually valid: an empty or revoked token makes Nix
# send a bogus Authorization header, which GitHub answers with HTTP 401.
set -eu

# sops-nix exposes the secret at different locations per platform.
if [ -r /run/secrets/git-credentials ]; then
  store_file=/run/secrets/git-credentials
else
  store_file="${XDG_CONFIG_HOME:-$HOME/.config}/sops-nix/secrets/git-credentials"
fi

extract_token() {
  sed -n 's#^https://[^:]*:\([^@]*\)@github\.com.*#\1#p' "$1" | head -n1
}

token_valid() {
  command -v curl >/dev/null 2>&1 || return 0 # cannot validate, assume usable
  code=$(curl -sS -o /dev/null -w '%{http_code}' \
    -H "Authorization: Bearer $1" https://api.github.com/rate_limit 2>/dev/null || true)
  [ "$code" = "200" ]
}

candidates=""
if [ -r "$store_file" ]; then
  candidates=$(extract_token "$store_file")
fi
if command -v gh >/dev/null 2>&1; then
  gh_token=$(gh auth token 2>/dev/null || true)
  [ -n "$gh_token" ] && candidates="$candidates
$gh_token"
fi

token=""
for candidate in $candidates; do
  if token_valid "$candidate"; then
    token="$candidate"
    break
  fi
done

if [ -n "$token" ]; then
  exec nix flake update --option access-tokens "github.com=$token" "$@"
fi

# No valid token: fall back to anonymous access rather than failing with 401.
execnix flake update "$@"
