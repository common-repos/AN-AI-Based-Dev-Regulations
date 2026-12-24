# Changelog: Flutter

## 1.0.0

The first release. It holds the rules already in force in the Flutter projects, and adds
none.

- `common.md` and `flutter.md`: the shared and the Flutter rules. `CLAUDE.md` loads both.
- `package-updates.md` and `review-prompt.md`: read when needed.
- `check_dart.sh`: formats and analyzes Dart while Claude Code works.
- `function_length_test.dart`: one test in place of three slightly different ones. It
  reads `rules.max_function_lines` and `function_length.paths` in `.ai/constraints.yaml`.
- `check_claude_review.sh`: fails when a Claude review did not happen.
- `regulations.sh`: checks and updates these files.
