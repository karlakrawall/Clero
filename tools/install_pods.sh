#!/usr/bin/env bash
# Downloads the iOS packages before the build. The CocoaPods server sometimes
# turns downloads away for a short time ("429: Too Many Requests"), so this
# waits and tries again instead of failing the whole build.
set -uo pipefail

for wait in 60 180 0; do
  if flutter build ios --release --no-codesign --config-only; then
    exit 0
  fi
  if [ "$wait" -gt 0 ]; then
    echo "Downloading the iOS packages failed. Trying again in $wait seconds."
    sleep "$wait"
  fi
done

echo "::error::The iOS packages could not be downloaded after three tries."
exit 1
