# Python rules

These hold in every Python project. P1 and P2 are about Django projects.

## P1. Architecture of a Django project

- **Service layer.** Imports point inward: `apis → serializers → services → selectors →
  models`.
  - `apis.py` and `serializers.py` parse input, call a service or selector, and shape
    the output. They hold no business logic.
  - `services.py` holds the writes and `selectors.py` the reads, with all business logic.
    They never import `apis` or `serializers`, and a selector never imports a service.
  - `models.py` holds the data. It imports none of the layers above, and no logic that
    spans features.
- **A view calls exactly one service or selector** and never touches the ORM.
- **Feature apps are independent.** `apps/<a>` never imports `apps/<b>`; they share only
  through `backend/core/`, which imports no feature app.
- `import-linter` enforces these boundaries. A violation fails the build.
- **The backend is layer-first in its core, with one Django app per feature**
  (`backend/{config,core}`, `backend/apps/<feature>/`). A web frontend is organised by
  feature and depends on the backend only through the client generated from OpenAPI.
- **Few abstractions.** A base class or helper must earn its keep, and carries a one-line
  docstring that says why it exists.

## P2. Decided technology

Replacing one of these needs an approved ADR.

| Area | Decision |
| --- | --- |
| Runtime and packages | Python 3.12 or newer, `uv`, Docker with docker-compose |
| Database | PostgreSQL. SQLite never holds app data. |
| API | Django REST Framework, `drf-spectacular` for OpenAPI |
| Login | JWT with `simplejwt`; a custom `User`, set before the first migration |
| Errors | Typed domain exceptions, turned into one response format by a custom handler |
| Cross-origin requests | `django-cors-headers`, denied unless the environment allows it |
| Background tasks | Celery with Redis |
| File storage | `django-storages`, local or S3-compatible, chosen by the environment |
| Settings | From the environment, with `django-environ` |
| Lint, format, types | Ruff and mypy |
| Tests | `pytest`, `pytest-django`, `factory_boy`, `coverage` |
| Frontend | React, Vite and TypeScript, separate from the backend |

- **Never:** the `mock` package where a factory or a real object fits, `os.environ`
  outside the settings, or a hand-edited `requirements.txt`.
- A generic capability with an outside vendor sits behind an interface in
  `backend/core/`, and stays off until the environment turns it on.

## P3. Code

- A function has at most 50 lines, from `def` to its last line, docstring included.
  `test_function_length.py` enforces it, with no exceptions: split the function.
- No repeated code; descriptive names; full type hints.
- No hardcoded values: use constants or settings.
- Validate external input at the serializer; keep business rules in services.
- Raise typed domain exceptions. A raw `Exception` never reaches
  the API.
- Commit migrations. Never edit one after its merge; add a new one.

**Names.** A feature app has `models.py`, `services.py`, `selectors.py`, `apis.py`,
`serializers.py`, `urls.py`, `tasks.py`, `admin.py` and `tests/`.

## P4. Data

- Running a migration on shared data needs the human's go-ahead first.
- A copy of a production database is customer data. No customer data in test fixtures.

## P5. Tests and checks

- Test coverage is at least 80%, migrations excluded.
- Most tests are unit tests of services and selectors, then API tests, then a few
  end-to-end tests.
- Before a pull request, all are clean: `ruff check`, `ruff format --check`, `mypy`,
  `lint-imports` and `pytest`.

## P6. Updating packages

S7 applies. Commit `pyproject.toml` and `uv.lock` together, and run
`pip-audit`. A package is also blocked when it changes the OpenAPI schema in a way that
breaks a client, needs a uv `override-dependencies` entry, needs a newer Python,
PostgreSQL, Redis or Node version, or needs a migration that changes or deletes stored
data.

## P7. Structure

- Every project has `pyproject.toml` and `uv.lock`. A Django project also has
  `docker-compose.yml` and `backend/{config,core,apps,tests}/`.
- Every feature app has `__init__.py`, `apps.py`, `models`, `services`, `selectors` and
  `tests/`. A layer that grows too large becomes a folder of the same name.
- `regulations.sh check` reads the list in `.ai/regulations/structure/python.txt` (S9).
