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
cp -R "$ROOT/files" "$ROOT/rules" "$ROOT/scripts" "$ROOT/templates" "$SOURCE/"
git -C "$SOURCE" init --quiet
echo "demo rules" >"$SOURCE/rules/demo.md"
# A platform branch has its own structure list; the demo platform has its own instead.
find "$SOURCE/files/.ai/regulations/structure" -name '*.txt' ! -name common.txt -delete
printf '# demo structure\nif lib/main.dart: lib/features/\nunless lib/main.dart: lib/src/ # a package\n' \
  >"$SOURCE/files/.ai/regulations/structure/demo.txt"
echo "old" >"$SOURCE/files/scripts/ci/old.sh"
release 1.0.0
git -C "$SOURCE" tag other-v9.0.0

# --- Install ---
git init --quiet "$PROJECT"
printf '# CLAUDE.md\n\nSee AGENTS.md.\n' >"$PROJECT/CLAUDE.md"
printf '# My project\n\nIntro.\n\n## Own rules\n\n- Mine & yours \\n.\n' >"$PROJECT/AGENTS.md"
cp "$PROJECT/AGENTS.md" "$TMP/own"
mkdir -p "$PROJECT/scripts/ci" "$PROJECT/docs/decisions" "$PROJECT/docs/upcoming-features" "$PROJECT/lib/src"
echo "mine" >"$PROJECT/scripts/ci/old.sh"
echo "# My project" >"$PROJECT/README.md"
echo "/build/" >"$PROJECT/.gitignore"
touch "$PROJECT/docs/decisions/.keep" "$PROJECT/docs/upcoming-features/.keep" "$PROJECT/lib/src/.keep"
refused "install over uncommitted work" "commit or remove" "$SOURCE/scripts/install.sh" demo "$PROJECT"
ok "a refused install leaves nothing behind" test ! -e "$PROJECT/.ai/regulations"
commit_project "start"
refused "install an unknown platform" "no release for nope" "$SOURCE/scripts/install.sh" nope "$PROJECT"
ok "install" "$SOURCE/scripts/install.sh" demo "$PROJECT"
ok "the platform's newest release, not another platform's" grep -qx "version=1.0.0" "$PROJECT/.ai/regulations/lock"
ok "the workflow is there" test -f "$PROJECT/.github/workflows/regulations.yml"
ok "scripts stay executable" test -x "$PROJECT/scripts/ci/check_claude_review.sh"
ok "both rule files are in AGENTS.md" grep -qx "demo rules" "$PROJECT/AGENTS.md"
ok "the title stays first" test "$(head -n 1 "$PROJECT/AGENTS.md")" = "# My project"
own_text() { awk '/^<!-- shared rules: start/ { skip = 1 } !skip; /^<!-- shared rules: end/ { skip = 0 }' "$PROJECT/AGENTS.md" | grep -v '^$'; }
ok "the project's own text is untouched" test "$(own_text)" = "$(grep -v '^$' "$TMP/own")"
ok "Gemini CLI is told to read AGENTS.md" grep -q AGENTS.md "$PROJECT/.gemini/settings.json"
refused "a CLAUDE.md that does not load AGENTS.md" "CLAUDE.md needs the line @AGENTS.md" "$SYNC" check
echo '@AGENTS.md' >>"$PROJECT/CLAUDE.md"
ok "check after install" "$SYNC" check
refused "install twice" "Already installed" "$SOURCE/scripts/install.sh" demo "$PROJECT"
commit_project "install"

# --- Tamper ---
echo "extra" >>"$PROJECT/.ai/regulations/package-updates.md"
refused "an edited copy" "edited:  .ai/regulations/package-updates.md" "$SYNC" check
refused "an update over an edited copy" "would lose that" "$SYNC" update 1.0.1
git -C "$PROJECT" checkout --quiet .
sed 's/demo rules/my rules/' "$PROJECT/AGENTS.md" >"$TMP/edited" && cp "$TMP/edited" "$PROJECT/AGENTS.md"
refused "an edited shared rule" "edited:  the shared rules" "$SYNC" check
refused "an update over an edited shared rule" "would lose that" "$SYNC" update 1.0.1
cp "$TMP/own" "$PROJECT/AGENTS.md"
refused "removed shared rules" "missing: the shared rules" "$SYNC" check
git -C "$PROJECT" checkout --quiet .
echo "- A new rule of my own." >>"$PROJECT/AGENTS.md"
ok "the project may change its own rules" "$SYNC" check
head -c 24000 /dev/zero | tr '\0' 'x' >>"$PROJECT/AGENTS.md"
refused "an AGENTS.md that a tool would cut off" "too long" "$SYNC" check
git -C "$PROJECT" checkout --quiet .
rm "$PROJECT/.gemini/settings.json"
refused "Gemini CLI without its setting" ".gemini/settings.json needs" "$SYNC" check
git -C "$PROJECT" checkout --quiet .
rm "$PROJECT/scripts/ci/check_claude_review.sh"
refused "a missing copy" "missing: scripts/ci/check_claude_review.sh" "$SYNC" check
git -C "$PROJECT" checkout --quiet .
echo "stray" >"$PROJECT/.ai/regulations/mine.md"
refused "a stray file among the rules" "unknown: .ai/regulations/mine.md" "$SYNC" check
rm "$PROJECT/.ai/regulations/mine.md"

# --- Structure (S9 and the platform's list) ---
mv "$PROJECT/docs/decisions" "$TMP/decisions"
refused "a missing folder that S9 asks for" "missing: docs/decisions/" "$SYNC" check
mv "$TMP/decisions" "$PROJECT/docs/decisions"
rm "$PROJECT/README.md"
refused "a missing file that S9 asks for" "missing: README.md" "$SYNC" check
git -C "$PROJECT" checkout --quiet .
echo "void main() {}" >"$PROJECT/lib/main.dart"
refused "an app without the folder its platform asks for" "missing: lib/features/" "$SYNC" check
mkdir -p "$PROJECT/lib/features"
ok "an app with it" "$SYNC" check
rm -r "$PROJECT/lib/main.dart" "$PROJECT/lib/features"
rm -r "$PROJECT/lib/src"
refused "a package without its folder" "missing: lib/src/" "$SYNC" check
git -C "$PROJECT" checkout --quiet .
ok "check with every path in place" "$SYNC" check
# Rules in a subfolder: the repository root's docs/ and README.md count.
MONO="$TMP/mono"
mkdir -p "$MONO/docs"
git init --quiet "$MONO"
cp -R "$PROJECT" "$MONO/app"
rm -rf "$MONO/app/.git"
mv "$MONO/app/docs/decisions" "$MONO/app/docs/upcoming-features" "$MONO/docs/"
mv "$MONO/app/README.md" "$MONO/app/.gitignore" "$MONO/"
ok "paths at the repository root count for rules in a subfolder" "$MONO/app/.ai/regulations/regulations.sh" check
rm -r "$MONO/docs/decisions"
refused "a path missing in both places" "missing: docs/decisions/" "$MONO/app/.ai/regulations/regulations.sh" check

# --- Update ---
ok "nothing to update" "$SYNC" update
ok "no change without a new release" test -z "$(git -C "$PROJECT" status --porcelain)"
rm "$SOURCE/files/scripts/ci/old.sh"
echo "new" >"$SOURCE/files/scripts/ci/new.sh"
echo "newer demo rules" >"$SOURCE/rules/demo.md"
echo "# a newer script" >>"$SOURCE/files/.ai/regulations/regulations.sh"
release 1.9.0
release 1.10.0
export REGULATIONS_NOTES="$TMP/notes"
ok "update, replacing the running script" "$SYNC" update
ok "1.10 is newer than 1.9" grep -qx "version=1.10.0" "$PROJECT/.ai/regulations/lock"
ok "the rules are replaced" grep -qx "newer demo rules" "$PROJECT/AGENTS.md"
ok "the old rules are gone" test -z "$(grep -x "demo rules" "$PROJECT/AGENTS.md")"
ok "the project's own text survives an update" test "$(own_text)" = "$(grep -v '^$' "$TMP/own")"
ok "a new file arrives" test -f "$PROJECT/scripts/ci/new.sh"
ok "a withdrawn file goes" test ! -e "$PROJECT/scripts/ci/old.sh"
ok "check after update" "$SYNC" check
ok "notes cover the skipped release" grep -q "notes of 1.9.0" "$TMP/notes"
ok "notes leave out the installed release" test -z "$(grep "notes of 1.0.0" "$TMP/notes")"
commit_project "update"

git -C "$SOURCE" tag --delete demo-v1.10.0 >/dev/null
refused "no way back by itself" "is older than the installed 1.10.0" "$SYNC" update
ok "nothing changed" test -z "$(git -C "$PROJECT" status --porcelain)"
ok "back to a named version" "$SYNC" update 1.9.0
ok "the named version is there" grep -qx "version=1.9.0" "$PROJECT/.ai/regulations/lock"
git -C "$PROJECT" checkout --quiet .
git -C "$SOURCE" tag demo-v1.10.0 HEAD

# --- An empty project ---
git init --quiet "$TMP/empty"
ok "install without any rule file" "$SOURCE/scripts/install.sh" demo "$TMP/empty"
refused "an empty project is told what it lacks" "missing: docs/decisions/" "$TMP/empty/.ai/regulations/regulations.sh" check
mkdir -p "$TMP/empty/docs/decisions" "$TMP/empty/docs/upcoming-features" "$TMP/empty/lib/src"
touch "$TMP/empty/README.md" "$TMP/empty/.gitignore"
ok "every tool finds the rules at once" "$TMP/empty/.ai/regulations/regulations.sh" check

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
echo "changed" >>"$SOURCE/rules/demo.md"
git -C "$SOURCE" commit --quiet --all --message "change"
refused "changed files without a new version" "must go above" "$SOURCE/scripts/check-release.sh" demo HEAD~1
release 1.13.0
git -C "$SOURCE" tag --delete demo-v1.13.0 >/dev/null
ok "changed files with a new version" "$SOURCE/scripts/check-release.sh" demo HEAD~2

# --- Which push becomes a release ---
git init --quiet --bare "$TMP/origin"
git -C "$SOURCE" remote add origin "$TMP/origin"
ok "a new version is released" test "$("$SOURCE/scripts/release-tag.sh" demo 2>/dev/null)" = demo-v1.13.0
ok "a work branch is not released" test -z "$("$SOURCE/scripts/release-tag.sh" feat/demo 2>/dev/null)"
git -C "$SOURCE" tag demo-v1.13.0
git -C "$SOURCE" push --quiet origin demo-v1.13.0
ok "a version is released once" test -z "$("$SOURCE/scripts/release-tag.sh" demo 2>/dev/null)"

# --- The real rules stay short: every tool loads them in every session ---
for rules in "$ROOT"/rules/*.md; do
  ok "$(basename "$rules") is at most 5000 bytes" test "$(wc -c <"$rules")" -le 5000
done

echo "$passed checks passed."
