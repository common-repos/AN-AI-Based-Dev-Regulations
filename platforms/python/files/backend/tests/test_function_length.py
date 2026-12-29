"""Architecture fitness test: functions stay short.

The limit is `rules.max_function_lines` in `.ai/constraints.yaml`. Counted: from the
`def` line to the last line, docstring included. Tests and migrations are left out.
There is no list of exceptions: split the function.
"""

from __future__ import annotations

import ast
from pathlib import Path

import yaml

REPO_ROOT = Path(__file__).resolve().parents[2]
BACKEND = REPO_ROOT / "backend"
SKIPPED_FOLDERS = {"tests", "migrations"}


def long_functions(source: str, *, limit: int) -> list[str]:
    """`<name>: <lines>` for every function in `source` over `limit` lines."""
    found = []
    for node in ast.walk(ast.parse(source)):
        if isinstance(node, ast.FunctionDef | ast.AsyncFunctionDef):
            lines = (node.end_lineno or node.lineno) - node.lineno + 1
            if lines > limit:
                found.append(f"{node.name}: {lines}")
    return found


def test_functions_stay_within_the_limit() -> None:
    constraints = yaml.safe_load((REPO_ROOT / ".ai" / "constraints.yaml").read_text("utf-8"))
    limit = constraints["rules"]["max_function_lines"]
    files = [
        path
        for path in BACKEND.rglob("*.py")
        if not SKIPPED_FOLDERS & set(path.relative_to(BACKEND).parts)
    ]
    assert files, "found no code to check"

    too_long = [
        f"{path.relative_to(REPO_ROOT)} {function}"
        for path in files
        for function in long_functions(path.read_text("utf-8"), limit=limit)
    ]

    assert not too_long, f"functions over {limit} lines, split them:\n" + "\n".join(too_long)


def test_the_count_covers_the_whole_function() -> None:
    source = "class A:\n    async def f(\n        self,\n    ):\n        x = 1\n        return x\n"

    assert long_functions(source, limit=4) == ["f: 5"]
    assert long_functions(source, limit=5) == []
