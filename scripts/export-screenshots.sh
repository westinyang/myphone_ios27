#!/usr/bin/env bash
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

mkdir -p build/screenshots

shopt -s nullglob
for result in build/results/*.xcresult; do
  label="$(basename "$result" .xcresult)"
  output="build/screenshots/$label"
  mkdir -p "$output"

  # Xcode 16 and later expose attachment export as a dedicated subcommand.
  if ! xcrun xcresulttool export attachments \
    --path "$result" \
    --output-path "$output" \
    >/dev/null 2>&1; then
    echo "Attachment export did not complete for $label; the xcresult bundle is still uploaded." >&2
  fi
done

find build/screenshots -type f -print || true
exit 0

