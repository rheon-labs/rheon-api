#!/usr/bin/env bash
# Copies Rheon's public partner docs from docs.rheon.io into docs/, unchanged.
# docs.rheon.io/integration/<path> is saved as docs/<path>.
set -euo pipefail

base="https://docs.rheon.io/integration"
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

fetch() {
  mkdir -p "$(dirname "$tmp/$1")"
  curl -fsSL --retry 3 -o "$tmp/$1" "$base/$1"
}

fetch ai/llms.txt
fetch openapi.json
grep -oE "\(${base//./\\.}/[^)[:space:]]+\)" "$tmp/ai/llms.txt" \
  | sed -e "s|^($base/||" -e 's|)$||' | sort -u \
  | while read -r path; do
      [ -f "$tmp/$path" ] || fetch "$path"
    done

rm -rf "$root/docs"
mv "$tmp" "$root/docs"
trap - EXIT
