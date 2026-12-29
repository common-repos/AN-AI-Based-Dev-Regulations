#!/usr/bin/env bash
#
# check_python.sh — checks Python while Claude Code works, so a mistake is fixed
# now and not after a red CI run. Wired up in the project's
# .claude/settings.json.
#
#   edit   after Edit/Write: ruff formats and lints that one file
#   stop   before Claude ends its turn: ruff and mypy on the whole backend, only if
#          an edit happened since the last clean run
#
# Reads the hook's JSON from stdin. Exit 2 hands stderr to Claude; anything the hook
# cannot check (no `uv sync` yet) exits 0 and is left to CI.
set -uo pipefail

MODE="${1:-}"
INPUT="$(cat)"
ROOT="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
cd "$ROOT" || exit 0

BIN=".venv/bin"
[ -x "$BIN/python" ] && [ -x "$BIN/ruff" ] && [ -x "$BIN/mypy" ] || exit 0
PENDING=".venv/claude_unchecked_edits"

field() { # <python expression on the hook's input, named data>
  printf '%s' "$INPUT" |
    "$BIN/python" -c "import json, sys; data = json.load(sys.stdin); print($1)" 2>/dev/null
}

report() { # <what was checked> <output>
  echo "Problems found in $1:" >&2
  echo "$2" | head -n 40 >&2
  exit 2
}

case "$MODE" in
  edit)
    FILE="$(field 'data["tool_input"]["file_path"]')"
    case "$FILE" in
      "$ROOT"/backend/*.py) ;;
      *) exit 0 ;;
    esac
    [ -f "$FILE" ] || exit 0

    touch "$PENDING"
    # An import added before the code that uses it must survive, so F401 is
    # reported and not fixed. --force-exclude keeps the exclusions (migrations).
    OUT="$("$BIN/ruff" check --quiet --fix --unfixable F401 --force-exclude "$FILE" 2>&1)" ||
      report "$FILE" "$OUT"
    OUT="$("$BIN/ruff" format --quiet --force-exclude "$FILE" 2>&1)" || report "$FILE" "$OUT"
    ;;

  stop)
    [ -f "$PENDING" ] || exit 0
    if OUT="$("$BIN/ruff" check --quiet backend 2>&1 && PYTHONPATH=backend "$BIN/mypy" backend 2>&1)"; then
      rm -f "$PENDING"
      exit 0
    fi
    # Claude was already sent back once this turn. Let it stop and explain, rather
    # than loop on something it cannot fix.
    [ "$(field 'data.get("stop_hook_active", False)')" = "True" ] && exit 0
    report "the backend" "$OUT"
    ;;
esac
exit 0
