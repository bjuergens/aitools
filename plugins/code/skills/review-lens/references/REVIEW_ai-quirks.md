# Lens: AI quirks

Common AI-coding failure modes: silent error suppression, defensive self-healing, bypassed helpers, and off-pattern shortcuts.

## Fail-fast & strictness

- **Swallowed or downgraded errors**: empty `catch`/`except`, broad catches hiding unexpected failures, error checks removed or downgraded to logs/warnings.
- **Self-healing / silent fallbacks**: inventing fallback values, silent retries, or coercing missing or invalid required state instead of failing loud.
- **Unjustified silent defaults or relaxed constraints**: new default values, optional/nullable relaxations, or loosened validation that hide caller bugs or missing required data.
- **Skipped or weakened failures**: skipped/disabled tests or ignored pre-existing failures.

## Shortcuts & reinvention

- **Bypassed existing helper**: new code reimplementing logic when the codebase already has a helper or utility for it.
- **Magic constants**: unnamed literals encoding non-obvious domain or protocol assumptions.
- **Unjustified dependency**: adding a third-party package where stdlib or an existing repo dependency suffices.
- **Clever or off-pattern shortcut**: non-obvious workaround or pragmatic hack that deviates from established repo conventions or silently skirts a real constraint.
