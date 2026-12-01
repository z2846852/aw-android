#!/usr/bin/env bash
# Only the private My Kit read token is secret. Do not commit it.
set -euo pipefail
repo=z2846852/aw-android
command -v gh >/dev/null || { echo "Install GitHub CLI first"; exit 1; }
gh auth status
echo "Create a fine-grained PAT with Contents: Read-only for z2846852/mykit only."
read -rsp "My Kit read token: " token
echo
test -n "$token"
printf '%s' "$token" | gh secret set MYKIT_READ_TOKEN --repo "$repo"
unset token
gh workflow run build.yml --repo "$repo" --ref master
