---
name: setup
description: 'Use when invoked directly, or when the user wants to set up or onboard a project for coding agents (instruction files, REVIEW.md, skills). Scans the project, interviews the user, then writes minimal instruction files.'
argument-hint: <focus, optional>
---

# setup

Help the user set up agent instructions for this project. Ask, then write little.

Less is better: agents follow short files better; boilerplate costs context and adds confusion without helping. Only write what the agent can't find out from the code itself. If the user passes a focus (e.g. a subsystem or `REVIEW.md`), scope the setup to that instead of redoing the root file.

## 1. Scan

Run one read-only worker to report:
- what the project does, tech stack, existing build/test/lint commands, deployment hints, subsystems (e.g. backend/frontend), and obvious confusion hotspots (e.g. active migrations, unignored generated dirs)
- existing agent surfaces for the harnesses in this repo (e.g. `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, nested rules, `REVIEW.md`, skills, hooks — detect what's there, don't assume)
- linters, formatters, type checkers, and hooks (rules they enforce stay out of prose)

Summarize what was found in a few lines.

## 2. Pick the instruction file

Ask which harnesses the user/team uses (e.g. Claude Code, opencode, Antigravity) if not obvious. Prefer `AGENTS.md`:

- **None found**: create `AGENTS.md`.
- **Mix found** (e.g. `CLAUDE.md` and `AGENTS.md`, or `GEMINI.md`): migrate into `AGENTS.md`, then remove the others or leave a one-line `@AGENTS.md` shim only for harnesses that need it. Don't use symlinks (breaks Windows and can double-load).
- **Only `CLAUDE.md`**: keep it if only Claude Code is used; otherwise migrate to `AGENTS.md`.

Note: Claude Code (v2.1.277+) loads `AGENTS.md` natively when no `CLAUDE.md` or `CLAUDE.local.md` exists; only add a `CLAUDE.md` `@AGENTS.md` shim if a `CLAUDE.local.md` would shadow it (without `claude-md-and-agents-md` enabled) or an older Claude Code is used. Check harness docs if unsure.

If an instruction file already exists, briefly note obvious bloat, stale claims, or contradictions before interviewing so you don't carry them forward.

## 3. Interview

Ask only what the scan couldn't answer (max ~5 questions per round; skip what's clear):
- 1–2 sentences on what the project does; deployment (where, how, can the agent see logs?)
- design principles, dos and don'ts, and how to test / validate a change
- may the agent commit? when, and the message format
- optional: canonical pattern if a migration is in progress, AI comment/doc prefix, logging, expected blind spots (e.g. no deploy logs, context-polluting files)

## 4. Draft

Keep the root file well under 100 lines, covering only non-obvious essentials from Scan and Interview. Separate *how it currently is* from *how new code should be written* if legacy code exists. Leave out:
- review hints (they distort implementers → put in `REVIEW.md`)
- anything a linter, formatter, hook, or type checker enforces
- situation-specific details the agent can work out itself
- subsystem-only details (→ nested file) and copies of existing docs (→ link them)

Show the draft and wait for the user's go before writing; apply requested edits.

## 5. Optional extras

Offer, don't push:
- **`REVIEW.md`**: review-only guidance (what reviewers should check, accepted trade-offs), if they do agent reviews.
- **Deterministic guardrails**: hooks, permission rules, or ignore files for hard "don'ts" or context-polluting dirs instead of prose.
- **Nested instruction files** for subsystems, or a **project skill** for a recurring workflow (deploy, release, migration).
- **aitools skills**: `DO_NOT_TRACK=1 npx skills add bjuergens/aitools`.

## 6. Report

List files written/changed, anything left open, and remind the user to verify the new file actually loads in a fresh session (e.g. `/context` in Claude Code).
