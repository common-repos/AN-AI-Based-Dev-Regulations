#!/usr/bin/env bash
# Commits a platform's put-together release and tags it, locally. The commit has no parent
# and holds only what a project receives, so projects read a tag without knowing how this
# repository is laid out.
#
# Usage: scripts/tag-release.sh <platform> <tag>
set -euo pipefail
cd "$(dirname "$0")/.."

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
scripts/build-release.sh "$1" "$TMP/release"
git_dir="$(git rev-parse --absolute-git-dir)"
export GIT_INDEX_FILE="$TMP/index"
git --git-dir="$git_dir" --work-tree="$TMP/release" add --all --force .
tree="$(git --git-dir="$git_dir" write-tree)"
commit="$(git commit-tree "$tree" -m "$2, from $(git rev-parse HEAD)")"
git tag "$2" "$commit"
