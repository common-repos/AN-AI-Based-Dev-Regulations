# AGENTS.md — working on the regulations repository

The rules in `files/.ai/regulations/` govern the work here too.

- `files/` is copied into every project exactly as it is. Read
  `docs/CHANGING_RULES.md` before changing anything in it.
- A shared rule changes on `main` first. A platform branch only adds files.
- A pull request that moves or changes a rule says so rule by rule, and why.
- Scripts must run on macOS as it ships (Bash 3.2, BSD tools) and on Ubuntu.
- Before pushing: `shellcheck $(git ls-files '*.sh')` and `tests/run.sh`.
- Rule text is short and plain. It is loaded in every session of every project.
