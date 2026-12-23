# <project>

<1–2 sentences: what it does and for whom.> Stack: <language, framework, db>. Deployed <where/how>; agents <can / can't> see logs.

`REVIEW.md`: read when reviewing, and only then — not when implementing.

## Principles

- <design principle, with a short why if not obvious>

## Do / Don't

- <rule> — <why>

## Current state

- <legacy area or active migration>: old code uses <X>; new code uses <Y>.

## Validation

- `<test command>` (skips <folder>, because <why>)
- `<lint/typecheck command>`

## AI markers

Start every comment and doc text you write with 🪄 (e.g. `// 🪄 ...`, `# 🪄 ...`). Use 🪄💣 for a suspected bug, 🪄♻️ for a suggested refactoring, 🪄💀 for suspected dead code.

## Git

<May the agent commit? When, and message format. Or: "Don't commit; leave edits for review.">
