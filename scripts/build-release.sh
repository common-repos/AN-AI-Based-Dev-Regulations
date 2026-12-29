#!/usr/bin/env bash
# Puts together what a project receives of one platform: the shared rules and files with the
# platform's own. The result is the layout that `regulations.sh update` reads.
#
# Usage: scripts/build-release.sh <platform> <empty or new folder>
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
source="$root/platforms/$1"
target="$2"

[ -f "$source/rules.md" ] || { echo "platforms/$1/rules.md is missing" >&2; exit 1; }
mkdir -p "$target/rules"
[ -z "$(find "$target" -type f)" ] || { echo "$target is not empty" >&2; exit 1; }

# A file has one home: a platform adds files, it never replaces a shared one.
while IFS= read -r path; do
  [ ! -e "$root/files/$path" ] || { echo "platforms/$1/files/$path is a shared file already" >&2; exit 1; }
done < <(cd "$source/files" && find . -type f | sed 's#^\./##')

cp -R "$root/files" "$target/files"
cp -R "$source/files/." "$target/files/"
cp "$root/rules/common.md" "$target/rules/common.md"
cp "$source/rules.md" "$target/rules/$1.md"
cp "$source/VERSION" "$source/CHANGELOG.md" "$target/"
