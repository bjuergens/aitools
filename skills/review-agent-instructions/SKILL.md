---
name: review-agent-instructions
description: 'Use when invoked directly, or when the user wants their agent instructions checked (AGENTS.md / CLAUDE.md / GEMINI.md, rules, skills, memory, REVIEW.md, settings/hooks). Finds contradictions, stale content, bloat and misplaced content with subagents. Reports only; changes nothing.'
argument-hint: <path or surface to focus on, optional>
---

# review-agent-instructions

Audit the instructions agents get in this project. Workers (subagents) do the checks. Report findings; don't edit any file.

Less is better: agents follow short files better, and every extra rule costs context. Prefer findings that remove or move content over ones that add it. Suggest new content only for a gap from the list under "Belongs".

## 1. Inventory

List every surface that applies, with path, size (lines) and which harness loads it. Check what exists, don't assume:

- **Instruction files**: `AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`, `GEMINI.md`, `.github/copilot-instructions.md`, `.cursor/rules`, nested ones in subfolders, `@`-imports, `.claude/rules/`, `.agent/rules/`, the harness's global/user files.
- **Skills, commands, subagents**: `.claude/`, `.opencode/`, `.agents/`, `.agent/` and global skill folders.
- **Review instructions**: `REVIEW.md` and whatever the harness uses for review.
- **Memory**: the harness's memory folder for this project (e.g. `~/.claude/projects/<project>/memory/`). It is outside the repo: ask the user before reading it, and don't quote private notes in the report.
- **Settings and hooks**: `.claude/settings*.json`, `opencode.json`, etc. Only what affects behaviour (permissions, hooks, instruction file settings).
- **System prompt / harness**: you can't see it reliably. Don't reconstruct it. Note only behaviour you can observe in this session (e.g. "asks before committing").

Note load-order traps: e.g. Claude Code ignores `AGENTS.md` when a `CLAUDE.md` or `CLAUDE.local.md` exists; opencode concatenates without resolving conflicts.

If the harness has a built-in audit (e.g. Claude Code `/doctor prompt-audit`) or a linter for these files is installed, ask the user to run it and paste the result, or run it if you can. Use it as input; don't depend on it.

## 2. Checks

Run in parallel, read-only workers. Each gets the inventory and the criteria below.

- **surface** (one per large surface, or one for all small ones): against "Belongs" and "Doesn't belong". Also length (root file over ~200 lines is a finding), vague rules ("write clean code"), rules without a reason when the reason isn't obvious, duplicates.
- **tension**: rules that contradict each other, across all surfaces including observed harness behaviour. A tension is two rules that can't both be followed in the same situation. Different wording, style preferences or one rule being more specific are not tensions. Compare only rules about the same topic. Quote both sides with file:line.
- **stale**: claims checked against the repo: commands, paths, file names, tech stack, deployment, test setup. Run nothing that changes state; reading and `--help` are fine.

Each returns findings: severity (blocker / major / minor), file:line, problem, evidence, suggested change (remove / move to <where> / rewrite / add). Plus what it couldn't check.

## 3. Judge

Read the findings yourself. Drop a finding if the evidence doesn't hold up or it is a preference. Merge duplicates. Downgrade any finding that only adds content.

## 4. Report

```
## Inventory
<surface — path — lines — loaded by>
## Findings
### <severity> — <short title>
<file:line, problem, evidence, suggested change>
## Not checked
<surface or claim — why>
```

Most severe first. Ask the user which findings to apply. If they want changes made, hand off to `implement` or do small edits on their go.

## Criteria

**Belongs** in a root instruction file:

- 1–2 sentences on what the project does
- rough tech stack and deployment
- design principles
- dos and don'ts
- tooling, and how to test / validate
- if the agent may commit: when, and the message format
- optional: prefix for AI comments / AI docs, how to log, expected blind spots (e.g. no access to deployment logs, files that pollute context)

**Doesn't belong**:

- **Review hints.** They distort the implementer. E.g. "only add an abstraction where it makes sense" → it almost never adds one; "look for where abstractions make sense" → it adds them everywhere. The implementer can't judge this upfront. Move such hints to REVIEW.md / the review step.
- Anything a linter, formatter, hook or the type checker already enforces.
- Details only relevant in a specific situation that the agent can work out itself.
- Details for one subsystem (e.g. backend vs frontend) → nested file in that folder.
- Copies of docs that exist elsewhere → link them.
