#!/usr/bin/env bash
#
# check_dart.sh — formats and analyzes Dart while Claude Code works, so a
# mistake is fixed now and not after a red CI run. Wired up in the project's
# .claude/settings.json.
#
#   edit   after Edit/Write: format and analyze that one file
#   stop   before Claude ends its turn: analyze the project, only if an edit
#          happened since the last clean run
#
# Reads the hook's JSON from stdin. Exit 2 hands stderr to Claude; anything the
# hook cannot check (no Flutter, no `pub get` yet) exits 0 and is left to CI.
set -uo pipefail

MODE="${1:-}"
INPUT="$(cat)"
ROOT="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
cd "$ROOT" || exit 0

# Git-ignored, and exists only after `pub get`, without which analyze would
# report every import as an error.
[ -f .dart_tool/package_config.json ] || exit 0
PENDING=".dart_tool/claude_unchecked_edits"

# The pinned SDK first: another version may format differently.
DART=".fvm/flutter_sdk/bin/dart"
[ -x "$DART" ] || DART="$(command -v dart)" || exit 0

report() { # <what was checked> <analyzer output>
  echo "dart analyze found problems in $1:" >&2
  echo "$2" | head -n 40 >&2
  exit 2
}

case "$MODE" in
  edit)
    # Quotes inside the edited text arrive escaped, so only the real key matches.
    FILE="$(printf '%s' "$INPUT" | tr '\n' ' ' |
      grep -oE '[{,][[:space:]]*"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' |
      head -n 1 | sed -E 's/.*"([^"]*)"$/\1/')"
    case "$FILE" in
      *.g.dart | *.freezed.dart | *.gen.dart | *.config.dart | *.drift.dart) exit 0 ;;
      */generated/* | */localization/l10n/*) exit 0 ;;
      "$ROOT"/*.dart) ;;
      *) exit 0 ;;
    esac
    [ -f "$FILE" ] || exit 0

    touch "$PENDING"
    if ! OUT="$("$DART" format "$FILE" 2>&1)"; then
      echo "dart format could not read $FILE:" >&2
      echo "$OUT" | head -n 40 >&2
      exit 2
    fi
    OUT="$("$DART" analyze --fatal-infos "$FILE" 2>&1)" || report "$FILE" "$OUT"
    ;;

  stop)
    [ -f "$PENDING" ] || exit 0
    if OUT="$("$DART" analyze --fatal-infos 2>&1)"; then
      rm -f "$PENDING"
      exit 0
    fi
    # Claude was already sent back once this turn. Let it stop and explain,
    # rather than loop on something it cannot fix.
    if grep -qE '"stop_hook_active"[[:space:]]*:[[:space:]]*true' <<<"$INPUT"; then
      exit 0
    fi
    report "the project" "$OUT"
    ;;
esac
exit 0
