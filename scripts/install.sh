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
trap '[ -s "$dir/common.md" ] || rm -rf "$dir"' EXIT
cp -p "$here/files/.ai/regulations/regulations.sh" "$dir/"
cat >"$dir/lock" <<LOCK
repo=${REGULATIONS_REPO:-common-repos/AN-AI-Based-Dev-Regulations}
platform=$platform
version=none
LOCK
"$dir/regulations.sh" update

workflow="$project/.github/workflows/regulations.yml"
[ -e "$workflow" ] || cp "$here/templates/regulations.yml" "$workflow"

cat <<NEXT

Next, in the project:
1. Add these lines to CLAUDE.md:
     @.ai/regulations/common.md
     @.ai/regulations/$platform.md
2. Remove the rules from AGENTS.md that these files now hold.
3. Run .ai/regulations/regulations.sh check
NEXT
