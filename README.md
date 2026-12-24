# AI-based development regulations

The rules that AI agents and people follow in every software project, kept in one place.
Each project holds an exact copy of one release and gets a pull request when a newer one
appears. This repository is public, so nothing private belongs in it: no client names, no
project details, no secrets.

## Branches

| Branch | Holds |
| --- | --- |
| `main` | The rules every platform shares, and the tools in this repository |
| `flutter`, `python` | Everything in `main`, plus that platform's rules and checks |

Projects take their files from a platform branch, never from `main`. A new platform is a
new branch from `main`.

## Folders

| Path | What it is |
| --- | --- |
| `files/` | What a project receives, at the same paths. Nothing else is copied. |
| `scripts/install.sh` | Puts the rules into a project for the first time |
| `templates/regulations.yml` | The workflow that checks a project's copy and looks for updates |
| `VERSION`, `CHANGELOG.md` | On platform branches only: the current version and what changed |

- **Add a project, or update one:** [`docs/SETUP.md`](docs/SETUP.md)
- **Change a rule, or add a platform:** [`docs/CHANGING_RULES.md`](docs/CHANGING_RULES.md)
