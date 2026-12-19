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
- **Scope**: path/module or diff. For a git diff, run [scripts/collect-diff.sh](scripts/collect-diff.sh) (`--scope <spec>`) in accordance with `AGENTS.md`.

## 2. Run lenses in parallel

- **Bundled (`references/REVIEW_*.md`)**: read each selected file yourself and pass its text — one fresh read-only worker per `##` direction — along with the scope and diff if there is one, and **Shared rules**.
- **Repo `REVIEW.md`**: one fresh read-only worker with `REVIEW.md`, **Shared rules**, and the scope and diff if there is one.
- **Other review skills**: one fresh subagent per skill on the same scope, using that skill's own scaffolding.

### Shared rules

- Do not run git or edit repo files.
- Read surrounding code and `AGENTS.md` for context. Confirm `file:line` from actual files, not `@@` hunk offsets.
- In diff mode, focus on issues introduced or worsened by the diff (including deletions); tag untouched issues made relevant by the diff as `pre-existing`.
- Per finding: severity (`blocker` / `major` / `minor`), confidence (`high` / `medium` / `low`), `file:line`, lens/category, problem + evidence quote, and suggested fix. Note what wasn't checked. Returning "no findings" is expected on clean code — don't pad.

## 3. Report

Deduplicate and merge findings across lenses. Don't rubberstamp worker severities (workers tend to force a spread regardless of actual impact): spot-check cited locations — especially blockers and majors — and normalize severities across the merged list. Output **Findings** (most severe first, with `pre-existing` grouped separately) and **Not checked**.
