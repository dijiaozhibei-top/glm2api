# AGENTS.md — glm2api

## Build / Run / Test

```bash
uv sync                          # Install dependencies (zero runtime deps — stdlib only)
uv run python main.py            # Run the application
uv run glm2api                   # Same, via installed console script
uv run pytest                    # Run ALL tests
uv run pytest -v                 # Run ALL tests (verbose)
uv run pytest tests/test_file.py -v            # Single test file
uv run pytest tests/test_file.py::test_name -v # Single test function
uv run pytest -xvs               # Stop on first failure, verbose, no capture
uv run pytest -k "keyword"       # Run tests matching keyword
```

**Requirements:** Python >= 3.14 (see `.python-version`)

**No linter, formatter, or type checker is configured.** The codebase uses `# type: ignore` and `# pyright: ignore` comments ad hoc. Do not add linting infra without discussion.

**Entry point:** `glm2api.__main__:main` (src-layout: all code under `src/glm2api/`).

---

## Code Style Guidelines

### Imports
```python
from __future__ import annotations   # Every .py file, always first line

# Stdlib grouped together (no blank-line subgroups, just logical ordering)
import json
import re
from dataclasses import dataclass, field

# Local: ALWAYS relative imports, never absolute
from ..config import AppConfig
from ...utils.tool_parser import parse_tool_calls_from_text
from .glm_auth import GLMAccessTokenManager
```

- No `import *` ever
- Local imports use relative paths: `.module`, `..module`, `..package.module`
- Re-exports via assignment: `tools_to_prompt = _protocol_tools_to_prompt`

### Formatting
- No formatter is configured. Follow existing style:
  - 4-space indentation
  - Blank lines around top-level classes/functions (2 before classes, 1 before methods inside)
  - No trailing whitespace
  - Max line length: informal ~120 chars
  - Strings: double quotes `"` preferred; single quotes `'` for short literals

### Types
- All functions/methods have return type annotations
- All parameters have type annotations
- `from __future__ import annotations` enables PEP 563 (string-based annotations)
- `dict[str, object]` for JSON payloads
- Use `# type: ignore[arbitrary-code]` and `# pyright: ignore[reportGeneralTypeIssues]` comments for known type-checker friction points

### Naming
| Kind | Convention | Example |
|------|-----------|---------|
| Packages/modules | `snake_case` | `glm2api`, `services`, `tool_parser.py` |
| Classes | `PascalCase` | `GLMWebClient`, `AppConfig`, `StreamingToolParser` |
| Exceptions | `PascalCase` ending in `Error` | `ConfigError(ValueError)`, `UpstreamAPIError(RuntimeError)` |
| Functions/methods | `snake_case` | `load_config()`, `build_sign()`, `serialize_tool_call_block()` |
| Variables | `snake_case` | `conversation_id`, `exposed_models` |
| Constants | `UPPER_SNAKE_CASE` | `DEFAULT_ASSISTANT_ID`, `SIGN_SECRET`, `BLOCKED_NATIVE_TOOL_NAMES` |
| Private | `_leading_underscore` | `_raise_for_event_error()`, `_stopping`, `_render_cache_dirty` |
| Test functions | `test_<descriptive_name>` | `test_accumulator_build_response_maps_xml_to_openai_tool_calls()` |

### Error Handling
- Custom exceptions inherit from `ValueError` or `RuntimeError`:
  - `ConfigError(ValueError)` — config/parsing errors
  - `StartupError(RuntimeError)` — server init failures (app.py)
  - `UpstreamAPIError(RuntimeError)` — GLM upstream HTTP/SSE errors (status_code + payload)
  - `QueueTimeoutError(RuntimeError)` — concurrency slot wait timeout
- Defensive isinstance checks on all JSON-parsed data
- `try/finally` for resource cleanup (leases, connections, conversation deletion)
- Non-critical failures in cleanup/teardown are caught (log warning, don't propagate)
- Client disconnection tuple: `(BrokenPipeError, ConnectionResetError, ConnectionAbortedError, socket.timeout)`
- SSE stream errors write an error event then continue

### General Conventions
- **Zero external dependencies** — pure Python 3.14 stdlib only
- Docstrings for modules (one-liner) and public functions; optional for private helpers
- Log messages in Chinese (project convention); use `logging.Logger`, not print
- `@dataclass(slots=True)` for data containers
- `# ---- Section comments ----` style for file organization
- Test files use plain `assert` (no unittest.TestCase), no `conftest.py`, no `__init__.py` in `tests/`
- `noqa` / `# type: ignore` / `# pyright: ignore` on specific lines only
