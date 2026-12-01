#!/usr/bin/env bash
# Run locally with gh authenticated as the repository owner. Never commit keys or tokens.
set -euo pipefail
umask 077
repo=z2846852/aw-android
dir="${HOME}/.config/activitywatch-personal-signing"
mkdir -p "$dir"
chmod 700 "$dir"
for tool in gh keytool openssl base64; do command -v "$tool" >/dev/null || { echo "Missing $tool"; exit 1; }; done
gh auth status
key="$dir/activitywatch.p12"
pass="$dir/password"
if [[ ! -s "$key" && ! -s "$pass" ]]; then
  if gh secret list --repo "$repo" | grep -q '^AW_SIGNING_'; then
    echo "Signing secrets already exist. Restore the original local key and password; do not rotate them."
    exit 1
  fi
  openssl rand -hex 24 > "$pass"
  export AW_KEY_PASS="$(cat "$pass")"
  keytool -genkeypair -keystore "$key" -storetype PKCS12 -alias activitywatch \
    -storepass:env AW_KEY_PASS -keypass:env AW_KEY_PASS -keyalg RSA -keysize 3072 \
    -validity 10000 -dname "CN=ActivityWatch Personal"
fi
test -s "$key" && test -s "$pass"
export AW_KEY_PASS="$(cat "$pass")"
cert=$(keytool -exportcert -alias activitywatch -keystore "$key" -storepass:env AW_KEY_PASS | openssl dgst -sha256 -r | cut -d' ' -f1)
test "${#cert}" -eq 64
base64 < "$key" | tr -d '\n' | gh secret set AW_SIGNING_KEY_B64 --repo "$repo"
gh secret set AW_SIGNING_PASSWORD --repo "$repo" < "$pass"
printf '%s' "$cert" | gh secret set AW_SIGNING_CERT_SHA256 --repo "$repo"
unset AW_KEY_PASS
echo "Signing key and password are stored in $dir. Back them up securely."
echo "Create a fine-grained PAT with Contents: Read-only for z2846852/mykit only."
read -rsp "My Kit read token: " token
echo
test -n "$token"
printf '%s' "$token" | gh secret set MYKIT_READ_TOKEN --repo "$repo"
unset token
gh workflow run build.yml --repo "$repo" --ref master
