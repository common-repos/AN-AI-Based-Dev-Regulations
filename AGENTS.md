# AGENTS.md — working on the regulations repository

The rules in `rules/common.md` govern the work here too. Read them first.

- `rules/`, `files/` and `platforms/` are copied into projects exactly as they are. Read
  `docs/CHANGING_RULES.md` before changing anything in them.
- A file has one home. A platform adds files; it never replaces a shared one.
- A pull request that moves or changes a rule says so rule by rule, and why.
- Scripts must run on macOS as it ships (Bash 3.2, BSD tools) and on Ubuntu.
- Before pushing: `shellcheck $(git ls-files '*.sh')` and `tests/run.sh`.
- Rule text is short and plain. Every AI tool loads it in every session of every project.
- Nothing about one project goes in here.
