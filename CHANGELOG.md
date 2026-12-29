# Changelog: Python

## 2.2.0

- P7, new: the folders and files of a Python project, and of every Django feature app.
- S10, new: no exceptions. Code that already breaks a rule is listed in
  `.ai/deviations.txt` with a fix date, and `regulations.sh check` fails once the date has
  passed. A project without such code needs no file.
- The workflow template now looks for updates once a month and no longer repeats the check
  on `main` after a merge. A project's own workflow file is not changed by an update. To
  follow, copy both changes from `templates/regulations.yml`.
- What a project has to do: run `regulations.sh check` after the update and add what it
  lists.

## 2.1.0

New rule S9 names the folders and files every project has. `regulations.sh check` now
fails when one is missing, and prints which.

- S9: `AGENTS.md`, `CLAUDE.md`, `README.md`, `.gitignore`, `docs/decisions/` and
  `docs/upcoming-features/`, in the folder that holds the rules or at the root of the
  repository.
- What a project has to do: run `regulations.sh check` after the update and add what it
  lists.

## 2.0.1

No rule changes, and a project has nothing to do.

- `regulations.sh update` no longer goes back to an older release by itself. It stops and
  says so. `regulations.sh update <version>` still installs any version you name.

## 2.0.0

The rules work the same in every major AI tool, and take up less of each session.

- **The rules moved into `AGENTS.md`**, as one marked block. ChatGPT Codex, Antigravity,
  Grok Build, OpenCode and Copilot read that file by themselves. `.ai/regulations/common.md`
  and `.ai/regulations/python.md` are gone.
- **`CLAUDE.md` only needs the line `@AGENTS.md`**, and Gemini CLI a small setting. The
  installer adds both when they are missing.
- **New numbers:** S1 to S8 for the shared rules, P1 and up for Python, so they do not clash
  with a project's own sections.
- **Removed from the shared rules:** everything about one project: the template it was made
  from and a file name. A project that uses the template says so in its own `AGENTS.md`.
- **New in S8:** `AGENTS.md` is the one rule file and stays short; a wrong or missing rule is
  reported, not worked around. S7 is shorter; the steps in `package-updates.md` are the same.
- **`regulations.sh check`** also fails when `AGENTS.md` is over 24,000 bytes, where a tool
  would cut it off.

**From 1.0.0** the update can't run by itself: remove `.ai/regulations/`, then install again
(`docs/SETUP.md` in the regulations repository).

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
