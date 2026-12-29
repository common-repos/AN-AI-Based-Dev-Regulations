#!/usr/bin/env bash
# Prints the changelog section of one version of a platform. Fails if there is none.
#
# Usage: scripts/release-notes.sh <platform> <version>
set -euo pipefail

notes="$(awk -v version="$2" '
  /^## / { wanted = ($2 == version); next }
  wanted' "$(dirname "$0")/../platforms/$1/CHANGELOG.md")"
[ -n "${notes//[[:space:]]/}" ] || { echo "platforms/$1/CHANGELOG.md has no notes for $2" >&2; exit 1; }
echo "$notes"
