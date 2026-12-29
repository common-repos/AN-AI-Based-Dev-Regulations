#!/usr/bin/env bash
# Keeps this project's copy of the shared development rules.
#
#   regulations.sh check             the copied rules and files are complete and unedited,
#                                    every AI tool finds them, and the project has the
#                                    folders and files its rules require. A known
#                                    deviation needs a fix date that has not passed.
#                                    Works offline.
#   regulations.sh update [version]  installs a release, by default the newest one.
#   regulations.sh files             lists the copied files.
#
# The rules are a marked block in AGENTS.md, the one file that AI tools share. The lock
# file beside this script names the platform, the installed version and a checksum of the
# block and of every copied file. This script is itself a copied file: change it in the
# regulations repository.
#
# REGULATIONS_URL    the address to fetch from, instead of GitHub over HTTPS
# REGULATIONS_NOTES  a file to write the release notes of an update to
set -euo pipefail

DIR=".ai/regulations"
LOCK="$DIR/lock"
STRUCTURE="$DIR/structure"
DEVIATIONS=".ai/deviations.txt"
RULES="AGENTS.md"
BLOCK_START="<!-- shared rules: start"
BLOCK_END="<!-- shared rules: end -->"
# Antigravity cuts a rule file off at 24,000 bytes, the lowest limit among the tools.
MAX_BYTES=24000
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

# The shared rules in AGENTS.md, between the markers.
rules_block() {
  [ -f "$RULES" ] || return 0
  awk -v start="$BLOCK_START" -v end="$BLOCK_END" '
    $0 == end { inside = 0 }
    inside
    index($0, start) == 1 { inside = 1 }' "$RULES"
}

# Prints a line for each copied part that is missing or edited.
changed_files() {
  local path
  if [ "$(setting version)" != none ]; then
    rules_block >"$TMP/block"
    if [ ! -s "$TMP/block" ]; then
      echo "missing: the shared rules in $RULES"
    elif [ "$(setting rules)" != "$(hash_of "$TMP/block")" ]; then
      echo "edited:  the shared rules in $RULES"
    fi
  fi
  while IFS= read -r path; do
    if [ ! -f "$path" ]; then
      echo "missing: $path"
    elif ! grep -qxF "$(hash_of "$path")  $path" "$LOCK"; then
      echo "edited:  $path"
    fi
  done < <(managed_files)
}

trim() { # <text>
  local text="$1"
  text="${text#"${text%%[![:space:]]*}"}"
  printf '%s' "${text%"${text##*[![:space:]]}"}"
}

exists_any() { # <path, or several separated by |> [folder]
  local rest="$1|" path
  while [ -n "$rest" ]; do
    path="$(trim "${rest%%|*}")"
    rest="${rest#*|}"
    [ ! -e "${2:-.}/$path" ] || return 0
  done
  return 1
}

# Prints a line for each path that the structure lists ask for and the project lacks. A
# path counts here or at the root of the git repository around this folder.
missing_structure() {
  local root list line path condition folder
  root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
  for list in "$STRUCTURE"/*.txt; do
    [ -f "$list" ] || continue
    while IFS= read -r line || [ -n "$line" ]; do
      line="$(trim "${line%%#*}")"
      [ -n "$line" ] || continue
      path="$(trim "${line#*:}")"
      condition="${line#* }"
      condition="$(trim "${condition%%:*}")"
      case "$line" in
        "if "*:*) exists_any "$condition" || continue ;;
        "unless "*:*) ! exists_any "$condition" || continue ;;
        "each "*:*)
          # Unquoted, so that the pattern becomes the folders it matches.
          for folder in $condition; do
            [ -d "$folder" ] || continue
            exists_any "$path" "$folder" || echo "missing: ${folder%/}/$path ($list)"
          done
          continue
          ;;
        *) path="$line" ;;
      esac
      exists_any "$path" || exists_any "$path" "$root" || echo "missing: $path ($list)"
    done <"$list"
  done
}

# Checks the record of known deviations (S10): every line complete, no fix date passed.
deviation_problems() {
  local line fix rule path why approved today number=0
  [ -f "$DEVIATIONS" ] || return 0
  today="$(date +%Y-%m-%d)"
  while IFS= read -r line || [ -n "$line" ]; do
    number=$((number + 1))
    line="$(trim "$line")"
    case "$line" in "" | "#"*) continue ;; esac
    IFS='|' read -r fix rule path why approved <<<"$line"
    fix="$(trim "$fix")"
    if ! [[ "$fix" =~ ^[0-9]{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$ ]] || [ -z "$(trim "$rule")" ] ||
      [ -z "$(trim "$path")" ] || [ -z "$(trim "$why")" ] || [ -z "$(trim "$approved")" ]; then
      echo "unreadable: $DEVIATIONS line $number needs: YYYY-MM-DD | rule | path | reason | approved in"
    elif [[ "$fix" < "$today" ]]; then
      echo "overdue: $(trim "$path") breaks $(trim "$rule") and had to be fixed by $fix ($DEVIATIONS line $number)"
    fi
  done <"$DEVIATIONS"
}

# Leaves out the missing paths that the record lists.
without_recorded() {
  local line path
  while IFS= read -r line; do
    path="${line#missing: }"
    path="${path% (*}"
    [ -f "$DEVIATIONS" ] && awk -F '|' -v path="$path" '
      /^[[:space:]]*#/ { next }
      { gsub(/^[[:space:]]+|[[:space:]]+$/, "", $3); if ($3 == path) found = 1 }
      END { exit !found }' "$DEVIATIONS" || echo "$line"
  done
}

cmd_check() {
  local problems managed path structure
  managed="$(managed_files)"
  problems="$(changed_files)"

  while IFS= read -r path; do
    [ "$path" = "$LOCK" ] || grep -qxF "$path" <<<"$managed" ||
      problems="$problems
unknown: $path"
  done < <(find "$DIR" -type f)

  # Most tools read AGENTS.md by themselves. These two need to be told.
  if [ -f CLAUDE.md ] && ! grep -qxF "@$RULES" CLAUDE.md; then
    problems="$problems
not loaded: CLAUDE.md needs the line @$RULES"
  fi
  grep -qF "\"$RULES\"" .gemini/settings.json 2>/dev/null ||
    problems="$problems
not loaded: .gemini/settings.json needs \"$RULES\" in context.fileName"
  if [ -f "$RULES" ] && [ "$(wc -c <"$RULES")" -gt "$MAX_BYTES" ]; then
    problems="$problems
too long: $RULES is over $MAX_BYTES bytes, and some tools would cut it off"
  fi

  if [ -n "$problems" ]; then
    echo "$problems" | sed '/^$/d' >&2
    die "the copied rules are not as released. Undo the edit, or change the rule in $(setting repo). Project rules belong in AGENTS.md."
  fi
  structure="$(deviation_problems)"
  if [ -n "$structure" ]; then
    echo "$structure" >&2
    die "the record of known deviations is not in order (S10). Fix the code, or ask the human for a new date."
  fi
  structure="$(missing_structure | without_recorded)"
  if [ -n "$structure" ]; then
    echo "$structure" >&2
    die "the project lacks what its rules require (S9 and its platform's structure rule). Add it."
  fi
  echo "Regulations $(setting platform)-v$(setting version): complete and unedited."
}

newest_version() { # <url> <platform>
  git ls-remote --tags --refs --sort=-version:refname "$1" "refs/tags/$2-v*" |
    sed -n "s#.*refs/tags/$2-v\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)\$#\1#p" | sed -n 1p
}

is_older() { # <version> <than version>
  awk -v a="$1" -v b="$2" 'BEGIN {
    split(a, x, "."); split(b, y, ".")
    for (i = 1; i <= 3; i++) if (x[i] + 0 != y[i] + 0) exit !(x[i] + 0 < y[i] + 0)
    exit 1
  }'
}

# Refuses a release that could write outside the places it is meant for.
check_release() { # <release> <platform>
  local rules
  for rules in common "$2"; do
    [ -f "$1/rules/$rules.md" ] || die "the release has no rules/$rules.md"
  done
  set -- "$1/files"
  [ -z "$(find "$1" "$1/../rules" -type l)" ] || die "the release holds a symbolic link"
  [ ! -e "$1/.git" ] || die "the release holds a .git"
  [ ! -e "$1/.github/workflows" ] ||
    die "the release holds a workflow, which a project's own token can't update"
}

# Refuses to overwrite work that git could not bring back.
check_uncommitted() { # <folder>
  local dirty
  dirty="$( (
    managed_files
    echo "$RULES"
    (cd "$1" && find . -type f | sed 's#^\./##')
  ) | sort -u | while IFS= read -r path; do
    git status --porcelain --untracked-files=all -- "$path"
  done | grep -vF " $LOCK" | grep -vF "$DIR/regulations.sh" || true)"
  [ -z "$dirty" ] || die "commit or remove these changes first:
$dirty"
}

# Puts the rules into AGENTS.md: over the old block, or below the title the first time.
write_rules() { # <file with the rules> <release name>
  [ -s "$RULES" ] || printf '# AGENTS.md\n\n## This project\n' >"$RULES"
  awk -v start="$BLOCK_START" -v end="$BLOCK_END" -v name="$2" -v block="$1" '
    function put() {
      print start " (" name "). A copy, do not edit. -->"
      while ((getline line < block) > 0) print line
      print end
      done = 1
    }
    FNR == NR { if (index($0, start) == 1) marked = 1; next }
    inside { if ($0 == end) inside = 0; next }
    marked && index($0, start) == 1 { put(); inside = 1; next }
    { print }
    !marked && !done && /^# / { print ""; put() }
    END { if (!done) { print ""; put() } }' "$RULES" "$RULES" >"$TMP/rules"
  cat "$TMP/rules" >"$RULES"
}

install_release() { # <release> <platform> <version> <repo>
  local path new_lock new_files
  cat "$1/rules/common.md" - "$1/rules/$2.md" <<<"" >"$TMP/new_block"
  write_rules "$TMP/new_block" "$2-v$3"
  set -- "$1/files" "$2" "$3" "$4"
  new_lock="$TMP/lock"
  {
    echo "# Written by regulations.sh. Do not edit."
    echo "repo=$4"
    echo "platform=$2"
    echo "version=$3"
    echo "rules=$(hash_of "$TMP/new_block")"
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
  # Going back is possible, but only when someone names the version.
  if [ -z "${1:-}" ] && [ "$installed" != none ] && is_older "$version" "$installed"; then
    die "the newest release, $platform-v$version, is older than the installed $installed"
  fi
  edited="$(changed_files)"
  [ -z "$edited" ] || die "the copied files were changed here, so an update would lose that:
$edited"

  git -c advice.detachedHead=false clone --quiet --depth 1 \
    --branch "$platform-v$version" "$url" "$TMP/release"
  check_release "$TMP/release" "$platform"
  check_uncommitted "$TMP/release/files"
  install_release "$TMP/release" "$platform" "$version" "$repo"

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
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  case "${1:-}" in
    check) cmd_check ;;
    update) cmd_update "${2:-}" ;;
    files) managed_files && printf '%s\n' "$LOCK" "$RULES" ;;
    *) die "usage: regulations.sh check | update [version] | files" ;;
  esac
}

main "$@"
