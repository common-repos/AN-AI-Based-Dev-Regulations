#!/usr/bin/env bash
# Keeps this project's copy of the shared development rules.
#
#   regulations.sh check             the copied files are complete and unedited, and
#                                    CLAUDE.md loads the rules. Works offline.
#   regulations.sh update [version]  installs a release, by default the newest one.
#   regulations.sh files             lists the copied files.
#
# The lock file beside this script names the platform, the installed version and a
# checksum of every copied file. This script is itself a copied file: change it in the
# regulations repository.
#
# REGULATIONS_URL    the address to fetch from, instead of GitHub over HTTPS
# REGULATIONS_NOTES  a file to write the release notes of an update to
set -euo pipefail

DIR=".ai/regulations"
LOCK="$DIR/lock"
cd "$(dirname "${BASH_SOURCE[0]}")/../.."

die() {
  echo "regulations: $*" >&2
  exit 1
}

setting() { # <name>
  sed -n "s/^$1=//p" "$LOCK"
}

managed_files() { # [lock file]
  sed -n 's/^[0-9a-f]\{64\}  //p' "${1:-$LOCK}"
}

hash_of() { # <file>
  if command -v sha256sum >/dev/null; then sha256sum <"$1"; else shasum -a 256 <"$1"; fi |
    cut -d ' ' -f 1
}

# Prints a line for each copied file that is missing or edited.
changed_files() {
  local path
  while IFS= read -r path; do
    if [ ! -f "$path" ]; then
      echo "missing: $path"
    elif ! grep -qxF "$(hash_of "$path")  $path" "$LOCK"; then
      echo "edited:  $path"
    fi
  done < <(managed_files)
}

cmd_check() {
  local problems managed path platform
  managed="$(managed_files)"
  platform="$(setting platform)"
  problems="$(changed_files)"

  while IFS= read -r path; do
    [ "$path" = "$LOCK" ] || grep -qxF "$path" <<<"$managed" ||
      problems="$problems
unknown: $path"
  done < <(find "$DIR" -type f)

  for path in "$DIR/common.md" "$DIR/$platform.md"; do
    [ -f "$path" ] || continue
    grep -qxF "@$path" CLAUDE.md 2>/dev/null ||
      problems="$problems
not loaded: CLAUDE.md needs the line @$path"
  done

  if [ -n "$problems" ]; then
    echo "$problems" | sed '/^$/d' >&2
    die "the copied rules are not as released. Undo the edit, or change the rule in $(setting repo). Project rules belong in AGENTS.md."
  fi
  echo "Regulations $platform-v$(setting version): complete and unedited."
}

newest_version() { # <url> <platform>
  git ls-remote --tags --refs --sort=-version:refname "$1" "refs/tags/$2-v*" |
    sed -n "s#.*refs/tags/$2-v\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)\$#\1#p" | sed -n 1p
}

# Refuses a release that could write outside the places it is meant for.
check_release() { # <folder>
  [ -f "$1/$DIR/common.md" ] || die "the release has no $DIR/common.md"
  [ -z "$(find "$1" -type l)" ] || die "the release holds a symbolic link"
  [ ! -e "$1/.git" ] || die "the release holds a .git"
  [ ! -e "$1/.github/workflows" ] ||
    die "the release holds a workflow, which a project's own token can't update"
}

# Refuses to overwrite work that git could not bring back.
check_uncommitted() { # <folder>
  local dirty
  dirty="$( (
    managed_files
    (cd "$1" && find . -type f | sed 's#^\./##')
  ) | sort -u | while IFS= read -r path; do
    git status --porcelain --untracked-files=all -- "$path"
  done | grep -vF " $LOCK" | grep -vF "$DIR/regulations.sh" || true)"
  [ -z "$dirty" ] || die "commit or remove these changes first:
$dirty"
}

install_release() { # <folder> <platform> <version> <repo>
  local path new_lock new_files
  new_lock="$TMP/lock"
  {
    echo "# Written by regulations.sh. Do not edit."
    echo "repo=$4"
    echo "platform=$2"
    echo "version=$3"
  } >"$new_lock"

  while IFS= read -r path; do
    echo "$(hash_of "$1/$path")  $path" >>"$new_lock"
    mkdir -p "$(dirname "$path")"
    # Moved into place, because this script may be replacing itself.
    cp -p "$1/$path" "$path.new"
    mv "$path.new" "$path"
  done < <(cd "$1" && find . -type f | sed 's#^\./##' | LC_ALL=C sort)

  new_files="$(managed_files "$new_lock")"
  while IFS= read -r path; do
    grep -qxF "$path" <<<"$new_files" || rm -f "$path"
  done < <(managed_files)
  mv "$new_lock" "$LOCK"
}

cmd_update() { # [version]
  local platform repo url installed version edited
  platform="$(setting platform)"
  repo="$(setting repo)"
  installed="$(setting version)"
  url="${REGULATIONS_URL:-https://github.com/$repo.git}"

  version="${1:-$(newest_version "$url" "$platform")}"
  [ -n "$version" ] || die "found no release for $platform in $repo"
  if [ "$version" = "$installed" ]; then
    echo "Regulations $platform-v$installed: up to date."
    return
  fi
  edited="$(changed_files)"
  [ -z "$edited" ] || die "the copied files were changed here, so an update would lose that:
$edited"

  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  git -c advice.detachedHead=false clone --quiet --depth 1 \
    --branch "$platform-v$version" "$url" "$TMP/release"
  check_release "$TMP/release/files"
  check_uncommitted "$TMP/release/files"
  install_release "$TMP/release/files" "$platform" "$version" "$repo"

  if [ -n "${REGULATIONS_NOTES:-}" ]; then
    # Every section of the changelog above the version that was installed.
    awk -v old="## $installed" '
      index($0, old) == 1 { exit }
      /^## / { found = 1 }
      found' "$TMP/release/CHANGELOG.md" >"$REGULATIONS_NOTES"
  fi
  echo "Regulations: $platform-v$installed -> $platform-v$version"
}

main() {
  [ -f "$LOCK" ] || die "no $LOCK. See docs/SETUP.md in the regulations repository."
  case "${1:-}" in
    check) cmd_check ;;
    update) cmd_update "${2:-}" ;;
    files) managed_files && echo "$LOCK" ;;
    *) die "usage: regulations.sh check | update [version] | files" ;;
  esac
}

main "$@"
