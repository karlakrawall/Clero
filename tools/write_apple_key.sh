#!/usr/bin/env bash
# Writes the App Store Connect key from the ASC_KEY_P8 secret to the given file.
# Accepts a key that lost its line breaks or its BEGIN and END lines when it was
# pasted, and explains what is wrong with any other value without printing it.
set -euo pipefail

for name in ASC_KEY_ID ASC_ISSUER_ID ASC_KEY_P8 APPLE_TEAM_ID; do
  if [ -z "${!name:-}" ]; then
    echo "::error::The secret $name is missing from the testflight environment."
    exit 1
  fi
done

body=$(printf '%s' "$ASC_KEY_P8" \
  | sed -E 's/-----(BEGIN|END) PRIVATE KEY-----//g; s/\\n//g' \
  | tr -d '[:space:]')

umask 077
{
  echo "-----BEGIN PRIVATE KEY-----"
  printf '%s\n' "$body" | fold -w 64
  echo "-----END PRIVATE KEY-----"
} > "$1"

if ! openssl pkey -in "$1" -noout 2>/dev/null; then
  rm -f "$1"
  echo "::error::ASC_KEY_P8 is not a valid key. It must hold the full text of the AuthKey_XXXXXXXXXX.p8 file."
  exit 1
fi
