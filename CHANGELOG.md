# Changelog: Flutter

## 2.0.1

No rule changes, and a project has nothing to do.

- `regulations.sh update` no longer goes back to an older release by itself. It stops and
  says so. `regulations.sh update <version>` still installs any version you name.

## 2.0.0

The rules work the same in every major AI tool, and take up less of each session.

- **The rules moved into `AGENTS.md`**, as one marked block. ChatGPT Codex, Antigravity,
  Grok Build, OpenCode and Copilot read that file by themselves. `.ai/regulations/common.md`
  and `.ai/regulations/flutter.md` are gone.
- **`CLAUDE.md` only needs the line `@AGENTS.md`**, and Gemini CLI a small setting. The
  installer adds both when they are missing.
- **New numbers:** S1 to S8 for the shared rules, F1 and up for Flutter, so they do not clash
  with a project's own sections.
- **Removed from the shared rules:** everything about one package: the boilerplate as a base
  and its list of base classes. A project that uses it says so in its own `AGENTS.md`.
- **New in S8:** `AGENTS.md` is the one rule file and stays short; a wrong or missing rule is
  reported, not worked around. S7 is shorter; the steps in `package-updates.md` are the same.
- **`regulations.sh check`** also fails when `AGENTS.md` is over 24,000 bytes, where a tool
  would cut it off.

**From 1.0.0** the update can't run by itself: remove `.ai/regulations/`, then install again
(`docs/SETUP.md` in the regulations repository).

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
