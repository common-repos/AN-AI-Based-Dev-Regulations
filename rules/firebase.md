# Firebase rules

These hold in every Firebase backend: Cloud Functions in Python, with Firestore, Auth and
Storage. They are installed in the folder that holds the functions, usually `functions/`,
and paths below are relative to it. Security rules and indexes live in the project's
`firebase/` folder.

## FB1. Architecture

- **Layers.** Imports point inward: `main.py → handlers → services, selectors →
  repositories`.
  - `main.py` only declares triggers, callable functions and HTTP endpoints. Each one
    calls exactly one handler.
  - A handler checks access, parses the input and shapes the output. No business logic.
  - `services` hold the writes and `selectors` the reads, with all business logic. A
    selector never imports a service.
  - `repositories` alone talk to Firestore and Storage.
- **Features are independent.** `src/<app>/features/<a>` never imports `features/<b>`.
  They share only through `src/<app>/core/`, which imports no feature.
- **An outside vendor sits behind an interface in `core/`**, with a placeholder adapter.
  Each real adapter lives in `src/<app>/integrations/<vendor>/`. Features import the
  interface only. Which adapter runs is configuration, not code.
- `import-linter` enforces these boundaries. A violation fails the build.
- **Few abstractions.** A base class or helper must earn its keep, and carries a one-line
  docstring that says why it exists.

## FB2. Decided technology

Replacing one of these needs an approved ADR.

| Area | Decision |
| --- | --- |
| Runtime and packages | Python, on a version Cloud Functions supports, with `uv` |
| Functions | `firebase-functions` (2nd gen) and `firebase-admin` |
| Input | `pydantic` models, parsed in handlers and adapters |
| Errors | Typed domain exceptions, turned into one error format for clients |
| Secrets | Secret Manager, per environment |
| Lint, format, types | Ruff and mypy |
| Tests | `pytest`, `coverage`, the Firebase Emulator Suite |

- **Never:** a hand-edited `requirements.txt` (generate it from `uv.lock`), `os.environ`
  outside the settings module, a secret in code or in `.env` files in git, or a test
  against a real Firebase project.

## FB3. Code

- A function has at most 50 lines, from `def` to its last line, docstring included.
  `test_function_length.py` enforces it, with no exceptions: split the function.
- No repeated code; descriptive names; full type hints.
- No hardcoded values: use constants or settings.
- A raw `Exception` never reaches a client.

## FB4. Data

- Security rules and indexes live in `firebase/`, in git, and deploy from there.
- Every trigger and scheduled job gives the same result when it runs twice; Firebase
  retries them.
- Clients write business data only where the security rules allow it on purpose.
  Everything else goes through a function.
- Changing or deleting data in a shared or production project needs the human's
  go-ahead first. A copy of production data is customer data. No customer data in test
  fixtures.

## FB5. Tests and checks

- Test coverage of `src/` is at least 80%.
- Every collection has security-rules tests for each role, allowed and refused.
- Time-based logic is tested with an injected clock, never by waiting.
- Before a pull request, all are clean: `ruff check`, `ruff format --check`, `mypy`,
  `lint-imports`, and `pytest` with the emulator running.

## FB6. Updating packages

S7 applies. Commit `pyproject.toml` and `uv.lock` together, regenerate
`requirements.txt`, and run `pip-audit`. A package is also blocked when it needs a newer
Python than Cloud Functions supports, a uv `override-dependencies` entry, or a change to
stored data.

## FB7. Structure

- The functions folder has `main.py`, `src/`, `tests/`, `pyproject.toml`, `uv.lock` and
  `requirements.txt` (FB1, FB2).
- `firebase.json`, `firebase/firestore.rules` and `firebase/firestore.indexes.json` are
  here or at the repository root (FB4).
- `regulations.sh check` reads the list in `.ai/regulations/structure/firebase.txt` (S9).
