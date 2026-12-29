# Changelog: Firebase

## 1.2.0

- S10, new: no exceptions. Code that already breaks a rule is listed in
  `.ai/deviations.txt` with a fix date, and `regulations.sh check` fails once the date has
  passed. A project without such code needs no file.
- The workflow template now looks for updates once a month and no longer repeats the check
  on `main` after a merge. A project's own workflow file is not changed by an update. To
  follow, copy both changes from `templates/regulations.yml`.
- What a project has to do: run `regulations.sh check` after the update and add what it
  lists.

## 1.1.0

New rules S9 and FB7 name the folders and files a project has. `regulations.sh check`
now fails when one is missing, and prints which.

- S9, for every project: `AGENTS.md`, `CLAUDE.md`, `README.md`, `.gitignore`,
  `docs/decisions/` and `docs/upcoming-features/`.
- FB7, for the functions folder: `main.py`, `src/`, `tests/`, `pyproject.toml`, `uv.lock`
  and `requirements.txt`; and `firebase.json`, `firebase/firestore.rules` and
  `firebase/firestore.indexes.json`.
- A path counts in the folder that holds the rules or at the root of the repository.
- What a project has to do: run `regulations.sh check` after the update and add what it
  lists.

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
