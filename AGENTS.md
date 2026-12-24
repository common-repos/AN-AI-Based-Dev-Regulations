# AGENTS.md — working on the regulations repository

The rules in `rules/common.md` govern the work here too. Read them first.

- `rules/` and `files/` are copied into every project exactly as they are. Read
  `docs/CHANGING_RULES.md` before changing anything in them.
- A shared rule changes on `main` first. A platform branch only adds files.
- A pull request that moves or changes a rule says so rule by rule, and why.
- Scripts must run on macOS as it ships (Bash 3.2, BSD tools) and on Ubuntu.
- Before pushing: `shellcheck $(git ls-files '*.sh')` and `tests/run.sh`.
- Rule text is short and plain. Every AI tool loads it in every session of every project.
- Nothing about one project goes in here.
