#!/usr/bin/env bash
# Prints the CHANGELOG.md section of one version. Fails if there is none.
#
# Usage: scripts/release-notes.sh <version>
set -euo pipefail

notes="$(awk -v version="$1" '
  /^## / { wanted = ($2 == version); next }
  wanted' "$(dirname "$0")/../CHANGELOG.md")"
[ -n "${notes//[[:space:]]/}" ] || { echo "CHANGELOG.md has no notes for $1" >&2; exit 1; }
echo "$notes"
