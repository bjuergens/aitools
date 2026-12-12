---
name: implement
description: Use when invoked directly, or for any non-trivial code change. Refines requirements, explores the code, then runs an implement → review loop with subagents.
argument-hint: <what to implement, optional if clear from context>
---

# implement

You coordinate this change. Workers (subagents) explore, implement and review it.

- **Brief.** Use the `handover` skill (`<descr>` = `implement`). If it isn't available, use a `mktemp -d -t aitools.implement.XXXXXX` folder and self-contained brief files. All file names below are in that folder. "Read-only" below applies to the repo, not the handover result file (if a worker has no write tool, save its final message to the result file yourself).
- **Where.** Work in the current checkout. If you are on the main branch and nothing says otherwise (AGENTS.md / CLAUDE.md, project memory, an orchestrator brief), ask the user whether to use a separate branch or worktree.
- **Escalate.** Every brief says: stop with status `blocked` if the requirements or plan don't hold, a decision is out of scope, or tests keep failing. On `blocked`, ask the user.

## 1. Requirements

If an orchestrator brief exists, start from it. Otherwise collect from this session the goal and the decisions made (approaches, rejected alternatives, constraints, non-goals). Look for gaps (acceptance criteria, scope, open choices, contradictions), ask the user and wait. Write `requirement.md` and link it to the user.

## 2. Explore

Read-only workers (read/search the repo only, no shell). Input: `requirement.md`.

1. `explore.dataflow`: entry points, call paths, data and control flow: where the affected data is created, transformed and consumed, and which conditions govern it.
2. `explore.modules` (also gets the dataflow result): affected modules, classes and dependencies, and how they relate.

## 3. Plan

Write the implementer brief `implement.md`, referencing `requirement.md` and the explore results:

- **Plan**: approach, decisions, constraints, non-goals
- **Important files**: paths and why they matter
- **Tests**: exact commands and expected results

## 4. Implement / review loop

Rounds `<n>` = 0, 1, 2, …

**Implement.** Round 0: an implementer worker with `implement.md`. It reads the brief and all it references, implements (noting deviations from the plan and why, and pitfalls), runs the tests and fixes what it broke. Later rounds: continue the same worker if the harness can, otherwise start a new one with all files in the folder. Its input is `implement.<n-1>.review.md`: fix each finding, or skip it and say why; rerun the tests.

Result `implement.<n>.result.md`: status, changed files, tests (passed / failed / not run, and why), deviations, pitfalls, and per finding fixed / skipped and why.

**Review.** A read-only worker with `implement.<n>.result.md`. It reviews the changes against the requirements: correctness, missed requirements, edge cases, unjustified deviations, consistency with the surrounding code, missing tests. A skipped finding is accepted if the reason is sound; otherwise raise it again one severity higher.

Result `implement.<n>.review.md`: findings, most severe first, each with severity (blocker / major / minor), file:line, problem and suggested fix; or "no findings".

**Decide.**
- Done if the review has no findings, or this and the previous review both have no blocker/major.
- Before rounds 3, 6, …: show the user the open findings and ask how to go on.
- Otherwise next round.

## 5. Report

Summarize for the user: status, changes, deviations, tests, rounds, open findings, pitfalls. Link the handover folder.
