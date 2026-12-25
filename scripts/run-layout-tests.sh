#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PROJECT="Phone.xcodeproj"
SCHEME="Phone"
DERIVED_DATA="${DERIVED_DATA:-build/DerivedData}"

if [[ "$#" -eq 0 ]]; then
  echo "No alternate simulators were supplied; skipping the layout matrix."
  exit 0
fi

for entry in "$@"; do
  label="${entry%%=*}"
  udid="${entry#*=}"
  if [[ -z "$udid" ]]; then
    continue
  fi

  result="build/results/layout-${label}.xcresult"
  rm -rf "$result"
  mkdir -p build/results

  echo "Running layout smoke test for ${label} (${udid})"
  set -o pipefail
  xcodebuild test-without-building \
    -project "$PROJECT" \
    -scheme "$SCHEME" \
    -destination "platform=iOS Simulator,id=${udid}" \
    -derivedDataPath "$DERIVED_DATA" \
    -only-testing:PhoneUITests/PhoneUITests/testLayoutSmoke \
    -parallel-testing-enabled NO \
    -resultBundlePath "$result" \
    2>&1 | tee "build/layout-${label}.log"
done

