#!/bin/bash
# Adds ios/Runner/Runner.entitlements to an app that was built without
# signing. The export step reads them from there when it signs the app for
# TestFlight. "-" means a signature without a certificate.
set -euo pipefail

app=$1
entitlements="$(dirname "$0")/../ios/Runner/Runner.entitlements"

# Everything inside the app has to be signed before the app itself.
for item in "$app"/Frameworks/*; do
  if [ -e "$item" ]; then
    codesign --force --sign - "$item"
  fi
done
codesign --force --sign - --entitlements "$entitlements" "$app"

if ! codesign -d --entitlements - --xml "$app" | grep -q aps-environment; then
  echo "::error::The app has no push notification entitlement."
  exit 1
fi
