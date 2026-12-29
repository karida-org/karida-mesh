#!/usr/bin/env bash
# Prints the part of CHANGELOG.md for a version. Stops if tag, pubspec.yaml and
# changelog do not belong together.
#
#   tool/release_notes.sh v0.2.0
set -euo pipefail
cd "$(dirname "$0")/.."

fail() { echo "$1" >&2; exit 1; }

tag="${1:-}"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Give a tag like v0.2.0."
version="$(awk '/^version:/ {print $2; exit}' pubspec.yaml)"
[ "v${version%%+*}" = "$tag" ] || fail "pubspec.yaml has version $version, not $tag."

notes="$(awk -v head="## ${tag#v} " '
  index($0, "## ") == 1 { on = index($0, head) == 1; next }
  on { print }
' CHANGELOG.md)"
[[ "$notes" =~ [^[:space:]] ]] || fail "CHANGELOG.md has nothing under a line like \"## ${tag#v} (2027-01-31)\"."
echo "$notes"
