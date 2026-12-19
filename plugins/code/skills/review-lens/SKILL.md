---
name: review-lens
description: 'Use when invoked directly, or when the user wants code reviewed through one or more explicit lenses. Reports only; changes nothing.'
argument-hint: <lens[, lens...]> <scope>
---

# review-lens

Run one or more review lenses in parallel on a code scope, then merge and normalize the findings. Report only; don't edit repo files.

## 1. Input

Require at least one lens and an explicit scope (no defaults). If either is missing or unclear, stop and ask.

- **Lenses**: bundled `references/REVIEW_*.md`, the repo's `REVIEW.md`, or other installed review skills.
- **Scope**: path/module or diff. For a git diff (in accordance with `AGENTS.md`), collect it once in a single shell call: write `git diff --no-ext-diff --no-color --no-textconv --default-prefix <scope> > <tmp>.patch`, capture `git diff --stat <scope>` (plus `git ls-files --others --exclude-standard` when reviewing the working tree), and pass the stat, patch path, and any untracked paths to workers.

## 2. Run lenses in parallel

- **Bundled (`references/REVIEW_*.md`)**: read each selected file yourself and pass its text — one fresh read-only worker per `##` direction — along with the scope and diff if there is one, and **Shared rules**.
- **Repo `REVIEW.md`**: one fresh read-only worker with `REVIEW.md`, **Shared rules**, and the scope and diff if there is one.
- **Other review skills**: one fresh subagent per skill on the same scope, using that skill's own scaffolding.

### Shared rules

- Do not run git or edit repo files.
- Read surrounding code and `AGENTS.md` for context. Confirm `file:line` from actual files, not `@@` hunk offsets.
- In diff mode, focus on issues introduced or worsened by the diff (including deletions); tag untouched issues made relevant by the diff as `pre-existing`.
- Flag signals worth checking — you lack full context and aren't making the final call. Separate what you observe from any suggestion, and treat suggestions as tentative (e.g. a proposed fix, or escalating); leave blank if there's no obvious fix or multiple directions.
- Per finding: severity (`blocker` / `major` / `minor`), confidence (`high` / `medium` / `low`), `file:line`, lens/category, observation + evidence quote, and optional tentative suggestion. Note what wasn't checked. Returning "no findings" is expected on clean code — don't pad.

## 3. Report

Deduplicate and merge findings across lenses. Don't rubberstamp worker severities (workers tend to force a spread regardless of actual impact): spot-check cited locations — especially blockers and majors — and normalize severities across the merged list. Output **Findings** (most severe first, with `pre-existing` grouped separately) and **Not checked**.
