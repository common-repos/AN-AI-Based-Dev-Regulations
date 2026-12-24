#!/usr/bin/env bash
# Installs, updates and tampers with the rules in a throwaway project, against a
# throwaway copy of this repository with two releases. Needs no network.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export GIT_CONFIG_GLOBAL="$TMP/gitconfig" GIT_CONFIG_SYSTEM=/dev/null
git config --global user.name test
git config --global user.email test@example.com
git config --global init.defaultBranch main

SOURCE="$TMP/source"
PROJECT="$TMP/project"
SYNC="$PROJECT/.ai/regulations/regulations.sh"
export REGULATIONS_URL="file://$SOURCE"

passed=0
ok() { # <what> <command...>
  local what="$1"
  shift
  "$@" >"$TMP/out" 2>&1 || { echo "FAILED: $what"; cat "$TMP/out"; exit 1; }
  passed=$((passed + 1))
}
refused() { # <what> <words in the message> <command...>
  local what="$1" words="$2"
  shift 2
  if "$@" >"$TMP/out" 2>&1; then echo "FAILED, it was accepted: $what"; exit 1; fi
  grep -qF -- "$words" "$TMP/out" || { echo "FAILED, wrong message: $what"; cat "$TMP/out"; exit 1; }
  passed=$((passed + 1))
}
release() { # <version>
  echo "$1" >"$SOURCE/VERSION"
  printf '# Changelog\n\n## %s\n\n- notes of %s\n\n%s\n' "$1" "$1" \
    "$(sed 1,2d "$SOURCE/CHANGELOG.md" 2>/dev/null)" >"$TMP/changelog"
  mv "$TMP/changelog" "$SOURCE/CHANGELOG.md"
  git -C "$SOURCE" add --all
  git -C "$SOURCE" commit --quiet --message "release $1"
  git -C "$SOURCE" tag "demo-v$1"
}
commit_project() {
  git -C "$PROJECT" add --all
  git -C "$PROJECT" commit --quiet --allow-empty --message "$1"
}

# --- A source with one release of the platform "demo" ---
mkdir -p "$SOURCE"
cp -R "$ROOT/files" "$ROOT/scripts" "$ROOT/templates" "$SOURCE/"
rm -f "$SOURCE"/files/.ai/regulations/{demo,flutter,python}.md
git -C "$SOURCE" init --quiet
echo "demo rules" >"$SOURCE/files/.ai/regulations/demo.md"
echo "old" >"$SOURCE/files/scripts/ci/old.sh"
release 1.0.0
git -C "$SOURCE" tag other-v9.0.0

# --- Install ---
git init --quiet "$PROJECT"
echo "# rules" >"$PROJECT/CLAUDE.md"
mkdir -p "$PROJECT/scripts/ci"
echo "mine" >"$PROJECT/scripts/ci/old.sh"
refused "install over uncommitted work" "commit or remove" "$SOURCE/scripts/install.sh" demo "$PROJECT"
ok "a refused install leaves nothing behind" test ! -e "$PROJECT/.ai/regulations"
commit_project "start"
refused "install an unknown platform" "no release for nope" "$SOURCE/scripts/install.sh" nope "$PROJECT"
ok "install" "$SOURCE/scripts/install.sh" demo "$PROJECT"
ok "the platform's newest release, not another platform's" grep -qx "version=1.0.0" "$PROJECT/.ai/regulations/lock"
ok "the workflow is there" test -f "$PROJECT/.github/workflows/regulations.yml"
ok "scripts stay executable" test -x "$PROJECT/scripts/ci/check_claude_review.sh"
refused "rules that CLAUDE.md does not load" "not loaded" "$SYNC" check
printf '@.ai/regulations/common.md\n@.ai/regulations/demo.md\n' >>"$PROJECT/CLAUDE.md"
ok "check after install" "$SYNC" check
refused "install twice" "Already installed" "$SOURCE/scripts/install.sh" demo "$PROJECT"
commit_project "install"

# --- Tamper ---
echo "extra" >>"$PROJECT/.ai/regulations/common.md"
refused "an edited copy" "edited:  .ai/regulations/common.md" "$SYNC" check
refused "an update over an edited copy" "would lose that" "$SYNC" update 1.0.1
git -C "$PROJECT" checkout --quiet .
rm "$PROJECT/scripts/ci/check_claude_review.sh"
refused "a missing copy" "missing: scripts/ci/check_claude_review.sh" "$SYNC" check
git -C "$PROJECT" checkout --quiet .
echo "stray" >"$PROJECT/.ai/regulations/mine.md"
refused "a stray file among the rules" "unknown: .ai/regulations/mine.md" "$SYNC" check
rm "$PROJECT/.ai/regulations/mine.md"

# --- Update ---
ok "nothing to update" "$SYNC" update
ok "no change without a new release" test -z "$(git -C "$PROJECT" status --porcelain)"
rm "$SOURCE/files/scripts/ci/old.sh"
echo "new" >"$SOURCE/files/scripts/ci/new.sh"
echo "# a newer script" >>"$SOURCE/files/.ai/regulations/regulations.sh"
release 1.9.0
release 1.10.0
export REGULATIONS_NOTES="$TMP/notes"
ok "update, replacing the running script" "$SYNC" update
ok "1.10 is newer than 1.9" grep -qx "version=1.10.0" "$PROJECT/.ai/regulations/lock"
ok "a new file arrives" test -f "$PROJECT/scripts/ci/new.sh"
ok "a withdrawn file goes" test ! -e "$PROJECT/scripts/ci/old.sh"
ok "check after update" "$SYNC" check
ok "notes cover the skipped release" grep -q "notes of 1.9.0" "$TMP/notes"
ok "notes leave out the installed release" test -z "$(grep "notes of 1.0.0" "$TMP/notes")"
commit_project "update"

# --- A release that reaches too far ---
mkdir -p "$SOURCE/files/.github/workflows"
echo "x" >"$SOURCE/files/.github/workflows/x.yml"
release 1.11.0
refused "a release with a workflow" "holds a workflow" "$SYNC" update
rm -r "$SOURCE/files/.github"
ln -s /etc/hosts "$SOURCE/files/link"
release 1.12.0
refused "a release with a symbolic link" "symbolic link" "$SYNC" update
rm "$SOURCE/files/link"

# --- Version rule for platform branches ---
ok "notes of one version" "$SOURCE/scripts/release-notes.sh" 1.9.0
refused "a version without notes" "no notes" "$SOURCE/scripts/release-notes.sh" 7.0.0
echo "changed" >>"$SOURCE/files/.ai/regulations/demo.md"
git -C "$SOURCE" commit --quiet --all --message "change"
refused "changed files without a new version" "must go above" "$SOURCE/scripts/check-release.sh" demo HEAD~1
release 1.13.0
git -C "$SOURCE" tag --delete demo-v1.13.0 >/dev/null
ok "changed files with a new version" "$SOURCE/scripts/check-release.sh" demo HEAD~2

echo "$passed checks passed."
