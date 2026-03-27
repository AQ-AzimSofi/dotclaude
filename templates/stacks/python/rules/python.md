---
paths:
  - "**/*.py"
---

- Use type hints on all function signatures. Prefer `X | None` over `Optional[X]`.
- Use dataclasses or Pydantic models over plain dicts for structured data.
- Prefer pathlib over os.path for filesystem operations.
- Use f-strings for string formatting (not .format() or %).
- Use `from __future__ import annotations` for postponed evaluation when needed.
- Prefer list/dict/set comprehensions over map/filter when readable.
- Use context managers (with statements) for resource management.
- Follow PEP 8 naming: snake_case for functions/variables, PascalCase for classes, UPPER_SNAKE for constants.
