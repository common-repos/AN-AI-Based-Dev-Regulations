#!/usr/bin/env bash
# Puts the shared rules into a project for the first time. Run it from a clone of this
# repository, then commit the result in the project.
#
# Usage: scripts/install.sh <platform> <project folder>
#        platform: the name of a platform branch, such as flutter or python
set -euo pipefail

[ $# -eq 2 ] || { sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 1; }
platform="$1"
project="$(cd "$2" && pwd)"
here="$(cd "$(dirname "$0")/.." && pwd)"
dir="$project/.ai/regulations"

[ ! -e "$dir/lock" ] || { echo "Already installed. Use .ai/regulations/regulations.sh update." >&2; exit 1; }

mkdir -p "$dir" "$project/.github/workflows"
trap 'grep -q "^rules=" "$dir/lock" || rm -rf "$dir"' EXIT
cp -p "$here/files/.ai/regulations/regulations.sh" "$dir/"
cat >"$dir/lock" <<LOCK
repo=${REGULATIONS_REPO:-common-repos/AN-AI-Based-Dev-Regulations}
platform=$platform
version=none
LOCK
"$dir/regulations.sh" update

workflow="$project/.github/workflows/regulations.yml"
[ -e "$workflow" ] || cp "$here/templates/regulations.yml" "$workflow"

# The two tools that do not read AGENTS.md everywhere by themselves.
[ -e "$project/CLAUDE.md" ] || echo "@AGENTS.md" >"$project/CLAUDE.md"
if [ ! -e "$project/.gemini/settings.json" ]; then
  mkdir -p "$project/.gemini"
  cp "$here/templates/gemini-settings.json" "$project/.gemini/settings.json"
fi

cat <<NEXT

Next, in the project:
1. Remove from AGENTS.md, outside the marked block, the rules that the block now holds.
2. Run .ai/regulations/regulations.sh check, and do what it says.
NEXT
