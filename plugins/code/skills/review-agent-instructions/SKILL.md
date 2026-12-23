---
name: review-agent-instructions
description: 'Use when invoked directly, or to set up or audit agent instructions (instruction files, rules, skills, memory, REVIEW.md, hooks). Checks them against a target through lenses; reports only, writes after an approved draft.'
argument-hint: <lens[, lens...], optional> <path or surface, optional>
---

# review-agent-instructions

Bring the instructions agents get in this project closer to the **Target** below. Lenses (subagents) compare the project against it; you report, then offer to fix. Don't edit any file before the user approves a draft.

Less is better: agents follow short files better; every extra rule costs context and adds confusion. Prefer removing or moving content over adding it.

## Target

- **One canonical root file** (usually `AGENTS.md`; keep `CLAUDE.md` if only Claude Code is used). Shims only where a harness requires one; no symlinks. Well under 100 lines; total startup load lean.
- **Root file holds** only what the agent can't find out from the code: 1–2 sentences of purpose, rough stack/deployment, design principles, dos/don'ts (with a short *why* when not obvious), tooling and test/validation commands, commit rules, AI marker rule, real blind spots, and a 1-line signpost to a review-only file.
- **Root file leaves out**: review hints (they distort implementers — "only add abstractions where sensible" → almost none; "look for abstractions" → everywhere), anything a linter/formatter/hook/type checker enforces, situation-specific details the agent works out itself, subsystem details (→ nested file), copies of docs (→ link).
- **Review-only file** (e.g. `REVIEW.md`, optional): what failure looks like, things to flag, accepted trade-offs, priorities (with *why*), skips/noise caps, how to treat AI-marked text. No linter/CI checks or implementer rules.
- Every rule is concrete, current, and clearly *how it is* or *how new code should be*; no contradictions or soft pulls between surfaces.

`references/AGENTS.example.md` and `references/REVIEW.example.md` show the target in practice.

## 1. Input

- **Lenses**: any of the bundled `references/LENS_*.md` (`load`, `bloat`, `tension`, `stale`, `is-vs-should`, `memory`, `gaps`); default all.
- **Focus** (optional): a path or surface. Still inventory everything (for cross-surface tensions), and scope the lenses to the focus.

## 2. Inventory

Gather only what the selected lenses and focus need — decide ad hoc. Use one read-only worker (prefer reading configs over running commands; never change state or run untrusted scripts). Typical items: agent surfaces with path, lines, and loading harness (detect, don't assume); project purpose, stack, commands, deployment, confusion hotspots; linters, formatters, hooks.

Ask before reading anything outside the repo (global files, memory); never quote private notes, env vars or secrets. Summarize in a few lines.

## 3. Lenses

Read each selected lens file yourself and pass its text to one fresh read-only worker, with the inventory and the **Target**.

Worker rules:
- Don't edit files or run git. Verify against actual files; quote `file:line`. For cross-surface findings, quote both sides and make sure both apply to the same harness and scope.
- Flag signals worth checking — you lack full context and aren't making the final call. Separate observation from a tentative suggestion (`remove`/`move`/`rewrite`/`signpost`/`add`); leave it blank if unclear.
- Per finding: severity (`blocker` = breaks execution or silently drops critical rules; `major` = wrong behaviour in a routine task; `minor` = drift or edge case), confidence, `file:line`, observation + quote, optional suggestion. Note what wasn't checked. "No findings" is fine — don't pad.

## 4. Critic

Run one fresh read-only `critic` worker with the inventory and verbatim findings (no summary or opinion of yours). It looks for concrete counter-evidence — already handled, a capable agent wouldn't fail, unverified harness claim, fix adds more bloat than value — cites `file:line`, and says whether each finding is weakened or refuted (no verdict).

## 5. Report

Merge and deduplicate, verify contested claims against raw files, spot-check blockers and majors, and downgrade add-only findings except 1-line signposts. For findings downgraded or dropped because of `critic`, give old and new severity and why. Output **Inventory**, **Findings** (most severe first; `dropped` separately), and **Not checked**.

## 6. Draft (on request, or when there's no instruction file yet)

- Ask only what the inventory couldn't answer (max ~5 questions per round): purpose, deployment and log access, design principles and dos/don'ts (ask *why*), how to validate a change, commit rules, AI markers (suggest the convention from the examples, or keep an existing one), blind spots.
- Draft from the example files, dropping what doesn't apply; fix the reported findings. Offer, don't push: `REVIEW.md`, hooks/permissions/ignore files for hard don'ts, nested files for subsystems, a project skill for a recurring workflow.
- Show the draft and wait for the go before writing. Then list files changed, remaining hotspots, and remind the user to check the files load in a fresh session.
