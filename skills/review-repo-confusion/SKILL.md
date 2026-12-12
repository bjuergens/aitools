---
name: review-repo-confusion
description: 'Use when invoked directly, or when the user wants to audit the codebase itself (code, docs, tests, build artifacts — not agent instruction files) for things that mislead coding agents. Reports only; changes nothing.'
argument-hint: <path or subsystem to focus on, optional>
---

# review-repo-confusion

Audit the codebase itself for artifacts and patterns that mislead coding agents. Workers (subagents) do the checks. Report findings; don't edit any file. If the user passes a focus path or subsystem, scope Scout and Checks to it.

## 1. Scout

Run one read-only worker to map the repo first so the checks start from real hotspots: layout, subsystems, build/test/lint tooling (including excluded folders), doc locations, ignore files vs generated/vendored dirs, and obvious migration or scratch hotspots. Stay inside the repo; never change state or run untrusted scripts.

## 2. Checks

Always run all 3 read-only workers in parallel with the Scout map (and any focus path). Only flag issues with a concrete agent-confusion mechanism (where an agent would make the wrong call) — no clean-code nitpicks:

- **repo-hygiene**: unignored generated/compiled/vendored files in search paths; zombie scratch, WIP, or old handover files; stale, verbose, or unverified docs; large commented-out blocks and stale `TODO`/`FIXME`/`HACK` clusters.
- **pattern-drift**: half-finished migrations / two-pattern areas without a canonical marker; code comments or READMEs mixing *how it is* with *how new code should be written*; misleading file, module or symbol names; unexplained workarounds or magic constants (Chesterton's fence) an agent would "clean up" and break.
- **tests-and-specs**: tests, docs or comments encoding non-existent requirements; over-mocked or implementation-coupled tests forcing agents to preserve bugs; flaky or fake-green checks (commands exiting 0 on skipped suites, linters/typecheckers silently excluding folders).

Each returns: severity (`blocker` = reliably sends agents down the wrong path or gives false green checks; `major` = causes wrong edits in a routine task; `minor` = low-impact clutter or edge case), confidence (`high`/`medium`/`low` that it's a real issue), `file:line`, confusion mechanism, evidence, suggested fix (**clean up** vs **signpost** — e.g. a 1-line note in the repo's instruction file or inline "why" comment), plus what wasn't checked. Returning "no findings" is expected on clean areas — don't pad.

Then run one read-only worker with the Scout map and all check findings:

- **contra**: try to disprove or downgrade each finding. Re-read the surrounding code, docs, and configs to check whether the confusion mechanism is actually plausible for a capable agent, whether ignore rules, docs, or comments already clarify it, and whether the finding is just a clean-code nitpick or adds more noise than value. Return per finding: `drop` / `downgrade` (to which severity) / `keep`, with counter-evidence.

## 3. Judge

Weigh findings against `contra`. Drop clean-code nitpicks lacking a concrete confusion mechanism, weak evidence, low-confidence guesses, or findings where `contra` shows the repo already clarifies it or a normal agent wouldn't be misled. Merge duplicates. Pick **clean up** (dead docs, unignored build output) vs **signpost** (e.g. active migrations) per finding.

## 4. Report

Output: **Repo map** (Scout summary), **Findings** (most severe first, with confidence, `file:line`, confusion mechanism, evidence, clean up vs signpost), and **Not checked**. Ask which findings to act on, then apply small fixes or signposts directly on their go.
