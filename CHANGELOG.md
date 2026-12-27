# Changelog: Firebase

## 1.0.0

The first release, for Firebase backends with Cloud Functions in Python.

- `firebase.md`: rules FB1 to FB6, added to `AGENTS.md` after the shared rules.
- `package-updates.md` and `review-prompt.md`: read when needed.
- `check_firebase.sh`: runs Ruff and mypy while Claude Code works.
- `test_function_length.py`: fails on a function in `src/` over the limit. It reads
  `rules.max_function_lines` in `.ai/constraints.yaml`.
- `check_claude_review.sh`: fails when a Claude review did not happen.
- `regulations.sh`: checks and updates these files.

Install the rules in the folder that holds the functions, not the project root, so the
paths in the rules and checks are right.
