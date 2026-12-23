---
name: review-lens
description: 'Use when invoked directly, or when the user wants code reviewed through one or more explicit lenses. Reports only; changes nothing.'
argument-hint: <lens[, lens...]> <scope>
---

# review-lens

Run one or more review lenses in parallel on a code scope, verify findings with a factual critic pass, then judge and prioritize in the main session. Report only; don't edit repo files.

## 1. Input

Require at least one lens and an explicit scope (no defaults). If either is missing or unclear, stop and ask.

- **Lenses**: bundled `references/REVIEW_*.md`, the repo's `REVIEW.md`, or other installed review skills.
- **Scope**: path/module or diff. For a git diff (in accordance with `AGENTS.md`), collect it once in a single shell call: write `git diff --no-ext-diff --no-color --no-textconv --default-prefix <scope> > <tmp>.patch`, capture `git diff --stat <scope>` (plus `git ls-files --others --exclude-standard` when reviewing the working tree), and pass the stat, patch path, and any untracked paths to workers.

## 2. Run lenses in parallel

- **Bundled (`references/REVIEW_*.md`)**: read each selected file yourself and pass its text — one fresh read-only worker per `##` direction — along with the scope and diff if there is one, and **Shared rules**.
- **Repo `REVIEW.md`**: one fresh read-only worker with `REVIEW.md`, **Shared rules**, and the scope and diff if there is one — hunt for flagging/skip signals only; leave trade-offs and priority to the Judge.
- **Other review skills**: one fresh subagent per skill on the same scope, using that skill's own scaffolding.

### Shared rules

- Do not run git or edit repo files.
- Read surrounding code and `AGENTS.md` for context. Confirm `file:line` from actual files, not `@@` hunk offsets.
- In diff mode, focus on issues introduced or worsened by the diff (including deletions); tag untouched issues made relevant by the diff as `pre-existing`.
- Flag signals worth checking — you lack full context and aren't making priority or merge calls. Separate observation from any tentative suggestion; leave blank if there's no obvious fix or multiple directions.
- Per finding: `file:line`, lens/category, observation + evidence quote, concrete impact/consequence (no severity or confidence labels), and optional tentative suggestion. Note what wasn't checked. Returning "no findings" is expected on clean code — don't pad.

## 3. Critic

Always run one fresh read-only `critic` worker, even for a single lens or few findings, (same no-git / no-edit rules, without `REVIEW.md`) with the verbatim worker findings, scope, and diff path (no orchestrator summary or opinion). Its job is factual verification, not setting priority: cluster overlapping findings by ID (keeping original quotes), check each against surrounding code/docs/configs for counter-evidence, and describe verified blast radius/impact plus whether evidence weakens or refutes it. Cite `file:line` and quotes, don't speculate on unstated intent, note what wasn't checked, and give no priority or verdict.

## 4. Judge & Report

Judge in the main session. If the repo has a `REVIEW.md`, read it in full and apply its trade-offs, priorities, and skips across all lenses (note if applied).

Merge findings (using Critic's clusters), verify contested claims against raw files, discount rhetoric, and treat external-skill severities as uncalibrated. Spot-check high-impact and contested calls, assign final severity (`blocker` / `major` / `minor`), and state the reason (and `REVIEW.md` clause, if policy-driven) for any downgraded or dropped finding. Output **Findings** grouped by category (`Correctness`, `Error handling`, `Hardening`, `Consistency`, `Legacy`, `Complexity`, `Obscurity`, `Naming`, `Unbacked specs`, `Other` — omit empty groups, most severe first), with `pre-existing` and `dropped` grouped separately, and **Not checked**.
