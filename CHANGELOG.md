# Changelog: Python

## 1.0.0

The first release. It holds the rules already in force in the Python projects, and adds
none.

- `common.md` and `python.md`: the shared and the Python rules. `CLAUDE.md` loads both.
- `package-updates.md` and `review-prompt.md`: read when needed.
- `check_python.sh`: runs Ruff and mypy while Claude Code works.
- `test_function_length.py`: fails on a function over the limit. It reads
  `rules.max_function_lines` in `.ai/constraints.yaml`.
- `check_claude_review.sh`: fails when a Claude review did not happen.
- `regulations.sh`: checks and updates these files.
