---
name: setup
description: 'Use when invoked directly, or when the user wants to set up or onboard a project for coding agents (AGENTS.md, REVIEW.md, skills). Scans the project, interviews the user, then writes minimal instruction files. Works for Claude Code, opencode and Antigravity.'
argument-hint: <focus, optional>
---

# setup

Help the user set up agent instructions for this project. Ask, then write little.

Less is better: agents follow short files better, and generated boilerplate costs context without helping. Only write what the agent can't find out from the code itself.

## 1. Scan

Run one read-only worker (subagent) that reports:

- what the project does, tech stack, build / test / lint commands that actually exist, deployment hints, subsystems (e.g. backend / frontend)
- existing agent files: `AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`, `GEMINI.md`, nested ones, `.claude/`, `.opencode/`, `.agents/`, `.agent/`, `.cursor/rules`, `.github/copilot-instructions.md`, `REVIEW.md`, skills, hooks
- linters, formatters, type checkers, hooks (rules they enforce don't go into instructions)

Tell the user what was found in a few lines.

## 2. Pick the instruction file

Prefer `AGENTS.md`:

- **None found**: create `AGENTS.md`.
- **Mix found** (e.g. `CLAUDE.md` and `AGENTS.md`, or `GEMINI.md`): suggest migrating to `AGENTS.md`. Merge the content there; the others become one-line shims that import it (`@AGENTS.md`) or are removed, depending on what each harness the user uses needs. Don't use symlinks.
- **Only `CLAUDE.md`**: keep using `CLAUDE.md`.

Note: Claude Code ignores `AGENTS.md` if a `CLAUDE.md` or `CLAUDE.local.md` exists, so a Claude Code user needs a `CLAUDE.md` shim. Check the harness docs if unsure; this changes between versions.

If a file already exists, run `review-agent-instructions` on it first (if available) and use its findings.

## 3. Interview

Ask only what the scan couldn't answer. Max ~5 questions per round, skip what's clear. Cover:

- 1–2 sentences on what the project does
- deployment (where, how, can the agent see logs?)
- design principles
- dos and don'ts
- how to test / validate a change
- may the agent commit? when, and the message format
- optional: prefix for AI comments / AI docs, logging, expected blind spots (e.g. no deployment logs, files that pollute context)

## 4. Draft

Write the root file with only these sections, filled from the scan and interview. Aim for well under 100 lines. Leave out:

- review hints (they distort the implementer; put them in `REVIEW.md`)
- anything a linter, formatter, hook or type checker enforces
- details the agent finds out itself or needs only in rare situations
- subsystem details → nested file in that subsystem's folder
- copies of existing docs → link them

Show the draft and wait for the user's go before writing. Apply edits they ask for.

## 5. Optional extras

Offer, don't push:

- **`REVIEW.md`**: review-only guidance (what reviewers should check, accepted trade-offs). Only if the user does reviews with an agent.
- **Nested instruction files** for subsystems.
- **Skills**: if the user names a recurring workflow (deploy, release, migration), offer a project skill for it.
- **aitools skills**: offer to install skills from this collection with `npx skills add bjuergens/aitools`.

## 6. Report

List the files written or changed and anything left open.
