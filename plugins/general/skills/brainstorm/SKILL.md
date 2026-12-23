---
name: brainstorm
description: 'Use when asked to brainstorm, or research different strategies or options. Researches with subagents and reports rated directions and dismissed ideas (code or general). Changes nothing.'
argument-hint: <topic or goal>
---

# brainstorm

Research one or more topics with subagents, then list the options. Don't implement anything or write project files.

## 1. Frame

For multiple distinct topics, run separate brainstorms in parallel — each with its own frame, workers, and report section.

For each topic, draft the goal, constraints and assumptions neutrally (no preferred direction) in a few lines. If an unknown would change an answer a lot, ask the user (max 2 questions total).

## 2. Research

For each brainstorm, run all of these in parallel with its frame (none are optional):

- **prior art**: what others do for this goal (forums, communities, projects, issues, etc).
- **specs**: the official docs and interfaces that matter.
- **local** *(read-only)*: what we already have, tried, or decided (repo code/patterns, local files, memory, connected tools); reports "nothing relevant" if there is none.

Then run with that brainstorm's frame and its verbatim findings:

- **critic**: evidence-gathering, not winning a debate — risks for each direction (known bugs, deprecations, lock-in, blind spots). Per risk: source, how common, workaround if any.

Each returns: findings with source links/paths and dates, sources it couldn't access and why, what it didn't cover. No verdicts.

Judge yourself: dismiss only for a sourced dealbreaker that applies here; otherwise lower the rating and name the risk.

## 3. Report

For multiple brainstorms, give each its own titled section (plus a brief cross-topic note if choices interact).

```
## Goal & assumptions
## Research
- Found: …
- Couldn't access: <source> — <reason>
- Blind spots: …
## Directions
### <name> — likely ✅ / maybe ⚠️ / unlikely ❌
<2–3 lines: what, why it fits or not, tradeoffs>
## Dismissed
- <name> — <why + source>
## Next step
<1–2 assumptions to confirm, or which direction to dig into>
```

Best fit first, up to 7 directions — don't pad (include `unlikely` if an assumption change would flip it; put dead-ends under Dismissed). If more were found, say how many were left out. Mark claims without a source as `(no source)`.
